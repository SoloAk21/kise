/// All reads and writes go through this class. Synchronous SQLite calls; the
/// data set of one person is small enough that this stays fast.
library;

import 'dart:math' as math;

import 'package:sqlite3/sqlite3.dart';

import '../core/analytics/balance_check.dart';
import '../core/categorize/categorizer.dart';
import '../core/csv/statement_import.dart' show StatementRow;
import '../core/model/models.dart';
import '../core/owner_name.dart' show greetedPerson, sameFirstName;
import '../core/sms/learned.dart';
import '../core/sms/parser.dart';
import '../core/sms/providers.dart';
import '../core/sms/receipt.dart';
import '../core/sms/reference.dart';
import '../core/sms/secret_codes.dart';
import 'balance_repair.dart';
import 'database.dart';
import 'filing.dart';

class ImportResult {
  const ImportResult(this.added, this.duplicates, this.unrecognised);
  final int added;
  final int duplicates;
  final int unrecognised;
}

class Repository {
  Repository(this.db) {
    onRollback(db, () => _settings = null);
  }
  final Database db;

  void close() => db.close();

  // ---------------------------------------------------------------- settings
  // Screens read settings on every build: keep them in memory, read from SQLite once.
  Map<String, String>? _settings;
  Map<String, String> get _settingsMap => _settings ??= {
    for (final r in db.select('SELECT key, value FROM settings')) r['key'] as String: r['value'] as String,
  };

  String? getSetting(String key) => _settingsMap[key];

  void deleteSetting(String key) {
    db.execute('DELETE FROM settings WHERE key = ?', [key]);
    _settings?.remove(key);
  }

  void setSetting(String key, String value) {
    db.execute('INSERT INTO settings(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value', [
      key,
      value,
    ]);
    _settings?[key] = value;
  }

  /// Raise this whenever the parser or the sender list learns something, so old messages are read again.
  static const parserVersion = 41;

  int get lastSmsId => int.tryParse(getSetting('last_sms_id') ?? '') ?? 0;
  set lastSmsId(int v) => setSetting('last_sms_id', '$v');

  // ---------------------------------------------------------------- seed
  void seedIfEmpty() {
    final n = db.select('SELECT count(*) AS n FROM categories').first['n'] as int;
    if (n > 0) return;
    final st = db.prepare(
      'INSERT INTO categories(name, name_am, icon, color, is_income, is_builtin) VALUES (?, ?, ?, ?, ?, 1)',
    );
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

  /// The fullest form of an account number seen so far, from the masked forms banks print.
  /// Masks of the same length are laid over each other, so "1000****4669" and "1*****234669"
  /// give "100012**4669"; a longer or more complete form replaces a shorter one. Digits only,
  /// with "*" for a hidden digit. Returns [old] when [raw] adds nothing or disagrees with it.
  static String mergeNumber(String old, String? raw) {
    if (raw == null) return old;
    final n = raw.replaceAll(RegExp(r'[xX•]'), '*').replaceAll(RegExp(r'[^0-9*]'), '');
    if (!RegExp(r'\d').hasMatch(n) || n.length < 4) return old;
    int shown(String x) => x.replaceAll('*', '').length;
    if (old.isEmpty) return n;
    if (old.length == n.length) {
      final b = StringBuffer();
      for (var i = 0; i < n.length; i++) {
        final a = old[i], c = n[i];
        if (a != '*' && c != '*' && a != c) return shown(n) > shown(old) ? n : old; // a different account
        b.write(a == '*' ? c : a);
      }
      return b.toString();
    }
    return shown(n) > shown(old) ? n : old;
  }

  /// Learns the account's number from a message: the merged mask goes to `acct_seen_<id>`, and a
  /// number the bank printed in full becomes the card number unless the person typed one.
  void learnNumber(int acct, String? raw) {
    final old = getSetting('acct_seen_$acct') ?? '';
    final best = mergeNumber(old, raw);
    if (best == old) return;
    setSetting('acct_seen_$acct', best);
    if (!best.contains('*') && best.length >= 8 && (getSetting('acct_number_$acct') ?? '').isEmpty) {
      setSetting('acct_number_$acct', best);
    }
  }

  /// Two hints name the same account when one ends with the other: banks mask the same number
  /// as "1*****4449" in one message and "1*********49" in the next.
  static bool sameHint(String a, String b) => a.isNotEmpty && b.isNotEmpty && (a.endsWith(b) || b.endsWith(a));

  /// The account a message belongs to. [p] and [at] let a message that names no account (or an
  /// ambiguous one) be matched by its balance: the account whose last balance, moved by this
  /// message, gives the balance the message states.
  int accountFor(String providerId, String? rawHint, {ParsedSms? p, int? at}) {
    final hint = normalizeHint(rawHint);
    // Accounts split off for someone else ("@yohannes") only take messages that greet that person;
    // splitForeign moves those there after each import.
    final all = db
        .select('SELECT id, number_hint, balance, balance_at FROM accounts WHERE provider = ? ORDER BY id', [
          providerId,
        ])
        .where((r) => !isPersonKey(r['number_hint'] as String))
        .toList();
    if (hint.isEmpty) {
      if (all.length == 1) return all.first['id'] as int;
      if (all.isNotEmpty) {
        final numbered = all.where((r) => (r['number_hint'] as String).isNotEmpty).toList();
        return _bestByBalance(numbered.isEmpty ? all : numbered, p);
      }
    } else {
      final exact = all.where((r) => r['number_hint'] == hint).toList();
      if (exact.isNotEmpty) return exact.first['id'] as int;
      final similar = all.where((r) => sameHint(r['number_hint'] as String, hint)).toList();
      if (similar.isNotEmpty) {
        final id = similar.length == 1 ? similar.first['id'] as int : _bestByBalance(similar, p);
        final row = similar.firstWhere((r) => r['id'] == id);
        if (hint.length > (row['number_hint'] as String).length) _setHint(id, providerId, hint);
        return id;
      }
      // A hint-less placeholder account exists and this is the first numbered one: adopt it.
      final blank = all.where((r) => (r['number_hint'] as String).isEmpty).toList();
      if (blank.length == 1 && blank.length == all.length) {
        final id = blank.first['id'] as int;
        _setHint(id, providerId, hint);
        return id;
      }
    }
    db.execute('INSERT INTO accounts(provider, label, number_hint) VALUES (?, ?, ?)', [
      providerId,
      _label(providerId, hint),
      hint,
    ]);
    return db.lastInsertRowId;
  }

  /// Keeps a label the person typed; replaces one Kise made.
  void _setHint(int id, String providerId, String hint) {
    final old = db.select('SELECT label, number_hint FROM accounts WHERE id = ?', [id]).first;
    final auto = old['label'] == _label(providerId, old['number_hint'] as String);
    db.execute('UPDATE accounts SET number_hint = ?${auto ? ', label = ?' : ''} WHERE id = ?', [
      hint,
      if (auto) _label(providerId, hint),
      id,
    ]);
  }

  /// Picks among [rows] the account this message continues: its balance moved by the message
  /// equals the balance the message states. Otherwise the most recently active account.
  int _bestByBalance(List<Row> rows, ParsedSms? p) {
    final stated = p?.balance;
    if (p != null && stated != null) {
      for (final r in rows) {
        final known = (r['balance'] as num?)?.toDouble();
        if (known == null) continue;
        final moved = p.direction == Direction.credit ? known + p.amount : known - p.amount - p.fee - p.vat;
        if ((moved - stated).abs() < 0.015) return r['id'] as int;
      }
      // No exact fit: charges the message didn't spell out (VAT, levies) leave a small gap. The
      // account whose balance comes closest, within a few birr or 2% of the amount, is the one.
      final tol = math.max(50.0, p.amount * 0.02);
      int? best;
      var bestGap = double.infinity;
      for (final r in rows) {
        final known = (r['balance'] as num?)?.toDouble();
        if (known == null) continue;
        final moved = p.direction == Direction.credit ? known + p.amount : known - p.amount;
        final gap = (moved - stated).abs();
        if (gap <= tol && gap < bestGap) {
          best = r['id'] as int;
          bestGap = gap;
        }
      }
      if (best != null) return best;
    }
    final sorted = [...rows]
      ..sort((a, b) => ((b['balance_at'] as int?) ?? 0).compareTo((a['balance_at'] as int?) ?? 0));
    return sorted.first['id'] as int;
  }

  String _label(String providerId, String hint) {
    final name = providerName(providerId);
    return hint.isEmpty ? name : '$name ••$hint';
  }

  List<Account> accounts({bool includeHidden = false}) => db
      .select('SELECT * FROM accounts ${includeHidden ? '' : 'WHERE is_hidden = 0'} ORDER BY provider, id')
      .map(
        (r) => Account(
          id: r['id'] as int,
          providerId: r['provider'] as String,
          label: r['label'] as String,
          // "@yohannes" keys an account split off for someone else; it has no number to show.
          numberHint: isPersonKey(r['number_hint'] as String) ? '' : r['number_hint'] as String,
          balance: (r['balance'] as num?)?.toDouble(),
          balanceAt: _date(r['balance_at']),
          hidden: r['is_hidden'] == 1,
          inTotal: r['in_total'] != 0,
          whose: whoseFromName(r['whose'] as String?),
        ),
      )
      .toList();

  void updateAccount(int id, {String? label, bool? hidden, double? balance, bool? inTotal, Whose? whose}) {
    if (whose != null) {
      final wasApart = _apart(id);
      db.execute('UPDATE accounts SET whose = ? WHERE id = ?', [whose.name, id]);
      if (_apart(id) != wasApart) _reconsiderPairs(id);
      // Only the person's own account counts by default; a joint one is theirs to switch on.
      inTotal ??= whose == Whose.mine;
    }
    if (inTotal != null) db.execute('UPDATE accounts SET in_total = ? WHERE id = ?', [inTotal ? 1 : 0, id]);
    if (label != null) db.execute('UPDATE accounts SET label = ? WHERE id = ?', [label, id]);
    if (hidden != null) db.execute('UPDATE accounts SET is_hidden = ? WHERE id = ?', [hidden ? 1 : 0, id]);
    if (balance != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      setSetting('anchor_$id', '$balance|$now');
      db.execute('UPDATE accounts SET balance = ?, balance_at = ? WHERE id = ?', [balance, now, id]);
    }
  }

  // ---------------------------------------------------------------- import
  /// Parses and stores [messages]. Safe to call repeatedly with the same messages.
  ImportResult importSms(List<RawSms> messages) {
    final cz = categorizer();
    var added = 0, dup = 0, unrec = 0, maxId = lastSmsId;
    final muted = {...?getSetting('muted_providers')?.split(',')};
    final dropped = droppedAccounts;
    // Oldest first, so balances always end on the newest message whatever order the phone gave.
    final ordered = [...messages]
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    inTransaction(db, () {
      for (final m in ordered) {
        if (m.id > maxId) maxId = m.id;
        final provider = providerForSender(m.address);
        if (provider == null || muted.contains(provider.id)) continue;
        // One-time codes and PINs are none of Kise's business: not stored, not even as "unrecognised".
        if (isCodeMessage(m.body)) continue;
        final p = parseBody(provider.id, m.body) ?? _readTaught(provider.id, m.body);
        if (dropped.isNotEmpty && _isDropped(dropped, provider.id, m.body, p?.accountHint)) continue;
        if (p == null) {
          if (whyNotParsed(m.body) == SmsClass.other && _looksFinancial(m.body)) {
            db.execute('INSERT OR IGNORE INTO unparsed(sms_id, provider, body, received_at) VALUES (?, ?, ?, ?)', [
              m.id,
              provider.id,
              maskCodes(m.body),
              m.date.millisecondsSinceEpoch,
            ]);
            if (db.updatedRows > 0) unrec++;
          }
          continue;
        }
        _store(m.id, m.body, m.date, p, cz) ? added++ : dup++;
      }
      added += _retryUnparsed(cz);
      _foldLoanTwins(cz);
      for (final id in _touched) {
        recomputeBalance(id);
      }
      _touched.clear();
      lastSmsId = maxId;
    });
    return ImportResult(added, dup, unrec);
  }

  // ---------------------------------------------------------------- accounts Kise stopped reading
  /// Someone else's accounts the person removed: (provider, key). The key is the account's last
  /// digits, or "@yohannes" for a wallet known only by the name its messages greet.
  List<(String, String)> get droppedAccounts => [
    for (final line in (getSetting('dropped_accounts') ?? '').split('\n'))
      if (line.contains('|')) (line.split('|')[0], line.split('|')[1]),
  ];

  bool _isDropped(List<(String, String)> dropped, String providerId, String body, String? rawHint) {
    final hint = normalizeHint(rawHint);
    for (final (provider, key) in dropped) {
      if (provider != providerId) continue;
      if (isPersonKey(key)) {
        final g = greetedPerson(body);
        if (g != null && sameFirstName(g.first, key.substring(1))) return true;
      } else if (hint == key) {
        return true;
      } else if (sameHint(hint, key)) {
        // A shorter mask could be one of the person's own accounts at the same bank: then it is read.
        final own = db.select('SELECT number_hint FROM accounts WHERE provider = ?', [providerId]);
        if (!own.any((r) => sameHint(r['number_hint'] as String, hint))) return true;
      }
    }
    return false;
  }

  /// Whether [dropAccount] can tell this account's later messages apart from the person's own.
  bool canDrop(int id) =>
      (db.select('SELECT number_hint FROM accounts WHERE id = ?', [id]).firstOrNull?['number_hint'] as String? ?? '')
          .isNotEmpty;

  /// Removes someone else's account with everything Kise kept from it, and skips its messages from
  /// now on. The messages themselves stay in the phone's inbox, so [readDroppedAgain] can undo it.
  void dropAccount(int id) {
    final a = db.select('SELECT provider, number_hint FROM accounts WHERE id = ?', [id]).firstOrNull;
    if (a == null || (a['number_hint'] as String).isEmpty) return;
    final provider = a['provider'] as String, key = a['number_hint'] as String;
    inTransaction(db, () {
      setSetting('dropped_accounts', {...droppedAccounts, (provider, key)}.map((e) => '${e.$1}|${e.$2}').join('\n'));
      for (final t in db.select('SELECT id FROM transactions WHERE account_id = ?', [id])) {
        deleteSetting('shared_tx_${t['id']}');
      }
      db.execute('DELETE FROM transactions WHERE account_id = ?', [id]);
      for (final u in db.select('SELECT sms_id, body FROM unparsed WHERE provider = ?', [provider])) {
        if (_isDropped([(provider, key)], provider, u['body'] as String, null)) dismissUnparsed(u['sms_id'] as int);
      }
      for (final g in db.select("SELECT id, account_ids FROM goals WHERE account_ids != ''")) {
        final ids = (g['account_ids'] as String).split(',').where((e) => e != '$id').join(',');
        db.execute('UPDATE goals SET account_ids = ? WHERE id = ?', [ids, g['id']]);
      }
      for (final k in accountSettings) {
        deleteSetting('$k$id');
      }
      db.execute('DELETE FROM accounts WHERE id = ?', [id]);
    });
  }

  /// Everything kept per account in settings, as key prefixes before the account's id.
  static const accountSettings = [
    'anchor_', 'acct_seen_', 'acct_number_', 'acct_holder_', 'acct_share_', //
    'whose_by_user_', 'whose_auto_', 'whose_ask_', 'whose_ok_',
  ];

  /// Reads a removed account again, its old messages included.
  void readDroppedAgain(String provider, String key) {
    setSetting('dropped_accounts', [
      for (final e in droppedAccounts)
        if (e != (provider, key)) '${e.$1}|${e.$2}',
    ].join('\n'));
    lastSmsId = 0;
  }

  /// Saves one parsed message. False when it is already stored.
  /// Adds a transaction from text the user shared into Kise (a receipt, an extracted screenshot).
  /// False when it is already stored, for example because its SMS came in too.
  bool importText(String text, ParsedSms p, DateTime at) {
    var added = false;
    inTransaction(db, () {
      added = _store(null, text, at, p, categorizer());
      if (added) setSetting('shared_tx_${db.select('SELECT max(id) AS id FROM transactions').first['id']}', '1');
      for (final id in _touched) {
        recomputeBalance(id);
      }
      _touched.clear();
    });
    return added;
  }

  /// Added from text another app shared, so it is no proof that a bank sent it.
  bool isShared(int txId) => getSetting('shared_tx_$txId') == '1';

  /// Removes codes that earlier versions kept inside stored messages.
  void _dropStoredCodes() {
    for (final r in db.select('SELECT sms_id, body FROM unparsed')) {
      final body = r['body'] as String;
      if (isCodeMessage(body)) {
        dismissUnparsed(r['sms_id'] as int);
      } else if (maskCodes(body) != body) {
        db.execute('UPDATE unparsed SET body = ? WHERE sms_id = ?', [maskCodes(body), r['sms_id']]);
      }
    }
    for (final r in db.select('SELECT id, raw FROM transactions WHERE raw IS NOT NULL')) {
      final raw = r['raw'] as String, clean = maskCodes(raw);
      if (clean != raw) db.execute('UPDATE transactions SET raw = ? WHERE id = ?', [clean, r['id']]);
    }
  }

  /// Which statement rows are already in Kise for [accountId]: same reference, or the same amount
  /// and direction within a day either side (a statement has dates; the SMS has the time).
  Set<int> statementDuplicates(List<StatementRow> rows, int accountId) {
    final dup = <int>{};
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      final ms = r.at.millisecondsSinceEpoch;
      final hit = db.select(
        'SELECT 1 FROM transactions WHERE account_id = ? AND deleted_at IS NULL AND ('
        '(reference IS NOT NULL AND reference = ?) OR '
        '(direction = ? AND ABS(amount - ?) < 0.01 AND ABS(occurred_at - ?) < 129600000)) LIMIT 1',
        [accountId, r.reference, r.direction.name, r.amount, ms],
      );
      if (hit.isNotEmpty) dup.add(i);
    }
    return dup;
  }

  /// Adds the statement rows that are not duplicates to [accountId]. Returns how many were added.
  /// The account's balance still comes from its SMS and any balance the user set; statement rows
  /// only add the movements the phone never got a message for.
  int importStatement(List<StatementRow> rows, int accountId) {
    final provider =
        db.select('SELECT provider FROM accounts WHERE id = ?', [accountId]).firstOrNull?['provider'] as String?;
    if (provider == null) return 0;
    var added = 0;
    inTransaction(db, () {
      final skip = statementDuplicates(rows, accountId);
      final cz = categorizer();
      for (var i = 0; i < rows.length; i++) {
        if (skip.contains(i)) continue;
        final r = rows[i];
        final details = r.details == null ? null : (r.details!.length > 60 ? r.details!.substring(0, 60) : r.details);
        final cat = cz.categorize(
          counterparty: details,
          text: r.details ?? '',
          direction: r.direction,
          kind: TxKind.other,
        );
        db.execute(
          'INSERT INTO transactions(account_id, provider, direction, kind, amount, counterparty, reference, '
          'occurred_at, category_id) VALUES (?,?,?,?,?,?,?,?,?)',
          [
            accountId,
            provider,
            r.direction.name,
            TxKind.other.name,
            r.amount,
            details,
            r.reference,
            r.at.millisecondsSinceEpoch,
            cat,
          ],
        );
        added++;
      }
      recomputeBalance(accountId);
    });
    return added;
  }

  /// Corrects what the parser got wrong; the account balance follows.
  void correctTx(int id, {required double amount, required Direction direction}) {
    final acct = db.select('SELECT account_id FROM transactions WHERE id = ?', [id]).firstOrNull?['account_id'] as int?;
    // review = -1: corrected by the person, so a later parser update never reads it again.
    db.execute('UPDATE transactions SET amount = ?, direction = ?, review = -1 WHERE id = ?', [
      amount,
      direction.name,
      id,
    ]);
    if (acct != null) recomputeBalance(acct);
  }

  /// After a parser update, reads the stored messages again: a format read the wrong way before
  /// (a credit-line repayment taken as money in) is corrected, and a message now known not to move
  /// the account (spending on a credit line, airtime received) is removed for good.
  /// Rows the person corrected themselves are left alone.
  void _reparseStored() {
    final touched = <int>{};
    final cz = categorizer();
    for (final r in db.select(
      'SELECT id, account_id, provider, direction, kind, amount, fee, vat, balance_after, raw, counterparty, '
      'category_id, filed FROM transactions '
      'WHERE sms_id IS NOT NULL AND raw IS NOT NULL AND is_manual = 0 AND review >= 0 AND deleted_at IS NULL',
    )) {
      var p = parseBody(r['provider'] as String, r['raw'] as String);
      final acct = r['account_id'] as int?;
      if (p != null && r['kind'] == 'loan' && p.kind != TxKind.loan && _foldedLoan(r)) {
        // A plain wallet credit Kise folded into its loan (_foldLoanTwins) stays the loan.
        p = ParsedSms(
          providerId: p.providerId,
          direction: p.direction,
          kind: TxKind.loan,
          amount: p.amount,
          fee: p.fee,
          vat: p.vat,
          balance: p.balance,
          counterparty: p.counterparty,
          reference: p.reference,
          accountHint: p.accountHint,
          confidence: p.confidence,
        );
      }
      if (p == null) {
        // Only what is now known not to move money (a notice, an advert) goes; the rest stays as it was.
        final why = whyNotParsed(r['raw'] as String);
        if (why == SmsClass.notice || why == SmsClass.promo) {
          db.execute('UPDATE transactions SET deleted_at = -1 WHERE id = ?', [r['id']]);
          if (acct != null) touched.add(acct);
        }
        continue;
      }
      if (acct != null) learnNumber(acct, p.accountHint);
      final turned = p.direction.name != r['direction'];
      _fillDetails(r, p, cz);
      if (!turned &&
          p.kind.name == r['kind'] &&
          p.amount == (r['amount'] as num).toDouble() &&
          p.fee == (r['fee'] as num).toDouble() &&
          p.vat == (r['vat'] as num).toDouble() &&
          p.balance == (r['balance_after'] as num?)?.toDouble()) {
        continue;
      }
      db.execute('UPDATE transactions SET direction = ?, kind = ?, amount = ?, fee = ?, vat = ?, balance_after = ? WHERE id = ?', [
        p.direction.name,
        p.kind.name,
        p.amount,
        p.fee,
        p.vat,
        p.balance,
        r['id'],
      ]);
      if (p.ownMove || (p.kind == TxKind.loan && r['kind'] != 'loan')) {
        db.execute('UPDATE transactions SET is_excluded = 1 WHERE id = ?', [r['id']]);
      } else if (p.kind != TxKind.loan && r['kind'] == 'loan') {
        // Read as a loan by mistake before ("Postpaid to Prepaid" has "repaid" in it): count it again.
        db.execute('UPDATE transactions SET is_excluded = 0 WHERE id = ?', [r['id']]);
      }
      if (turned) {
        // An income category on money that went out (or the other way round) is wrong too.
        final cat = cz.categorize(
          counterparty: p.counterparty,
          text: r['raw'] as String,
          direction: p.direction,
          kind: p.kind,
        );
        db.execute('UPDATE transactions SET category_id = ?, filed = 0 WHERE id = ?', [cat, r['id']]);
      }
      if (acct != null) touched.add(acct);
    }
    for (final a in touched) {
      recomputeBalance(a);
    }
  }

  /// Whether [r] is the account's message of a loan [_foldLoanTwins] joined: its loan message,
  /// set aside, sits next to it.
  bool _foldedLoan(Row r) {
    final at = db.select('SELECT occurred_at FROM transactions WHERE id = ?', [r['id']]).first['occurred_at'] as int;
    return db.select(
      "SELECT 1 FROM transactions WHERE kind = 'loan' AND deleted_at = -1 AND provider = ? AND direction = ? "
      'AND occurred_at BETWEEN ? AND ? LIMIT 1',
      [r['provider'], r['direction'], at - 10 * 60 * 1000, at + 10 * 60 * 1000],
    ).isNotEmpty;
  }

  /// A name or category the parser can now read is filled in where the row had none, and a
  /// category Kise chose is chosen again when the kind of transaction changed. Anything the
  /// person set stays.
  void _fillDetails(Row r, ParsedSms p, Categorizer cz) {
    final raw = r['raw'] as String;
    final oldCp = r['counterparty'] as String?;
    final cp = _betterName(oldCp, p.counterparty) ?? oldCp;
    if (cp != oldCp) db.execute('UPDATE transactions SET counterparty = ? WHERE id = ?', [cp, r['id']]);
    if (r['filed'] != 0) return;
    final cat = r['category_id'] as int?;
    final oldDir = Direction.values.byName(r['direction'] as String);
    final oldKind = TxKind.values.byName(r['kind'] as String);
    final auto = cat == null || cat == cz.categorize(counterparty: oldCp, text: raw, direction: oldDir, kind: oldKind);
    if (!auto) return;
    final now = cz.categorize(counterparty: cp, text: raw, direction: p.direction, kind: p.kind);
    if (now != null && now != cat) db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [now, r['id']]);
  }

  /// The name a newer parser reads, when it fixes what an older one stored: a blank name, a
  /// first letter cut off ("በደ ግርማ" for "ከበደ ግርማ") or letters cased wrongly ("Cmc" for "CMC").
  /// A name the person typed themselves looks nothing like these and is kept.
  static String? _betterName(String? old, String? now) {
    if (now == null || now == old) return null;
    if (old == null) return now;
    if (now.toLowerCase() == old.toLowerCase()) return now;
    if (now.length - old.length <= 2 && now.length > old.length && now.endsWith(old)) return now;
    return null;
  }

  bool _store(int? smsId, String text, DateTime at, ParsedSms p, Categorizer cz) {
    final body = maskCodes(text);
    final ms = at.millisecondsSinceEpoch;
    final exists = db.select(
      // The same alert sent twice (banks do this, minutes apart) has the same amount and the same
      // resulting balance; a shared reference only counts when the amount matches too.
      'SELECT 1 FROM transactions WHERE sms_id = ? OR (occurred_at = ? AND raw = ?) '
      'OR (provider = ? AND reference = ? AND amount = ?) '
      // A time range, and "+provider" so SQLite uses the time index: written as ABS(…) < x, or led
      // by the provider, every new message scanned all earlier ones and big inboxes crawled.
      'OR (+provider = ? AND direction = ? AND amount = ? AND balance_after = ? AND occurred_at > ? AND occurred_at < ?)',
      [
        smsId,
        ms,
        body,
        p.providerId,
        p.reference,
        p.amount,
        p.providerId,
        p.direction.name,
        p.amount,
        p.balance,
        ms - 1800000,
        ms + 1800000,
      ],
    );
    if (exists.isNotEmpty) return false;
    // A reference reused for a different amount (a fee message, a bank that recycles numbers)
    // is kept off this row: references are unique per provider.
    final ref =
        p.reference != null &&
            db.select('SELECT 1 FROM transactions WHERE provider = ? AND reference = ?', [
              p.providerId,
              p.reference,
            ]).isNotEmpty
        ? null
        : p.reference;
    final acct = accountFor(p.providerId, p.accountHint, p: p, at: ms);
    learnNumber(acct, p.accountHint);
    final cat = cz.categorize(counterparty: p.counterparty, text: body, direction: p.direction, kind: p.kind);
    // Borrowed money is not income, and paying it back is not new spending (what it bought was
    // counted when it was spent), so loan messages are left out of totals like a move between your
    // own accounts. Balances still move, and the person can count one again on its page.
    db.execute(
      'INSERT INTO transactions(account_id, sms_id, provider, direction, kind, amount, fee, vat, balance_after, '
      'counterparty, reference, occurred_at, category_id, raw, review, is_excluded) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
      [
        acct,
        smsId,
        p.providerId,
        p.direction.name,
        p.kind.name,
        p.amount,
        p.fee,
        p.vat,
        p.balance,
        p.counterparty,
        ref,
        ms,
        cat,
        body,
        // A transaction number from another day than its message: shown for checking, never dropped.
        p.confidence == Confidence.medium ||
                (smsId != null &&
                    referenceFits(p.providerId, p.reference, at, body: body, written: textDate(body)) == false)
            ? 1
            : 0,
        p.kind == TxKind.loan || p.ownMove ? 1 : 0,
      ],
    );
    _moveBalance(acct, ms, p);
    _touched.add(acct);
    _pairOwnTransfer(db.lastInsertRowId, acct, ms, p);
    return true;
  }

  /// Lenders send two messages for one loan: one about the loan, with no balance, and one from the
  /// account, with the balance. telebirr: "Your credit request … is successful. The credit amount is
  /// ETB 1,500.00" and "Your telebirr account has been credited with ETB 1,500.00 … balance is …".
  /// CBE Fast Loan: "Your loan of ETB 5,000 … has been disbursed" and "your loan of ETB 4,950.00 has
  /// been disbursed to your account … Disaster Response Fee … of ETB 50.00 … balance"; and on
  /// repayment "ETB 5,300.00 is paid on … for Loan Id" next to "A debit transaction of ETB 5,300.00
  /// … balance". Kept apart, the borrowed money was counted as income (or the repayment as spending)
  /// and the balance moved twice. The account's message becomes the loan (left out of totals, with
  /// the lender's name) and the message without a balance is set aside.
  void _foldLoanTwins(Categorizer cz) {
    const window = 10 * 60 * 1000;
    for (final loan in db.select(
      'SELECT id, account_id, provider, direction, amount, occurred_at, counterparty FROM transactions '
      "WHERE kind = 'loan' AND balance_after IS NULL AND is_manual = 0 AND deleted_at IS NULL",
    )) {
      final dir = loan['direction'] as String;
      final twin = db.select(
        'SELECT id, account_id, raw, kind, counterparty, category_id, filed FROM transactions WHERE id != ? AND provider = ? '
        "AND direction = ? AND kind IN ('other', 'loan', 'transfer') AND balance_after IS NOT NULL "
        'AND is_manual = 0 AND deleted_at IS NULL '
        // The same sum, or (a loan paid out) the sum less the fee taken from it.
        'AND (abs(amount - ?) < 0.005 OR (direction = \'credit\' AND abs(amount + fee + vat - ?) < 0.005)) '
        'AND occurred_at BETWEEN ? AND ? ORDER BY abs(occurred_at - ?) LIMIT 1',
        [
          loan['id'],
          loan['provider'],
          dir,
          loan['amount'],
          loan['amount'],
          (loan['occurred_at'] as int) - window,
          (loan['occurred_at'] as int) + window,
          loan['occurred_at'],
        ],
      );
      if (twin.isEmpty) continue;
      final t = twin.first;
      final direction = Direction.values.byName(dir);
      final cp = (t['counterparty'] as String?) ?? loan['counterparty'] as String?;
      final raw = (t['raw'] as String?) ?? '';
      final oldCat = cz.categorize(
        counterparty: t['counterparty'] as String?,
        text: raw,
        direction: direction,
        kind: TxKind.values.byName(t['kind'] as String),
      );
      final cat = t['filed'] == 0 && (t['category_id'] == null || t['category_id'] == oldCat)
          ? cz.categorize(counterparty: cp, text: raw, direction: direction, kind: TxKind.loan)
          : t['category_id'];
      db.execute(
        "UPDATE transactions SET kind = 'loan', is_excluded = 1, counterparty = ?, category_id = ? WHERE id = ?",
        [cp, cat, t['id']],
      );
      db.execute('UPDATE transactions SET deleted_at = -1 WHERE id = ?', [loan['id']]);
      for (final a in [loan['account_id'], t['account_id']]) {
        if (a != null) _touched.add(a as int);
      }
    }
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
      'SELECT id, account_id FROM transactions WHERE id != ? AND account_id IS NOT NULL AND account_id != ? '
      'AND direction = ? AND is_excluded = 0 AND is_manual = 0 AND deleted_at IS NULL AND abs(amount - ?) < 0.005 '
      'AND occurred_at BETWEEN ? AND ? '
      'AND kind IN (\'transfer\', \'deposit\', \'withdrawal\') ORDER BY abs(occurred_at - ?) LIMIT 1',
      [id, acct, other.name, p.amount, ms - window, ms + window, ms],
    );
    if (match.isEmpty) return;
    // Money between the person's own account and a business's or someone else's really leaves or
    // reaches their pocket (paying into the shop, a salary from the company): both sides stay counted.
    if (_apart(acct) != _apart(match.first['account_id'] as int)) return;
    db.execute('UPDATE transactions SET is_excluded = 1 WHERE id IN (?, ?)', [id, match.first['id']]);
  }

  /// After account [acct] becomes (or stops being) a business's or someone else's, its transfers
  /// with the person's own accounts are paired again by the rule in [_pairOwnTransfer]: unpaired
  /// when they now cross between the person's money and someone else's, paired when they no longer do.
  void _reconsiderPairs(int acct) {
    const window = 15 * 60 * 1000;
    final apart = _apart(acct);
    if (!apart && getSetting('pair_transfers') == '0') return;
    final mine = db.select(
      'SELECT id, direction, amount, occurred_at, is_excluded FROM transactions WHERE account_id = ? '
      "AND is_manual = 0 AND deleted_at IS NULL AND kind IN ('transfer', 'deposit', 'withdrawal')",
      [acct],
    );
    for (final t in mine) {
      final excluded = t['is_excluded'] as int;
      // Now apart: undo pairs made earlier (both sides left out). No longer apart: pair what's counted.
      if ((apart && excluded == 0) || (!apart && excluded == 1)) continue;
      final other = t['direction'] == Direction.credit.name ? Direction.debit.name : Direction.credit.name;
      final ms = t['occurred_at'] as int;
      final match = db.select(
        "SELECT t.id FROM transactions t JOIN accounts a ON a.id = t.account_id AND a.whose IN ('mine', 'joint') "
        'WHERE t.account_id != ? AND t.direction = ? AND t.is_excluded = ? AND t.is_manual = 0 '
        'AND t.deleted_at IS NULL AND abs(t.amount - ?) < 0.005 AND t.occurred_at BETWEEN ? AND ? '
        "AND t.kind IN ('transfer', 'deposit', 'withdrawal') ORDER BY abs(t.occurred_at - ?) LIMIT 1",
        [acct, other, excluded, t['amount'], ms - window, ms + window, ms],
      );
      if (match.isEmpty) continue;
      db.execute('UPDATE transactions SET is_excluded = ? WHERE id IN (?, ?)', [
        apart ? 0 : 1,
        t['id'],
        match.first['id'],
      ]);
    }
  }

  /// The key of an account Kise split off for someone the messages greet: "@yohannes".
  static bool isPersonKey(String hint) => hint.startsWith('@');

  /// Moves messages that greet someone other than the person ([owner], their first name) out of
  /// the person's accounts, so a friend's SIM in their phone doesn't count as their money. A
  /// numbered account whose messages only ever greet that other person becomes "someone else's"
  /// as it is; otherwise the messages move to an account of the same bank or wallet kept for
  /// that person ("telebirr · Yohannes"). Both are left out of the person's totals and marked as
  /// set by Kise. Accounts whose owner the person chose are never touched. A name greeted as often
  /// as the person's own is left alone: Kise can't tell which of the two is the person. Returns
  /// true if anything changed.
  bool splitForeign(String owner) {
    final rows = db.select(
      'SELECT t.id, t.account_id, t.raw, a.provider, a.number_hint FROM transactions t '
      'JOIN accounts a ON a.id = t.account_id '
      "WHERE t.is_manual = 0 AND t.deleted_at IS NULL AND t.raw LIKE '%Dear%' AND a.provider != 'cash'",
    );
    var ownerCount = 0;
    final perName = <String, int>{};
    final ownHere = <int, int>{};
    final foreign = <int, List<(int, String, String)>>{}; // account -> (tx, first, full)
    final providerOf = <int, String>{}, hintOf = <int, String>{};
    for (final r in rows) {
      final g = greetedPerson(r['raw'] as String);
      if (g == null) continue;
      final acct = r['account_id'] as int;
      providerOf[acct] = r['provider'] as String;
      hintOf[acct] = r['number_hint'] as String;
      if (sameFirstName(g.first, owner)) {
        ownerCount++;
        ownHere[acct] = (ownHere[acct] ?? 0) + 1;
      } else {
        final key = g.first.toLowerCase();
        perName[key] = (perName[key] ?? 0) + 1;
        foreign.putIfAbsent(acct, () => []).add((r['id'] as int, g.first, g.full));
      }
    }
    if (foreign.isEmpty) return false;
    final touched = <int>{}, apartNow = <int>{};
    inTransaction(db, () {
      for (final MapEntry(key: acct, value: list) in foreign.entries) {
        final hint = hintOf[acct]!;
        if (isPersonKey(hint) || getSetting('whose_by_user_$acct') == '1') continue;
        // Only a name greeted less often than the person: the bank calling them by a nickname, or a
        // name read wrongly, must not move their own money out.
        final keep = list.where((e) => perName[e.$2.toLowerCase()]! < ownerCount).toList();
        if (keep.isEmpty) continue;
        final names = {for (final e in keep) e.$2.toLowerCase()};
        // A numbered account that never greets the person: the whole account is someone else's.
        if (hint.isNotEmpty && (ownHere[acct] ?? 0) == 0 && names.length == 1 && keep.length == list.length) {
          if (_apart(acct)) continue;
          final full = keep.map((e) => e.$3).reduce((a, b) => b.length > a.length ? b : a);
          db.execute("UPDATE accounts SET whose = 'other', in_total = 0 WHERE id = ?", [acct]);
          setSetting('whose_auto_$acct', '1');
          if ((getSetting('acct_holder_$acct') ?? '').isEmpty) setSetting('acct_holder_$acct', full);
          apartNow.add(acct);
          continue;
        }
        // A numbered account that greets the person and someone else: two holders of one account.
        // A friend's SIM can't share the person's account number, so this is a joint account.
        if (hint.isNotEmpty) {
          if (getSetting('whose_auto_$acct') == null &&
              db.select("SELECT 1 FROM accounts WHERE id = ? AND whose = 'mine'", [acct]).isNotEmpty) {
            db.execute("UPDATE accounts SET whose = 'joint', in_total = 0 WHERE id = ?", [acct]);
            setSetting('whose_auto_$acct', '1');
            touched.add(acct);
          }
          continue;
        }
        // No account number (a wallet tied to a SIM): each person's messages get their own account.
        final provider = providerOf[acct]!;
        for (final (tx, first, full) in keep) {
          final key = '@${first.toLowerCase()}';
          var to =
              db.select('SELECT id FROM accounts WHERE provider = ? AND number_hint = ?', [
                    provider,
                    key,
                  ]).firstOrNull?['id']
                  as int?;
          if (to == null) {
            db.execute(
              "INSERT INTO accounts(provider, label, number_hint, whose, in_total) VALUES (?, ?, ?, 'other', 0)",
              [provider, '${providerName(provider)} · $first', key],
            );
            to = db.lastInsertRowId;
            setSetting('whose_auto_$to', '1');
            setSetting('acct_holder_$to', full);
          } else if (full.length > (getSetting('acct_holder_$to') ?? '').length &&
              getSetting('whose_by_user_$to') == null) {
            setSetting('acct_holder_$to', full);
          }
          db.execute('UPDATE transactions SET account_id = ? WHERE id = ?', [to, tx]);
          touched
            ..add(acct)
            ..add(to);
          apartNow.add(to);
        }
      }
      // Pairs made while these sat in the person's accounts ("moved between your own accounts")
      // are money in or out after all.
      for (final a in apartNow) {
        _reconsiderPairs(a);
      }
      for (final a in touched) {
        recomputeBalance(a);
      }
    });
    return touched.isNotEmpty || apartNow.isNotEmpty;
  }

  bool _apart(int acct) {
    final w = db.select('SELECT whose FROM accounts WHERE id = ?', [acct]).firstOrNull?['whose'] as String?;
    return w == Whose.business.name || w == Whose.other.name;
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

  final _touched = <int>{};

  /// Works an account's balance out from its whole history: the newest balance a message states
  /// (or one the person typed), moved by every later message that states none. Rebuilding it this
  /// way, instead of nudging a stored number, means a late, missing or doubled message can't
  /// leave it wrong for good.
  void recomputeBalance(int acct) {
    // In the bank's order: when two messages overtook each other, the balance is the later one's.
    var latest = 0;
    final events = <(int, double?, double)>[
      for (final e in checkBalances(acct, balanceEvents(acct, onlyMessages: true)).order)
        // Never earlier than the message before, so sorting in a typed balance keeps this order.
        (latest = math.max(latest, e.at.millisecondsSinceEpoch), e.stated, e.change),
    ]; // (time, stated balance, change)
    if (events.isEmpty) return; // Nothing from messages: keep what the person typed.
    final anchor = getSetting('anchor_$acct')?.split('|');
    if (anchor != null && anchor.length == 2) {
      final v = double.tryParse(anchor[0]), t = int.tryParse(anchor[1]);
      if (v != null && t != null) {
        events.add((t, v, 0));
        events.sort((a, b) => a.$1.compareTo(b.$1)); // Stable: a typed balance follows messages of the same time.
      }
    }
    double? bal;
    int? at;
    for (final (t, stated, change) in events) {
      if (stated != null) {
        bal = stated;
      } else if (bal != null) {
        bal = ((bal + change) * 100).roundToDouble() / 100;
      }
      if (bal != null) at = t;
    }
    if (bal == null) return;
    db.execute('UPDATE accounts SET balance = ?, balance_at = ? WHERE id = ?', [bal, at, acct]);
    recheckBalances(acct);
  }

  /// Repairs accounts and balances saved by earlier versions; safe to run on every start.
  /// Merges accounts that are one real account under two masks, folds a number-less copy into
  /// the provider's only numbered account, then rebuilds every balance.
  void reconcile() {
    inTransaction(db, () {
      emptyTrash(all: false);
      if (getSetting('codes_v1') == null) {
        _dropStoredCodes();
        setSetting('codes_v1', '1');
      }
      if (getSetting('joint_v1') == null) {
        // Accounts Kise itself found to be joint used to count in net worth; now that is the
        // person's to switch on. One they marked joint themselves keeps their setting.
        for (final a in db.select("SELECT id FROM accounts WHERE whose = 'joint' AND in_total = 1")) {
          if (getSetting('whose_auto_${a['id']}') == '1') {
            db.execute('UPDATE accounts SET in_total = 0 WHERE id = ?', [a['id']]);
          }
        }
        setSetting('joint_v1', '1');
      }
      // The parser learned new formats or senders: read the whole inbox again once. Messages
      // already imported are skipped by their id, so this only adds what was missed.
      if (getSetting('categories_v6') == null) {
        _addNewCategories(from: const [], to: const []); // Other spending, Loan repayment, Loan received
        setSetting('categories_v6', '1');
      }
      if ((int.tryParse(getSetting('parser_version') ?? '') ?? 0) < parserVersion) {
        lastSmsId = 0;
        _reparseStored();
        _foldLoanTwins(categorizer());
        for (final id in _touched) {
          recomputeBalance(id);
        }
        _touched.clear();
        setSetting('parser_version', '$parserVersion');
      }
      if (getSetting('balance_v2') == null) {
        // A balance typed by the person carries a time no message has: keep it as an anchor.
        for (final a in db.select('SELECT id, balance, balance_at FROM accounts WHERE balance IS NOT NULL')) {
          final at = a['balance_at'] as int?;
          if (at == null) continue;
          final fromSms = db.select('SELECT 1 FROM transactions WHERE account_id = ? AND occurred_at = ? LIMIT 1', [
            a['id'],
            at,
          ]);
          if (fromSms.isEmpty) setSetting('anchor_${a['id']}', '${a['balance']}|$at');
        }
        setSetting('balance_v2', '1');
      }
      final byProvider = <String, List<Row>>{};
      for (final a in db.select('SELECT id, provider, number_hint FROM accounts ORDER BY id')) {
        if (isPersonKey(a['number_hint'] as String)) continue; // Someone else's: never merged into the person's.
        byProvider.putIfAbsent(a['provider'] as String, () => []).add(a);
      }
      for (final list in byProvider.values) {
        final numbered = list.where((r) => (r['number_hint'] as String).isNotEmpty).toList()
          ..sort((a, b) => (b['number_hint'] as String).length.compareTo((a['number_hint'] as String).length));
        final gone = <int>{};
        for (final keep in numbered) {
          if (gone.contains(keep['id'])) continue;
          for (final other in numbered) {
            if (other['id'] == keep['id'] || gone.contains(other['id'])) continue;
            final k = keep['number_hint'] as String, o = other['number_hint'] as String;
            // Only merge when exactly one longer account matches the shorter mask.
            if (o.length < k.length &&
                k.endsWith(o) &&
                numbered.where((n) => n['id'] != other['id'] && (n['number_hint'] as String).endsWith(o)).length == 1) {
              _mergeAccount(other['id'] as int, keep['id'] as int);
              gone.add(other['id'] as int);
            }
          }
        }
        final left = numbered.where((n) => !gone.contains(n['id'])).toList();
        final blank = list.where((r) => (r['number_hint'] as String).isEmpty).toList();
        if (left.length == 1) {
          for (final b in blank) {
            _mergeAccount(b['id'] as int, left.first['id'] as int);
          }
        }
      }
      for (final a in db.select('SELECT id FROM accounts')) {
        recomputeBalance(a['id'] as int);
      }
      if (getSetting('categories_v2') == null) {
        _refileCategories();
        setSetting('categories_v2', '1');
      }
      if (getSetting('filed_v1') == null) {
        _markFiledByHand();
        setSetting('filed_v1', '1');
      }
      if (getSetting('categories_v3') == null) {
        _addNewCategories();
        setSetting('categories_v3', '1');
      }
      if (getSetting('categories_v4') == null) {
        _addNewCategories(from: const ['Bills & utilities', 'Transfers out'], to: const ['Insurance', 'Taxes & fees']);
        setSetting('categories_v4', '1');
      }
    });
  }

  /// Adds built-in categories that came with an update (Car & fuel, Charity & faith), then moves
  /// the transactions Kise had filed under the broader one: fuel out of Transport, gifts to a
  /// church out of Transfers out.
  void _addNewCategories({
    List<String> from = const ['Transport', 'Transfers out'],
    List<String> to = const ['Car & fuel', 'Charity & faith'],
  }) {
    final have = {for (final r in db.select('SELECT name FROM categories')) r['name'] as String};
    final st = db.prepare(
      'INSERT INTO categories(name, name_am, icon, color, is_income, is_builtin) VALUES (?, ?, ?, ?, ?, 1)',
    );
    for (final c in builtinCategories) {
      if (!have.contains(c.$1)) st.execute([c.$1, c.$2, c.$3, c.$4, c.$5 ? 1 : 0]);
    }
    st.close();
    final ids = {for (final c in categories()) c.name: c.id};
    final fromIds = {for (final n in from) ids[n], null};
    final toIds = {for (final n in to) ids[n]};
    final cz = categorizer();
    for (final r in db.select(
      'SELECT id, counterparty, raw, direction, kind, category_id FROM transactions '
      "WHERE is_manual = 0 AND filed = 0 AND raw IS NOT NULL AND direction = 'debit'",
    )) {
      if (!fromIds.contains(r['category_id'])) continue;
      final now = cz.categorize(
        counterparty: r['counterparty'] as String?,
        text: r['raw'] as String,
        direction: Direction.debit,
        kind: TxKind.values.byName(r['kind'] as String),
      );
      if (now != null && toIds.contains(now)) {
        db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [now, r['id']]);
      }
    }
  }

  /// Files again, with the better rules, the transactions whose category Kise chose. One the
  /// person picked (it differs from what Kise would have chosen) is never touched.
  void _refileCategories() {
    final rows = db.select(
      'SELECT id, counterparty, raw, direction, kind, category_id FROM transactions '
      'WHERE is_manual = 0 AND filed = 0 AND raw IS NOT NULL',
    );
    if (rows.isEmpty) return;
    final old = categorizer();
    final auto = <Row>[];
    final picked = <String, Map<int, int>>{};
    for (final r in rows) {
      final dir = Direction.values.byName(r['direction'] as String);
      final kind = TxKind.values.byName(r['kind'] as String);
      final was = old.categorize(
        counterparty: r['counterparty'] as String?,
        text: r['raw'] as String,
        direction: dir,
        kind: kind,
        legacy: true,
      );
      if (was == r['category_id']) {
        auto.add(r);
      } else if (r['counterparty'] != null && r['category_id'] != null) {
        final m = picked.putIfAbsent((r['counterparty'] as String).trim().toLowerCase(), () => {});
        m[r['category_id'] as int] = (m[r['category_id'] as int] ?? 0) + 1;
      }
    }
    final learned = {
      for (final e in picked.entries)
        e.key: (e.value.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key,
    };
    final cz = Categorizer(rules: rules(), categories: categories(), learned: learned);
    for (final r in auto) {
      final now = cz.categorize(
        counterparty: r['counterparty'] as String?,
        text: r['raw'] as String,
        direction: Direction.values.byName(r['direction'] as String),
        kind: TxKind.values.byName(r['kind'] as String),
      );
      if (now != r['category_id']) db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [now, r['id']]);
    }
  }

  /// Before Kise kept who chose a category: one that neither its rules nor the payee's usual category
  /// explain was picked by the person, and stays.
  void _markFiledByHand() {
    final now = categorizer();
    final plain = Categorizer(rules: rules(), categories: categories());
    for (final r in db.select(
      'SELECT id, counterparty, raw, direction, kind, category_id FROM transactions '
      'WHERE is_manual = 0 AND filed = 0 AND raw IS NOT NULL AND category_id IS NOT NULL',
    )) {
      int? by(Categorizer cz, {bool legacy = false}) => cz.categorize(
        counterparty: r['counterparty'] as String?,
        text: r['raw'] as String,
        direction: Direction.values.byName(r['direction'] as String),
        kind: TxKind.values.byName(r['kind'] as String),
        legacy: legacy,
      );
      final cat = r['category_id'];
      if (cat == by(now) || cat == by(plain) || cat == by(plain, legacy: true)) {
        // Typed reasons are read since the same build.
        final better = reasonOf(r['raw'] as String) == null ? null : by(now);
        if (better != null && better != cat) {
          db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [better, r['id']]);
        }
        continue;
      }
      db.execute('UPDATE transactions SET filed = ${Filed.once} WHERE id = ?', [r['id']]);
    }
  }

  void _mergeAccount(int from, int into) {
    db.execute('UPDATE transactions SET account_id = ? WHERE account_id = ?', [into, from]);
    final old = db.select('SELECT is_hidden, whose, in_total FROM accounts WHERE id = ?', [from]).first;
    if (old['is_hidden'] == 0) db.execute('UPDATE accounts SET is_hidden = 0 WHERE id = ?', [into]);
    // A choice made on the copy that goes away (joint, business, someone else's) carries over.
    if (old['whose'] != Whose.mine.name) {
      db.execute("UPDATE accounts SET whose = ?, in_total = ? WHERE id = ? AND whose = 'mine'", [
        old['whose'],
        old['in_total'],
        into,
      ]);
    }
    for (final g in db.select('SELECT id, account_ids FROM goals WHERE account_ids != \'\'')) {
      final ids = (g['account_ids'] as String).split(',').map((e) => e == '$from' ? '$into' : e).toSet().join(',');
      db.execute('UPDATE goals SET account_ids = ? WHERE id = ?', [ids, g['id']]);
    }
    final anchor = getSetting('anchor_$from');
    if (anchor != null && getSetting('anchor_$into') == null) setSetting('anchor_$into', anchor);
    deleteSetting('anchor_$from');
    final seen = mergeNumber(getSetting('acct_seen_$into') ?? '', getSetting('acct_seen_$from'));
    if (seen.isNotEmpty) setSetting('acct_seen_$into', seen);
    final typed = getSetting('acct_number_$from');
    if (typed != null && (getSetting('acct_number_$into') ?? '').isEmpty) setSetting('acct_number_$into', typed);
    final name = getSetting('acct_holder_$from');
    if (name != null && (getSetting('acct_holder_$into') ?? '').isEmpty) setSetting('acct_holder_$into', name);
    deleteSetting('acct_seen_$from');
    deleteSetting('acct_number_$from');
    deleteSetting('acct_holder_$from');
    for (final k in ['whose_by_user_', 'whose_auto_', 'whose_ask_', 'whose_ok_', 'acct_share_']) {
      final v = getSetting('$k$from');
      if (v != null && getSetting('$k$into') == null) setSetting('$k$into', v);
      deleteSetting('$k$from');
    }
    db.execute('DELETE FROM accounts WHERE id = ?', [from]);
  }

  /// Reads the unrecognised messages again: each app update teaches the parser new formats,
  /// so messages that failed before are turned into transactions without any action.
  int _retryUnparsed(Categorizer cz) {
    var n = 0;
    for (final (id, provider, body, at) in unparsed()) {
      final p = parseBody(provider, body) ?? _readTaught(provider, body);
      if (p == null) {
        // Failed payments, codes and adverts move no money, and greetings or notices that only
        // looked like money to older versions: no need to show them.
        if (whyNotParsed(body) != SmsClass.other || !_looksFinancial(body)) dismissUnparsed(id);
        continue;
      }
      if (_store(id, body, at, p, cz)) n++;
      dismissUnparsed(id);
    }
    return n;
  }

  static bool _looksFinancial(String body) => looksFinancial(body);

  // ---------------------------------------------------------------- formats taught on this phone
  List<LearnedFormat>? _taught;
  List<LearnedFormat> get taughtFormats => _taught ??= LearnedFormat.decodeAll(getSetting('taught_formats'));

  ParsedSms? _readTaught(String provider, String body) {
    final p = readLearned(taughtFormats, provider, body);
    // What the built-in parser knows is not money (a code, an advert, a failure) stays that way.
    if (p == null || whyNotParsed(body) != SmsClass.other) return null;
    return p;
  }

  /// The person read an unrecognised message for Kise: it is stored as a transaction, and later
  /// messages of the same shape from the same bank are read the same way. False when the figures
  /// picked are not in the message.
  bool teachFormat(
    int smsId, {
    required String provider,
    required String body,
    required DateTime at,
    required Direction direction,
    required int amountAt,
    int? balanceAt,
  }) {
    final f = LearnedFormat.teach(
      provider: provider,
      body: body,
      direction: direction,
      amountAt: amountAt,
      balanceAt: balanceAt,
    );
    if (f == null) return false;
    inTransaction(db, () {
      // The newest lesson wins for a shape taught twice.
      final kept = [
        f,
        for (final o in taughtFormats)
          if (!(o.provider == f.provider && o.figures == f.figures && o.similarity(f.shape) >= 1)) o,
      ].take(200).toList();
      setSetting('taught_formats', LearnedFormat.encodeAll(kept));
      _taught = kept;
      final p = f.read(provider, body)!;
      // The person just read it: no need to check it again.
      final sure = ParsedSms(
        providerId: p.providerId,
        direction: p.direction,
        kind: p.kind,
        amount: p.amount,
        balance: p.balance,
      );
      _store(smsId, body, at, sure, categorizer());
      dismissUnparsed(smsId);
      _retryUnparsed(categorizer());
      for (final id in _touched) {
        recomputeBalance(id);
      }
      _touched.clear();
    });
    return true;
  }

  /// Forgets every taught format (Settings); transactions already read stay.
  void forgetTaughtFormats() {
    deleteSetting('taught_formats');
    _taught = const [];
  }

  List<(int, String, String, DateTime)> unparsed() => db
      .select('SELECT * FROM unparsed ORDER BY received_at DESC')
      .map((r) => (r['sms_id'] as int, r['provider'] as String, r['body'] as String, _date(r['received_at'])!))
      .toList();

  /// The user looked at a transaction the parser was not sure about and it is right.
  void markReviewed(int id) => db.execute('UPDATE transactions SET review = 0 WHERE id = ?', [id]);

  void dismissUnparsed(int smsId) => db.execute('DELETE FROM unparsed WHERE sms_id = ?', [smsId]);

  // ---------------------------------------------------------------- transactions
  List<Tx> transactions() => db
      .select(
        'SELECT t.*, a.whose AS acct_whose, a.in_total AS acct_in_total FROM transactions t LEFT JOIN accounts a ON a.id = t.account_id '
        'WHERE t.deleted_at IS NULL ORDER BY t.occurred_at DESC, t.id DESC',
      )
      .map(_tx)
      .toList();

  /// Deleted transactions still in the trash, newest deletion first, with when each was deleted.
  List<(Tx, DateTime)> trash() => db
      .select('SELECT * FROM transactions WHERE deleted_at > 0 ORDER BY deleted_at DESC')
      .map((r) => (_tx(r), DateTime.fromMillisecondsSinceEpoch(r['deleted_at'] as int)))
      .toList();

  void restoreTx(int id) {
    final acct = db.select('SELECT account_id FROM transactions WHERE id = ?', [id]).firstOrNull?['account_id'] as int?;
    db.execute('UPDATE transactions SET deleted_at = NULL WHERE id = ?', [id]);
    if (acct != null) recomputeBalance(acct);
  }

  /// Empties the trash: everything in it, or only what was deleted more than 30 days ago.
  void emptyTrash({bool all = true}) {
    final cutoff = DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch;
    db.execute(
      'UPDATE transactions SET deleted_at = -1, raw = NULL, note = NULL, counterparty = NULL '
      'WHERE deleted_at > 0 ${all ? '' : 'AND deleted_at < $cutoff'}',
    );
  }

  Tx? transaction(int id) {
    final r = db.select('SELECT * FROM transactions WHERE id = ?', [id]);
    return r.isEmpty ? null : _tx(r.first);
  }

  int addManual({
    required Direction direction,
    required double amount,
    required DateTime at,
    int? categoryId,
    String? counterparty,
    String? note,
  }) {
    final acct = accountFor('cash', null);
    db.execute(
      'INSERT INTO transactions(account_id, provider, direction, kind, amount, occurred_at, category_id, '
      'counterparty, note, filed, is_manual) VALUES (?,?,?,?,?,?,?,?,?,?,1)',
      [
        acct,
        'cash',
        direction.name,
        TxKind.other.name,
        amount,
        at.millisecondsSinceEpoch,
        categoryId,
        counterparty,
        note,
        categoryId == null ? Filed.byKise : Filed.once,
      ],
    );
    return db.lastInsertRowId;
  }

  void updateTx(Tx t) => db.execute(
    'UPDATE transactions SET category_id = ?, note = ?, is_excluded = ?, amount = ?, direction = ?, '
    'counterparty = ?, occurred_at = ?, splits = ?, review = 0 WHERE id = ?',
    [
      t.categoryId,
      t.note,
      t.excluded ? 1 : 0,
      t.amount,
      t.direction.name,
      t.counterparty,
      t.occurredAt.millisecondsSinceEpoch,
      Tx.encodeSplits(t.splits),
      t.id,
    ],
  );

  /// Moves a transaction to the trash for 30 days. Its balance effect is undone at once.
  void deleteTx(int id) {
    final acct = db.select('SELECT account_id FROM transactions WHERE id = ?', [id]).firstOrNull?['account_id'] as int?;
    db.execute('UPDATE transactions SET deleted_at = ? WHERE id = ?', [DateTime.now().millisecondsSinceEpoch, id]);
    if (acct != null) recomputeBalance(acct);
  }

  /// Applies [categoryId] to every transaction whose counterparty contains [pattern], except the ones
  /// filed by hand.
  int recategorize(String pattern, int categoryId) {
    db.execute("UPDATE transactions SET category_id = ? WHERE lower(coalesce(counterparty, '')) LIKE ? ESCAPE '\\' AND filed = 0", [
      categoryId,
      '%${_escapeLike(pattern.toLowerCase())}%',
    ]);
    return db.updatedRows;
  }

  /// The transaction a shared receipt is for: the same reference, else the same amount within a day
  /// of the receipt's time (only when exactly one fits). Deleted rows are never matched.
  Tx? receiptMatch(Receipt r) {
    const cols = 'SELECT * FROM transactions WHERE deleted_at IS NULL';
    if (r.reference != null) {
      final rows = db.select('$cols AND UPPER(reference) = ? LIMIT 1', [r.reference!.toUpperCase()]);
      if (rows.isNotEmpty) return _tx(rows.first);
      // Some messages carry the reference only inside the text or the receipt link.
      final like = db.select("$cols AND raw LIKE ? ESCAPE '\\' LIMIT 2", ['%${_escapeLike(r.reference!)}%']);
      if (like.length == 1) return _tx(like.first);
    }
    final amount = r.amount;
    final at = r.at;
    if (amount == null || at == null) return null;
    final ms = at.millisecondsSinceEpoch;
    final rows = db.select('$cols AND ABS(amount - ?) < 0.005 AND occurred_at BETWEEN ? AND ?', [
      amount,
      ms - 86400000,
      ms + 86400000,
    ]);
    return rows.length == 1 ? _tx(rows.first) : null;
  }

  /// Fills in what the receipt knows and the message did not: the other side's name, the reason as
  /// the note, the reference, fees, and the person's own account number. Anything the person typed
  /// stays. Returns the fields that changed.
  List<String> applyReceipt(Tx t, Receipt r) {
    final changed = <String>[];
    final credit = t.direction == Direction.credit;
    final other = credit ? r.payer : r.receiver;
    if (other != null && (t.counterparty == null || t.counterparty!.trim().isEmpty)) {
      db.execute('UPDATE transactions SET counterparty = ? WHERE id = ?', [tidyName(other), t.id]);
      changed.add('name');
    }
    if (r.reason != null && (t.note == null || t.note!.trim().isEmpty)) {
      db.execute('UPDATE transactions SET note = ? WHERE id = ?', [r.reason, t.id]);
      changed.add('note');
    }
    if (refile(t.id, reason: r.reason)) changed.add('category');
    if (r.reference != null && (t.reference == null || t.reference!.isEmpty)) {
      final taken = db.select('SELECT 1 FROM transactions WHERE provider = ? AND reference = ?', [
        t.providerId,
        r.reference,
      ]);
      if (taken.isEmpty) {
        db.execute('UPDATE transactions SET reference = ? WHERE id = ?', [r.reference, t.id]);
        changed.add('reference');
      }
    }
    if (t.fee == 0 && t.vat == 0 && (r.fee > 0 || r.vat > 0)) {
      db.execute('UPDATE transactions SET fee = ?, vat = ? WHERE id = ?', [r.fee, r.vat, t.id]);
      changed.add('fee');
      if (t.accountId != null) recomputeBalance(t.accountId!);
    }
    final own = credit ? r.receiverAccount : r.payerAccount;
    if (own != null && t.accountId != null) {
      final before = getSetting('acct_seen_${t.accountId}') ?? '';
      final hint = db.select('SELECT number_hint FROM accounts WHERE id = ?', [t.accountId]);
      final digits = own.replaceAll(RegExp(r'[^0-9*xX]'), '');
      final ending = hint.isEmpty ? '' : hint.first['number_hint'] as String;
      // Only a number that ends like this account's own does: never the other person's.
      if (digits.length >= 6 && (ending.isEmpty || digits.endsWith(ending))) {
        learnNumber(t.accountId!, digits);
        if ((getSetting('acct_seen_${t.accountId}') ?? '') != before) changed.add('account');
      }
    }
    return changed;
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
    splits: Tx.parseSplits(r['splits'] as String?),
    needsReview: r['review'] == 1,
    filedByPerson: r['filed'] != 0,
    whose: r.containsKey('acct_whose') ? whoseFromName(r['acct_whose'] as String?) : Whose.mine,
    accountCounts: !r.containsKey('acct_in_total') || r['acct_in_total'] != 0,
  );

  static DateTime? _date(Object? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms as int);

  // ---------------------------------------------------------------- categories & rules
  List<Category> categories() => db
      .select('SELECT * FROM categories ORDER BY is_income, name')
      .map(
        (r) => Category(
          id: r['id'] as int,
          name: r['name'] as String,
          nameAm: r['name_am'] as String,
          icon: r['icon'] as String,
          color: r['color'] as int,
          isIncome: r['is_income'] == 1,
          builtin: r['is_builtin'] == 1,
        ),
      )
      .toList();

  int addCategory(String name, {required String icon, required int color, bool income = false}) {
    db.execute('INSERT INTO categories(name, icon, color, is_income) VALUES (?, ?, ?, ?)', [
      name,
      icon,
      color,
      income ? 1 : 0,
    ]);
    return db.lastInsertRowId;
  }

  void deleteCategory(int id) => db.execute('DELETE FROM categories WHERE id = ?', [id]);

  List<Rule> rules() => db
      .select('SELECT * FROM rules ORDER BY priority DESC, id')
      .map(
        (r) => Rule(
          id: r['id'] as int,
          pattern: r['pattern'] as String,
          categoryId: r['category_id'] as int,
          priority: r['priority'] as int,
        ),
      )
      .toList();

  void addRule(String pattern, int categoryId) {
    final p = pattern.trim();
    if (p.isEmpty) return;
    db.execute('DELETE FROM rules WHERE lower(pattern) = lower(?)', [p]);
    db.execute('INSERT INTO rules(pattern, category_id, priority) VALUES (?, ?, 10)', [p, categoryId]);
  }

  void deleteRule(int id) => db.execute('DELETE FROM rules WHERE id = ?', [id]);

  Categorizer categorizer() => Categorizer(rules: rules(), categories: categories(), learned: _learnedCategories(), chosen: chosenCategories());

  /// The category each counterparty was filed under most often.
  Map<String, int> _learnedCategories() {
    final out = <String, int>{};
    for (final r in db.select(
      'SELECT lower(trim(counterparty)) AS cp, category_id, count(*) AS n FROM transactions '
      'WHERE counterparty IS NOT NULL AND category_id IS NOT NULL AND deleted_at IS NULL '
      'GROUP BY cp, category_id ORDER BY n DESC',
    )) {
      out.putIfAbsent(r['cp'] as String, () => r['category_id'] as int);
    }
    return out;
  }

  // ---------------------------------------------------------------- budgets & goals
  List<Budget> budgets() => db
      .select('SELECT * FROM budgets ORDER BY id')
      .map(
        (r) => Budget(
          id: r['id'] as int,
          categoryId: r['category_id'] as int,
          monthlyLimit: (r['monthly_limit'] as num).toDouble(),
          rollover: r['rollover'] == 1,
        ),
      )
      .toList();

  void setBudget(int categoryId, double limit, {bool rollover = false}) => db.execute(
    'INSERT INTO budgets(category_id, monthly_limit, rollover) VALUES (?, ?, ?) '
    'ON CONFLICT(category_id) DO UPDATE SET monthly_limit = excluded.monthly_limit, rollover = excluded.rollover',
    [categoryId, limit, rollover ? 1 : 0],
  );

  void deleteBudget(int id) => db.execute('DELETE FROM budgets WHERE id = ?', [id]);

  List<Goal> goals() => db
      .select('SELECT * FROM goals ORDER BY id')
      .map(
        (r) => Goal(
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
        ),
      )
      .toList();

  void saveGoal({
    int? id,
    required String name,
    required double target,
    double saved = 0,
    DateTime? deadline,
    GoalKind kind = GoalKind.manual,
    List<int> accountIds = const [],
  }) {
    final args = [name, target, saved, deadline?.millisecondsSinceEpoch, kind.name, accountIds.join(',')];
    if (id == null) {
      db.execute('INSERT INTO goals(name, target, saved, deadline, kind, account_ids) VALUES (?, ?, ?, ?, ?, ?)', args);
    } else {
      db.execute(
        'UPDATE goals SET name = ?, target = ?, saved = ?, deadline = ?, kind = ?, account_ids = ? WHERE id = ?',
        [...args, id],
      );
    }
  }

  void deleteGoal(int id) => db.execute('DELETE FROM goals WHERE id = ?', [id]);

  // ---------------------------------------------------------------- loans & groups
  List<Loan> loans() => db
      .select('SELECT * FROM loans ORDER BY (amount - repaid <= 0.005), coalesce(due, started)')
      .map(
        (r) => Loan(
          id: r['id'] as int,
          person: r['person'] as String,
          side: r['side'] == 'borrowed' ? LoanSide.borrowed : LoanSide.lent,
          amount: (r['amount'] as num).toDouble(),
          repaid: (r['repaid'] as num).toDouble(),
          started: _date(r['started'])!,
          due: _date(r['due']),
          note: r['note'] as String?,
        ),
      )
      .toList();

  void saveLoan({
    int? id,
    required String person,
    required LoanSide side,
    required double amount,
    double repaid = 0,
    required DateTime started,
    DateTime? due,
    String? note,
  }) {
    final args = [
      person.trim(),
      side.name,
      amount,
      repaid,
      started.millisecondsSinceEpoch,
      due?.millisecondsSinceEpoch,
      (note ?? '').trim().isEmpty ? null : note!.trim(),
    ];
    if (id == null) {
      db.execute('INSERT INTO loans(person, side, amount, repaid, started, due, note) VALUES (?,?,?,?,?,?,?)', args);
    } else {
      db.execute(
        'UPDATE loans SET person = ?, side = ?, amount = ?, repaid = ?, started = ?, due = ?, note = ? '
        'WHERE id = ?',
        [...args, id],
      );
    }
  }

  void deleteLoan(int id) => db.execute('DELETE FROM loans WHERE id = ?', [id]);

  List<Circle> circles() => db
      .select('SELECT * FROM circles ORDER BY kind, id')
      .map(
        (r) => Circle(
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
        ),
      )
      .toList();

  void saveCircle({
    int? id,
    required String name,
    required CircleKind kind,
    required double amount,
    required int intervalDays,
    required DateTime anchor,
    int members = 1,
    DateTime? myTurn,
    int paid = 0,
    bool received = false,
  }) {
    final args = [
      name.trim(),
      kind.name,
      amount,
      intervalDays,
      anchor.millisecondsSinceEpoch,
      members,
      myTurn?.millisecondsSinceEpoch,
      paid,
      received ? 1 : 0,
    ];
    if (id == null) {
      db.execute(
        'INSERT INTO circles(name, kind, amount, interval_days, anchor, members, my_turn, paid, received) '
        'VALUES (?,?,?,?,?,?,?,?,?)',
        args,
      );
    } else {
      db.execute(
        'UPDATE circles SET name = ?, kind = ?, amount = ?, interval_days = ?, anchor = ?, members = ?, '
        'my_turn = ?, paid = ?, received = ? WHERE id = ?',
        [...args, id],
      );
    }
  }

  void deleteCircle(int id) => db.execute('DELETE FROM circles WHERE id = ?', [id]);

  // ---------------------------------------------------------------- recurring
  List<RecurringItem> recurring() => db
      .select('SELECT * FROM recurring ORDER BY id')
      .map(
        (r) => RecurringItem(
          id: r['id'] as int,
          name: r['name'] as String,
          amount: (r['amount'] as num).toDouble(),
          intervalDays: r['interval_days'] as int,
          anchor: _date(r['anchor'])!,
          status: r['status'] == 'dismissed' ? RecurringStatus.dismissed : RecurringStatus.active,
          manual: r['is_manual'] == 1,
        ),
      )
      .toList();

  /// Adds or updates (matched by [id], else by name for detected items) a recurring payment.
  void saveRecurring({
    int? id,
    required String name,
    required double amount,
    required int intervalDays,
    required DateTime anchor,
    RecurringStatus status = RecurringStatus.active,
    bool manual = false,
  }) {
    final args = [name.trim(), amount, intervalDays, anchor.millisecondsSinceEpoch, status.name, manual ? 1 : 0];
    if (id == null && !manual) {
      db.execute('DELETE FROM recurring WHERE lower(name) = lower(?) AND is_manual = 0', [name.trim()]);
    }
    if (id == null) {
      db.execute(
        'INSERT INTO recurring(name, amount, interval_days, anchor, status, is_manual) VALUES (?,?,?,?,?,?)',
        args,
      );
    } else {
      db.execute(
        'UPDATE recurring SET name = ?, amount = ?, interval_days = ?, anchor = ?, status = ?, is_manual = ? '
        'WHERE id = ?',
        [...args, id],
      );
    }
  }

  void deleteRecurring(int id) => db.execute('DELETE FROM recurring WHERE id = ?', [id]);

  // ---------------------------------------------------------------- snapshot (backup)
  /// Settings that must never travel in a backup (security material).
  static const _localOnlySettings = {
    'last_sms_id',
    'auto_backup_uri',
    'last_auto_backup',
    'auto_backup_key',
    'auto_backup_salt',
    'auto_backup_kdf',
    'backup_locks',
    'auto_backup_days',
    'cloud_backup',
    'last_cloud_backup',
    'alerts',
  };

  Map<String, dynamic> snapshot() {
    final tables = <String, dynamic>{};
    for (final e in tableColumns.entries) {
      var rows = db.select('SELECT ${e.value.join(', ')} FROM ${e.key}').map((r) => {for (final c in e.value) c: r[c]});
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
            db.execute(
              'DELETE FROM settings WHERE key NOT IN (${_localOnlySettings.map((_) => '?').join(',')})',
              _localOnlySettings.toList(),
            );
          } else {
            db.execute('DELETE FROM $name');
          }
        }
        // Insert parents before children.
        for (final name in [
          'categories',
          'accounts',
          'transactions',
          'rules',
          'budgets',
          'goals',
          'recurring',
          'unparsed',
          'loans',
          'circles',
          'settings',
        ]) {
          final rows = tables[name];
          if (rows == null) continue;
          if (rows is! List) throw const FormatException('Bad table');
          final cols = tableColumns[name]!;
          final st = db.prepare(
            'INSERT OR REPLACE INTO $name(${cols.join(', ')}) VALUES (${cols.map((_) => '?').join(', ')})',
          );
          try {
            for (final row in rows) {
              if (row is! Map) throw const FormatException('Bad row');
              if (name == 'settings' && _localOnlySettings.contains(row['key'])) continue;
              // Backups from an older schema lack newer columns: use their defaults.
              st.execute([for (final c in cols) row.containsKey(c) ? _sqlValue(row[c]) : columnDefaults[c]]);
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
      _settings = null; // The settings table was replaced.
    }
    reconcile();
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
