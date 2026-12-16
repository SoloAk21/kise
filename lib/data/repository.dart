/// All reads and writes go through this class. Synchronous SQLite calls; the
/// data set of one person is small enough that this stays fast.
library;

import 'package:sqlite3/sqlite3.dart';

import '../core/categorize/categorizer.dart';
import '../core/model/models.dart';
import '../core/sms/parser.dart';
import '../core/sms/providers.dart';
import 'database.dart';

class ImportResult {
  const ImportResult(this.added, this.duplicates, this.unrecognised);
  final int added;
  final int duplicates;
  final int unrecognised;
}

class Repository {
  Repository(this.db);
  final Database db;

  void close() => db.close();

  // ---------------------------------------------------------------- settings
  String? getSetting(String key) {
    final r = db.select('SELECT value FROM settings WHERE key = ?', [key]);
    return r.isEmpty ? null : r.first['value'] as String;
  }

  void deleteSetting(String key) => db.execute('DELETE FROM settings WHERE key = ?', [key]);

  void setSetting(String key, String value) =>
      db.execute('INSERT INTO settings(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value',
          [key, value]);

  int get lastSmsId => int.tryParse(getSetting('last_sms_id') ?? '') ?? 0;
  set lastSmsId(int v) => setSetting('last_sms_id', '$v');

  // ---------------------------------------------------------------- seed
  void seedIfEmpty() {
    final n = db.select('SELECT count(*) AS n FROM categories').first['n'] as int;
    if (n > 0) return;
    final st = db.prepare(
        'INSERT INTO categories(name, name_am, icon, color, is_income, is_builtin) VALUES (?, ?, ?, ?, ?, 1)');
    for (final c in builtinCategories) {
      st.execute([c.$1, c.$2, c.$3, c.$4, c.$5 ? 1 : 0]);
    }
    st.close();
  }

  // ---------------------------------------------------------------- accounts
  static String normalizeHint(String? hint) {
    if (hint == null) return '';
    // Only the digits after the mask are the real account ending: "2*93" is "93", not "293".
    final masked = RegExp(r'[*xX•]+(\d+)\D*$').firstMatch(hint);
    final digits = masked?.group(1) ?? hint.replaceAll(RegExp(r'\D'), '');
    return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
  }

  int accountFor(String providerId, String? rawHint) {
    var hint = normalizeHint(rawHint);
    if (hint.isEmpty) {
      // No number in the message: reuse the provider's only account if there is one.
      final existing = db.select('SELECT id FROM accounts WHERE provider = ?', [providerId]);
      if (existing.length == 1) return existing.first['id'] as int;
    }
    final found = db.select('SELECT id FROM accounts WHERE provider = ? AND number_hint = ?', [providerId, hint]);
    if (found.isNotEmpty) return found.first['id'] as int;
    // A hint-less placeholder account exists and this is the first numbered one: adopt it.
    if (hint.isNotEmpty) {
      final blank = db.select("SELECT id FROM accounts WHERE provider = ? AND number_hint = ''", [providerId]);
      final numbered = db.select("SELECT id FROM accounts WHERE provider = ? AND number_hint != ''", [providerId]);
      if (blank.length == 1 && numbered.isEmpty) {
        final id = blank.first['id'] as int;
        db.execute('UPDATE accounts SET number_hint = ?, label = ? WHERE id = ?', [hint, _label(providerId, hint), id]);
        return id;
      }
    }
    db.execute('INSERT INTO accounts(provider, label, number_hint) VALUES (?, ?, ?)',
        [providerId, _label(providerId, hint), hint]);
    return db.lastInsertRowId;
  }

  String _label(String providerId, String hint) {
    final name = providerName(providerId);
    return hint.isEmpty ? name : '$name ••$hint';
  }

  List<Account> accounts({bool includeHidden = false}) => db
      .select('SELECT * FROM accounts ${includeHidden ? '' : 'WHERE is_hidden = 0'} ORDER BY provider, id')
      .map((r) => Account(
            id: r['id'] as int,
            providerId: r['provider'] as String,
            label: r['label'] as String,
            numberHint: r['number_hint'] as String,
            balance: (r['balance'] as num?)?.toDouble(),
            balanceAt: _date(r['balance_at']),
            hidden: r['is_hidden'] == 1,
          ))
      .toList();

  void updateAccount(int id, {String? label, bool? hidden, double? balance}) {
    if (label != null) db.execute('UPDATE accounts SET label = ? WHERE id = ?', [label, id]);
    if (hidden != null) db.execute('UPDATE accounts SET is_hidden = ? WHERE id = ?', [hidden ? 1 : 0, id]);
    if (balance != null) {
      db.execute('UPDATE accounts SET balance = ?, balance_at = ? WHERE id = ?',
          [balance, DateTime.now().millisecondsSinceEpoch, id]);
    }
  }

  // ---------------------------------------------------------------- import
  /// Parses and stores [messages]. Safe to call repeatedly with the same messages.
  ImportResult importSms(List<RawSms> messages) {
    final cz = categorizer();
    var added = 0, dup = 0, unrec = 0, maxId = lastSmsId;
    // Oldest first, so balances always end on the newest message whatever order the phone gave.
    final ordered = [...messages]..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    inTransaction(db, () {
      for (final m in ordered) {
        if (m.id > maxId) maxId = m.id;
        final provider = providerForSender(m.address);
        if (provider == null) continue;
        final p = parseBody(provider.id, m.body);
        if (p == null) {
          if (_looksFinancial(m.body)) {
            db.execute('INSERT OR IGNORE INTO unparsed(sms_id, provider, body, received_at) VALUES (?, ?, ?, ?)',
                [m.id, provider.id, m.body, m.date.millisecondsSinceEpoch]);
            if (db.updatedRows > 0) unrec++;
          }
          continue;
        }
        _store(m.id, m.body, m.date, p, cz) ? added++ : dup++;
      }
      added += _retryUnparsed(cz);
      lastSmsId = maxId;
    });
    return ImportResult(added, dup, unrec);
  }

  /// Saves one parsed message. False when it is already stored.
  bool _store(int smsId, String body, DateTime at, ParsedSms p, Categorizer cz) {
    final ms = at.millisecondsSinceEpoch;
    final exists = db.select(
        'SELECT 1 FROM transactions WHERE sms_id = ? OR (occurred_at = ? AND raw = ?) OR (provider = ? AND reference = ?)',
        [smsId, ms, body, p.providerId, p.reference]);
    if (exists.isNotEmpty) return false;
    final acct = accountFor(p.providerId, p.accountHint);
    final cat = cz.categorize(counterparty: p.counterparty, text: body, direction: p.direction, kind: p.kind);
    db.execute(
      'INSERT INTO transactions(account_id, sms_id, provider, direction, kind, amount, fee, vat, balance_after, '
      'counterparty, reference, occurred_at, category_id, raw) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
      [acct, smsId, p.providerId, p.direction.name, p.kind.name, p.amount, p.fee, p.vat, p.balance,
        p.counterparty, p.reference, ms, cat, body],
    );
    _moveBalance(acct, ms, p);
    _pairOwnTransfer(db.lastInsertRowId, acct, ms, p);
    return true;
  }

  /// Money moved between two of the person's own accounts (CBE to Telebirr, say) arrives as one
  /// "out" message and one "in" message. Counted as spending and income it would inflate both, so
  /// a debit and a credit of the same amount on two different accounts within 15 minutes are both
  /// left out of totals. Balances still move. The person can include either again on its page.
  void _pairOwnTransfer(int id, int acct, int ms, ParsedSms p) {
    if (p.kind != TxKind.transfer && p.kind != TxKind.deposit && p.kind != TxKind.withdrawal) return;
    if (getSetting('pair_transfers') == '0') return;
    final other = p.direction == Direction.credit ? Direction.debit : Direction.credit;
    const window = 15 * 60 * 1000;
    final match = db.select(
        'SELECT id FROM transactions WHERE id != ? AND account_id IS NOT NULL AND account_id != ? '
        'AND direction = ? AND is_excluded = 0 AND is_manual = 0 AND abs(amount - ?) < 0.005 '
        'AND occurred_at BETWEEN ? AND ? '
        'AND kind IN (\'transfer\', \'deposit\', \'withdrawal\') ORDER BY abs(occurred_at - ?) LIMIT 1',
        [id, acct, other.name, p.amount, ms - window, ms + window, ms]);
    if (match.isEmpty) return;
    db.execute('UPDATE transactions SET is_excluded = 1 WHERE id IN (?, ?)', [id, match.first['id']]);
  }

  /// Keeps each account at its newest balance. A message that states the balance sets it, unless a
  /// newer one (or a balance the person typed) is already known. A message without a balance moves
  /// the last known balance by its amount and fees, so wallets that leave the balance out stay right.
  void _moveBalance(int acct, int ms, ParsedSms p) {
    final row = db.select('SELECT balance, balance_at FROM accounts WHERE id = ?', [acct]).first;
    final known = (row['balance'] as num?)?.toDouble();
    final knownAt = row['balance_at'] as int?;
    if (knownAt != null && knownAt > ms) return; // An older message: the balance already moved past it.
    double? next = p.balance;
    if (next == null && known != null && knownAt != null && ms > knownAt) {
      next = p.direction == Direction.credit ? known + p.amount : known - p.amount - p.fee - p.vat;
      next = (next * 100).roundToDouble() / 100;
    }
    if (next == null) return;
    db.execute('UPDATE accounts SET balance = ?, balance_at = ? WHERE id = ?', [next, ms, acct]);
  }

  /// Reads the unrecognised messages again: each app update teaches the parser new formats,
  /// so messages that failed before are turned into transactions without any action.
  int _retryUnparsed(Categorizer cz) {
    var n = 0;
    for (final (id, provider, body, at) in unparsed()) {
      final p = parseBody(provider, body);
      if (p == null) continue;
      if (_store(id, body, at, p, cz)) n++;
      dismissUnparsed(id);
    }
    return n;
  }

  static bool _looksFinancial(String body) =>
      RegExp(r'(ETB|birr|ብር)', caseSensitive: false).hasMatch(body) &&
      RegExp(r'\d').hasMatch(body) &&
      !RegExp(r'\b(otp|password|verification code)\b', caseSensitive: false).hasMatch(body);

  List<(int, String, String, DateTime)> unparsed() => db
      .select('SELECT * FROM unparsed ORDER BY received_at DESC')
      .map((r) => (r['sms_id'] as int, r['provider'] as String, r['body'] as String, _date(r['received_at'])!))
      .toList();

  void dismissUnparsed(int smsId) => db.execute('DELETE FROM unparsed WHERE sms_id = ?', [smsId]);

  // ---------------------------------------------------------------- transactions
  List<Tx> transactions() =>
      db.select('SELECT * FROM transactions ORDER BY occurred_at DESC, id DESC').map(_tx).toList();

  Tx? transaction(int id) {
    final r = db.select('SELECT * FROM transactions WHERE id = ?', [id]);
    return r.isEmpty ? null : _tx(r.first);
  }

  int addManual({required Direction direction, required double amount, required DateTime at,
      int? categoryId, String? counterparty, String? note}) {
    final acct = accountFor('cash', null);
    db.execute(
      'INSERT INTO transactions(account_id, provider, direction, kind, amount, occurred_at, category_id, '
      'counterparty, note, is_manual) VALUES (?,?,?,?,?,?,?,?,?,1)',
      [acct, 'cash', direction.name, TxKind.other.name, amount, at.millisecondsSinceEpoch, categoryId,
        counterparty, note],
    );
    return db.lastInsertRowId;
  }

  void updateTx(Tx t) => db.execute(
        'UPDATE transactions SET category_id = ?, note = ?, is_excluded = ?, amount = ?, direction = ?, '
        'counterparty = ?, occurred_at = ? WHERE id = ?',
        [t.categoryId, t.note, t.excluded ? 1 : 0, t.amount, t.direction.name, t.counterparty,
          t.occurredAt.millisecondsSinceEpoch, t.id],
      );

  void deleteTx(int id) => db.execute('DELETE FROM transactions WHERE id = ?', [id]);

  /// Applies [categoryId] to every transaction whose counterparty contains [pattern].
  int recategorize(String pattern, int categoryId) {
    db.execute(
      "UPDATE transactions SET category_id = ? WHERE lower(coalesce(counterparty, '')) LIKE ? ESCAPE '\\'",
      [categoryId, '%${_escapeLike(pattern.toLowerCase())}%'],
    );
    return db.updatedRows;
  }

  static String _escapeLike(String s) => s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  Tx _tx(Row r) => Tx(
        id: r['id'] as int,
        accountId: r['account_id'] as int?,
        providerId: r['provider'] as String,
        direction: directionFromName(r['direction'] as String),
        kind: kindFromName(r['kind'] as String),
        amount: (r['amount'] as num).toDouble(),
        fee: (r['fee'] as num).toDouble(),
        vat: (r['vat'] as num).toDouble(),
        balanceAfter: (r['balance_after'] as num?)?.toDouble(),
        counterparty: r['counterparty'] as String?,
        reference: r['reference'] as String?,
        occurredAt: _date(r['occurred_at'])!,
        categoryId: r['category_id'] as int?,
        note: r['note'] as String?,
        raw: r['raw'] as String?,
        manual: r['is_manual'] == 1,
        excluded: r['is_excluded'] == 1,
        smsId: r['sms_id'] as int?,
      );

  static DateTime? _date(Object? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms as int);

  // ---------------------------------------------------------------- categories & rules
  List<Category> categories() => db
      .select('SELECT * FROM categories ORDER BY is_income, name')
      .map((r) => Category(
            id: r['id'] as int,
            name: r['name'] as String,
            nameAm: r['name_am'] as String,
            icon: r['icon'] as String,
            color: r['color'] as int,
            isIncome: r['is_income'] == 1,
            builtin: r['is_builtin'] == 1,
          ))
      .toList();

  int addCategory(String name, {required String icon, required int color, bool income = false}) {
    db.execute('INSERT INTO categories(name, icon, color, is_income) VALUES (?, ?, ?, ?)',
        [name, icon, color, income ? 1 : 0]);
    return db.lastInsertRowId;
  }

  void deleteCategory(int id) => db.execute('DELETE FROM categories WHERE id = ?', [id]);

  List<Rule> rules() => db
      .select('SELECT * FROM rules ORDER BY priority DESC, id')
      .map((r) => Rule(
          id: r['id'] as int, pattern: r['pattern'] as String, categoryId: r['category_id'] as int,
          priority: r['priority'] as int))
      .toList();

  void addRule(String pattern, int categoryId) {
    final p = pattern.trim();
    if (p.isEmpty) return;
    db.execute('DELETE FROM rules WHERE lower(pattern) = lower(?)', [p]);
    db.execute('INSERT INTO rules(pattern, category_id, priority) VALUES (?, ?, 10)', [p, categoryId]);
  }

  void deleteRule(int id) => db.execute('DELETE FROM rules WHERE id = ?', [id]);

  Categorizer categorizer() => Categorizer(rules: rules(), categories: categories(), learned: _learnedCategories());

  /// The category each counterparty was filed under most often.
  Map<String, int> _learnedCategories() {
    final out = <String, int>{};
    for (final r in db.select(
        'SELECT lower(trim(counterparty)) AS cp, category_id, count(*) AS n FROM transactions '
        'WHERE counterparty IS NOT NULL AND category_id IS NOT NULL GROUP BY cp, category_id ORDER BY n DESC')) {
      out.putIfAbsent(r['cp'] as String, () => r['category_id'] as int);
    }
    return out;
  }

  // ---------------------------------------------------------------- budgets & goals
  List<Budget> budgets() => db
      .select('SELECT * FROM budgets ORDER BY id')
      .map((r) => Budget(
          id: r['id'] as int, categoryId: r['category_id'] as int,
          monthlyLimit: (r['monthly_limit'] as num).toDouble(), rollover: r['rollover'] == 1))
      .toList();

  void setBudget(int categoryId, double limit, {bool rollover = false}) => db.execute(
      'INSERT INTO budgets(category_id, monthly_limit, rollover) VALUES (?, ?, ?) '
      'ON CONFLICT(category_id) DO UPDATE SET monthly_limit = excluded.monthly_limit, rollover = excluded.rollover',
      [categoryId, limit, rollover ? 1 : 0]);

  void deleteBudget(int id) => db.execute('DELETE FROM budgets WHERE id = ?', [id]);

  List<Goal> goals() => db
      .select('SELECT * FROM goals ORDER BY id')
      .map((r) => Goal(
            id: r['id'] as int,
            name: r['name'] as String,
            target: (r['target'] as num).toDouble(),
            saved: (r['saved'] as num).toDouble(),
            deadline: _date(r['deadline']),
            kind: r['kind'] == 'balance' ? GoalKind.balance : GoalKind.manual,
            accountIds: [
              for (final p in (r['account_ids'] as String).split(','))
                if (int.tryParse(p) != null) int.parse(p),
            ],
          ))
      .toList();

  void saveGoal({int? id, required String name, required double target, double saved = 0, DateTime? deadline,
      GoalKind kind = GoalKind.manual, List<int> accountIds = const []}) {
    final args = [name, target, saved, deadline?.millisecondsSinceEpoch, kind.name, accountIds.join(',')];
    if (id == null) {
      db.execute('INSERT INTO goals(name, target, saved, deadline, kind, account_ids) VALUES (?, ?, ?, ?, ?, ?)', args);
    } else {
      db.execute('UPDATE goals SET name = ?, target = ?, saved = ?, deadline = ?, kind = ?, account_ids = ? WHERE id = ?',
          [...args, id]);
    }
  }

  void deleteGoal(int id) => db.execute('DELETE FROM goals WHERE id = ?', [id]);

  // ---------------------------------------------------------------- loans & groups
  List<Loan> loans() => db
      .select('SELECT * FROM loans ORDER BY (amount - repaid <= 0.005), coalesce(due, started)')
      .map((r) => Loan(
            id: r['id'] as int,
            person: r['person'] as String,
            side: r['side'] == 'borrowed' ? LoanSide.borrowed : LoanSide.lent,
            amount: (r['amount'] as num).toDouble(),
            repaid: (r['repaid'] as num).toDouble(),
            started: _date(r['started'])!,
            due: _date(r['due']),
            note: r['note'] as String?,
          ))
      .toList();

  void saveLoan({int? id, required String person, required LoanSide side, required double amount,
      double repaid = 0, required DateTime started, DateTime? due, String? note}) {
    final args = [person.trim(), side.name, amount, repaid, started.millisecondsSinceEpoch,
      due?.millisecondsSinceEpoch, (note ?? '').trim().isEmpty ? null : note!.trim()];
    if (id == null) {
      db.execute('INSERT INTO loans(person, side, amount, repaid, started, due, note) VALUES (?,?,?,?,?,?,?)', args);
    } else {
      db.execute('UPDATE loans SET person = ?, side = ?, amount = ?, repaid = ?, started = ?, due = ?, note = ? '
          'WHERE id = ?', [...args, id]);
    }
  }

  void deleteLoan(int id) => db.execute('DELETE FROM loans WHERE id = ?', [id]);

  List<Circle> circles() => db
      .select('SELECT * FROM circles ORDER BY kind, id')
      .map((r) => Circle(
            id: r['id'] as int,
            name: r['name'] as String,
            kind: r['kind'] == 'idir' ? CircleKind.idir : CircleKind.equb,
            amount: (r['amount'] as num).toDouble(),
            intervalDays: r['interval_days'] as int,
            anchor: _date(r['anchor'])!,
            members: r['members'] as int,
            myTurn: _date(r['my_turn']),
            paid: r['paid'] as int,
            received: r['received'] == 1,
          ))
      .toList();

  void saveCircle({int? id, required String name, required CircleKind kind, required double amount,
      required int intervalDays, required DateTime anchor, int members = 1, DateTime? myTurn, int paid = 0,
      bool received = false}) {
    final args = [name.trim(), kind.name, amount, intervalDays, anchor.millisecondsSinceEpoch, members,
      myTurn?.millisecondsSinceEpoch, paid, received ? 1 : 0];
    if (id == null) {
      db.execute('INSERT INTO circles(name, kind, amount, interval_days, anchor, members, my_turn, paid, received) '
          'VALUES (?,?,?,?,?,?,?,?,?)', args);
    } else {
      db.execute('UPDATE circles SET name = ?, kind = ?, amount = ?, interval_days = ?, anchor = ?, members = ?, '
          'my_turn = ?, paid = ?, received = ? WHERE id = ?', [...args, id]);
    }
  }

  void deleteCircle(int id) => db.execute('DELETE FROM circles WHERE id = ?', [id]);

  // ---------------------------------------------------------------- recurring
  List<RecurringItem> recurring() => db
      .select('SELECT * FROM recurring ORDER BY id')
      .map((r) => RecurringItem(
            id: r['id'] as int,
            name: r['name'] as String,
            amount: (r['amount'] as num).toDouble(),
            intervalDays: r['interval_days'] as int,
            anchor: _date(r['anchor'])!,
            status: r['status'] == 'dismissed' ? RecurringStatus.dismissed : RecurringStatus.active,
            manual: r['is_manual'] == 1,
          ))
      .toList();

  /// Adds or updates (matched by [id], else by name for detected items) a recurring payment.
  void saveRecurring({int? id, required String name, required double amount, required int intervalDays,
      required DateTime anchor, RecurringStatus status = RecurringStatus.active, bool manual = false}) {
    final args = [name.trim(), amount, intervalDays, anchor.millisecondsSinceEpoch, status.name, manual ? 1 : 0];
    if (id == null && !manual) {
      db.execute('DELETE FROM recurring WHERE lower(name) = lower(?) AND is_manual = 0', [name.trim()]);
    }
    if (id == null) {
      db.execute('INSERT INTO recurring(name, amount, interval_days, anchor, status, is_manual) VALUES (?,?,?,?,?,?)', args);
    } else {
      db.execute('UPDATE recurring SET name = ?, amount = ?, interval_days = ?, anchor = ?, status = ?, is_manual = ? '
          'WHERE id = ?', [...args, id]);
    }
  }

  void deleteRecurring(int id) => db.execute('DELETE FROM recurring WHERE id = ?', [id]);

  // ---------------------------------------------------------------- snapshot (backup)
  /// Settings that must never travel in a backup (security material).
  static const _localOnlySettings = {
    'last_sms_id', 'auto_backup_uri', 'last_auto_backup', 'auto_backup_key', 'auto_backup_salt',
    'auto_backup_kdf', 'auto_backup_days', 'cloud_backup', 'last_cloud_backup', 'alerts',
  };

  Map<String, dynamic> snapshot() {
    final tables = <String, dynamic>{};
    for (final e in tableColumns.entries) {
      var rows = db.select('SELECT ${e.value.join(', ')} FROM ${e.key}').map((r) => {
            for (final c in e.value) c: r[c],
          });
      if (e.key == 'settings') rows = rows.where((r) => !_localOnlySettings.contains(r['key']));
      tables[e.key] = rows.toList();
    }
    return {'format': 'kise-snapshot', 'schema': schemaVersion, 'tables': tables};
  }

  /// Replaces everything with [snap]. All-or-nothing.
  void restore(Map<String, dynamic> snap) {
    if (snap['format'] != 'kise-snapshot' || snap['schema'] is! int || (snap['schema'] as int) > schemaVersion) {
      throw const FormatException('Not a compatible snapshot');
    }
    final tables = snap['tables'];
    if (tables is! Map<String, dynamic>) throw const FormatException('Missing tables');
    db.execute('PRAGMA foreign_keys = OFF;');
    try {
      inTransaction(db, () {
        for (final name in tableColumns.keys) {
          if (name == 'settings') {
            db.execute('DELETE FROM settings WHERE key NOT IN (${_localOnlySettings.map((_) => '?').join(',')})',
                _localOnlySettings.toList());
          } else {
            db.execute('DELETE FROM $name');
          }
        }
        // Insert parents before children.
        for (final name in ['categories', 'accounts', 'transactions', 'rules', 'budgets', 'goals', 'recurring', 'unparsed',
          'loans', 'circles', 'settings']) {
          final rows = tables[name];
          if (rows == null) continue;
          if (rows is! List) throw const FormatException('Bad table');
          final cols = tableColumns[name]!;
          final st = db.prepare(
              'INSERT OR REPLACE INTO $name(${cols.join(', ')}) VALUES (${cols.map((_) => '?').join(', ')})');
          try {
            for (final row in rows) {
              if (row is! Map) throw const FormatException('Bad row');
              if (name == 'settings' && _localOnlySettings.contains(row['key'])) continue;
              // Backups from an older schema lack newer columns: use their defaults.
              st.execute([
                for (final c in cols) row.containsKey(c) ? _sqlValue(row[c]) : columnDefaults[c],
              ]);
            }
          } finally {
            st.close();
          }
        }
        final bad = db.select('PRAGMA foreign_key_check;');
        if (bad.isNotEmpty) throw const FormatException('Broken references');
        // SMS ids belong to the phone that made the backup. Forget them and read this phone's
        // inbox from the start: messages are matched by text and time, so nothing is doubled
        // and nothing received after the backup is missed.
        db.execute('UPDATE transactions SET sms_id = NULL');
        db.execute('DELETE FROM unparsed');
        db.execute("DELETE FROM settings WHERE key = 'last_sms_id'");
      });
    } finally {
      db.execute('PRAGMA foreign_keys = ON;');
    }
  }

  static Object? _sqlValue(Object? v) {
    if (v == null || v is int || v is double || v is String) return v;
    if (v is bool) return v ? 1 : 0;
    throw const FormatException('Unsupported value');
  }

  /// Deletes every row (used by "Erase all data").
  void eraseAll() {
    db.execute('PRAGMA foreign_keys = OFF;');
    try {
      inTransaction(db, () {
        for (final t in tableColumns.keys) {
          db.execute('DELETE FROM $t');
        }
      });
    } finally {
      db.execute('PRAGMA foreign_keys = ON;');
    }
    seedIfEmpty();
  }
}
