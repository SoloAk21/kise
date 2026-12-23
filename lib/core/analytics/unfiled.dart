/// Payments Kise could not put under a real category, gathered by payee so that one answer files
/// them all.
library;

import '../categorize/categorizer.dart';
import '../model/models.dart';
import 'analytics.dart' show Recurring;

/// Categories that say how money left, not what it was for.
const _vague = {'Transfers out', 'Other spending'};

class Unfiled {
  const Unfiled(this.name, this.txs, this.monthly);

  /// The payee, or null for a single payment without a name.
  final String? name;

  /// Newest first; filing the first one files them all.
  final List<Tx> txs;

  /// The sum that goes to this payee every month, when there is one.
  final double? monthly;

  double get total => txs.fold(0, (t, x) => t + x.amount);
}

/// Payments of the last [days] days under no category, or one that only says "sent", the ones paid
/// every month first and then the largest. [answered]: payees ([payeeKey]) the person already filed, even
/// when the answer was to leave them as they are.
List<Unfiled> unfiled(
  Iterable<Tx> txs, {
  required List<Category> categories,
  required List<Recurring> recurring,
  required DateTime now,
  Set<String> answered = const {},
  int days = 60,
}) {
  final vague = {
    null,
    for (final c in categories)
      if (_vague.contains(c.name)) c.id,
  };
  final since = now.subtract(Duration(days: days));
  final monthly = {
    for (final r in recurring)
      if (r.intervalDays == 30) r.counterparty.trim().toLowerCase(): r.amount,
  };
  final groups = <String, List<Tx>>{};
  for (final t in txs) {
    if (t.direction != Direction.debit || t.excluded || t.apart || t.filedByPerson || t.splits.isNotEmpty) continue;
    if (t.kind == TxKind.loan || !vague.contains(t.categoryId) || t.occurredAt.isBefore(since)) continue;
    final name = t.counterparty?.trim() ?? '';
    final key = name.isEmpty ? '#${t.id}' : payeeKey(t.direction, t.kind, name);
    if (!answered.contains(key)) groups.putIfAbsent(key, () => []).add(t);
  }
  return [
    for (final g in groups.values)
      Unfiled(
        g.first.counterparty?.trim(),
        g..sort((a, b) => b.occurredAt.compareTo(a.occurredAt)),
        monthly[g.first.counterparty?.trim().toLowerCase()],
      ),
  ]..sort((a, b) {
    if ((a.monthly == null) != (b.monthly == null)) return a.monthly == null ? 1 : -1;
    return b.total.compareTo(a.total);
  });
}

/// Up to three likely categories for [u], best first.
List<Category> guessesFor(Unfiled u, {required List<Category> categories, required List<int> usual}) {
  final spending = [
    for (final c in categories)
      if (!c.isIncome && !_vague.contains(c.name)) c,
  ];
  Category? named(String n) => spending.where((c) => c.name == n).firstOrNull;
  final out = <Category>{};
  // The same sum to the same payee every month is rent more often than anything else.
  if (u.monthly != null) {
    for (final n in ['Rent & home', 'Family & gifts', 'Education']) {
      if (named(n) case final c?) out.add(c);
    }
  }
  for (final id in usual) {
    if (spending.where((c) => c.id == id).firstOrNull case final c?) out.add(c);
  }
  for (final n in ['Family & gifts', 'Food & groceries', 'Shopping']) {
    if (named(n) case final c?) out.add(c);
  }
  return out.take(3).toList();
}
