/// Filing payments under a category: the person files one payment and the rest from the same payee
/// follow, before and after it, except the ones they filed by hand.
library;

import '../core/categorize/categorizer.dart';
import '../core/model/models.dart';
import 'database.dart';
import 'repository.dart';

/// Who chose a transaction's category (`transactions.filed`).
abstract final class Filed {
  static const byKise = 0;

  /// The person, for this payee: the newest one per payee decides for the others.
  static const forPayee = 1;

  /// The person, for this transaction only.
  static const once = 2;
}

/// What filing changed besides the transaction itself, to undo it.
typedef FiledOthers = List<({int id, int? before})>;

extension Filing on Repository {
  /// Files [t] under [categoryId] and, unless [once], everything else with the same payee that Kise
  /// filed itself. Returns those others.
  FiledOthers fileTx(Tx t, int? categoryId, {bool once = false}) {
    final others = <({int id, int? before})>[];
    final name = t.counterparty?.trim() ?? '';
    final all = !once && categoryId != null && name.isNotEmpty;
    inTransaction(db, () {
      if (all) {
        final key = payeeKey(t.direction, t.kind, name);
        for (final r in _samePayee(t, name)) {
          if (r['id'] == t.id || payeeKey(t.direction, kindFromName(r['kind'] as String), name) != key) continue;
          if (r['filed'] == Filed.forPayee) {
            // An earlier answer for this payee: that one stays as it is, but no longer speaks for the rest.
            db.execute('UPDATE transactions SET filed = ? WHERE id = ?', [Filed.once, r['id']]);
          } else if (r['filed'] == Filed.byKise && r['category_id'] != categoryId) {
            others.add((id: r['id'] as int, before: r['category_id'] as int?));
            db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [categoryId, r['id']]);
          }
        }
        // An older "always" for exactly this name would pull the other way.
        db.execute('DELETE FROM rules WHERE lower(pattern) = lower(?) AND category_id != ?', [name, categoryId]);
      }
      db.execute('UPDATE transactions SET category_id = ?, filed = ?, review = min(review, 0) WHERE id = ?', [
        categoryId,
        all ? Filed.forPayee : Filed.once,
        t.id,
      ]);
    });
    return others;
  }

  /// "Only this one": puts [others] back and keeps [id] where the person filed it.
  void onlyThisOne(int id, FiledOthers others) => inTransaction(db, () {
    for (final o in others) {
      db.execute('UPDATE transactions SET category_id = ? WHERE id = ? AND filed = 0', [o.before, o.id]);
    }
    db.execute('UPDATE transactions SET filed = ? WHERE id = ?', [Filed.once, id]);
  });

  /// The payees the person filed, with the transaction that decides for each, by name.
  List<({int id, String name, int categoryId})> filedPayees() => [
    for (final r in db.select(
      'SELECT id, counterparty, category_id FROM transactions WHERE filed = ${Filed.forPayee} '
      'AND category_id IS NOT NULL AND counterparty IS NOT NULL ORDER BY lower(counterparty)',
    ))
      (id: r['id'] as int, name: r['counterparty'] as String, categoryId: r['category_id'] as int),
  ];

  /// The category of each payee the person filed, by [payeeKey].
  Map<String, int> chosenCategories() => {
    for (final r in db.select(
      'SELECT direction, kind, counterparty, category_id FROM transactions '
      'WHERE filed = ${Filed.forPayee} AND category_id IS NOT NULL AND counterparty IS NOT NULL '
      'AND (deleted_at IS NULL OR deleted_at > 0) ORDER BY occurred_at, id',
    ))
      payeeKey(
        directionFromName(r['direction'] as String),
        kindFromName(r['kind'] as String),
        r['counterparty'] as String,
      ): r['category_id'] as int,
  };

  /// The categories the person files payments under most, best first.
  List<int> usualCategories() => [
    for (final r in db.select(
      "SELECT category_id FROM transactions WHERE filed != 0 AND category_id IS NOT NULL AND direction = 'debit' "
      'AND deleted_at IS NULL GROUP BY category_id ORDER BY count(*) DESC, max(occurred_at) DESC LIMIT 6',
    ))
      r['category_id'] as int,
  ];

  /// Chooses the category of [id] again after its name or reason became known, unless the person
  /// chose it. True when it changed.
  bool refile(int id, {String? reason}) {
    final r = db.select('SELECT * FROM transactions WHERE id = ? AND filed = 0', [id]).firstOrNull;
    if (r == null) return false;
    final kind = kindFromName(r['kind'] as String);
    final now = categorizer().categorize(
      counterparty: r['counterparty'] as String?,
      text: (r['raw'] as String?) ?? '',
      direction: directionFromName(r['direction'] as String),
      kind: kind,
      reason: reason,
    );
    if (now == null || now == r['category_id']) return false;
    db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [now, id]);
    return true;
  }

  Iterable<Map<String, dynamic>> _samePayee(Tx t, String name) {
    // SQLite's lower() only knows ASCII; Dart compares the rest.
    final want = name.toLowerCase();
    return db
        .select(
          'SELECT id, kind, counterparty, category_id, filed FROM transactions '
          'WHERE direction = ? AND counterparty IS NOT NULL AND (deleted_at IS NULL OR deleted_at > 0)',
          [t.direction.name],
        )
        .where((r) => (r['counterparty'] as String).trim().toLowerCase() == want);
  }
}
