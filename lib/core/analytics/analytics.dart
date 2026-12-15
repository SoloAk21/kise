/// Pure calculations over transactions: monthly totals, category spend,
/// budget progress, fees and recurring payment detection.
library;

import '../model/models.dart';

DateTime monthStart(DateTime d) => DateTime(d.year, d.month);
DateTime nextMonth(DateTime d) => DateTime(d.year, d.month + 1);

bool _counts(Tx t) => !t.excluded;

class MonthSummary {
  const MonthSummary(this.month, this.income, this.expense, this.fees);
  final DateTime month;
  final double income;

  /// Money out, charges included.
  final double expense;

  /// Service charges, levies and VAT paid.
  final double fees;
  double get net => income - expense;
}

MonthSummary summarize(Iterable<Tx> txs, DateTime month) {
  final from = monthStart(month), to = nextMonth(month);
  var inc = 0.0, exp = 0.0, fees = 0.0;
  for (final t in txs) {
    if (!_counts(t) || t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    if (t.direction == Direction.credit) {
      inc += t.amount;
    } else {
      exp += t.amount + t.fee + t.vat;
    }
    fees += t.fee + t.vat;
  }
  return MonthSummary(from, inc, exp, fees);
}

/// Summaries for the [count] months ending with [last], oldest first.
List<MonthSummary> lastMonths(Iterable<Tx> txs, DateTime last, int count) => [
      for (var i = count - 1; i >= 0; i--) summarize(txs, DateTime(last.year, last.month - i)),
    ];

/// Spending per category id (null = uncategorised) in [month], largest first.
List<MapEntry<int?, double>> spendByCategory(Iterable<Tx> txs, DateTime month) {
  final from = monthStart(month), to = nextMonth(month);
  final map = <int?, double>{};
  for (final t in txs) {
    if (!_counts(t) || t.direction != Direction.debit) continue;
    if (t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount + t.fee + t.vat;
  }
  return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}

class BudgetStatus {
  const BudgetStatus(this.budget, this.spent);
  final Budget budget;
  final double spent;
  double get ratio => budget.monthlyLimit <= 0 ? 0 : spent / budget.monthlyLimit;
  double get left => budget.monthlyLimit - spent;
  bool get over => spent > budget.monthlyLimit;
}

List<BudgetStatus> budgetStatus(Iterable<Tx> txs, List<Budget> budgets, DateTime month) {
  final spend = {for (final e in spendByCategory(txs, month)) e.key: e.value};
  return [for (final b in budgets) BudgetStatus(b, spend[b.categoryId] ?? 0)];
}

/// Fees grouped by provider over all time and for [month].
Map<String, double> feesByProvider(Iterable<Tx> txs, {DateTime? month}) {
  final out = <String, double>{};
  for (final t in txs) {
    if (!_counts(t)) continue;
    if (month != null && monthStart(t.occurredAt) != monthStart(month)) continue;
    final f = t.fee + t.vat;
    if (f > 0) out[t.providerId] = (out[t.providerId] ?? 0) + f;
  }
  return out;
}

class Recurring {
  const Recurring(this.counterparty, this.amount, this.intervalDays, this.lastDate, this.count);
  final String counterparty;
  final double amount;
  final int intervalDays;
  final DateTime lastDate;
  final int count;
  DateTime get nextDue => lastDate.add(Duration(days: intervalDays));
}

/// Finds payments to the same counterparty with similar amounts (±10 %) at a
/// steady interval (weekly or monthly, ±4 days), seen at least 3 times.
List<Recurring> detectRecurring(Iterable<Tx> txs) {
  final groups = <String, List<Tx>>{};
  for (final t in txs) {
    if (!_counts(t) || t.direction != Direction.debit) continue;
    final cp = t.counterparty?.trim().toLowerCase();
    if (cp == null || cp.isEmpty) continue;
    groups.putIfAbsent(cp, () => []).add(t);
  }
  final out = <Recurring>[];
  for (final g in groups.values) {
    if (g.length < 3) continue;
    g.sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final recent = g.length > 6 ? g.sublist(g.length - 6) : g;
    final amounts = recent.map((t) => t.amount).toList();
    final avg = amounts.reduce((a, b) => a + b) / amounts.length;
    if (amounts.any((a) => (a - avg).abs() > avg * 0.10)) continue;
    final gaps = <int>[
      for (var i = 1; i < recent.length; i++) recent[i].occurredAt.difference(recent[i - 1].occurredAt).inDays,
    ];
    final avgGap = gaps.reduce((a, b) => a + b) / gaps.length;
    int? interval;
    if ((avgGap - 7).abs() <= 2 && gaps.every((x) => (x - 7).abs() <= 2)) interval = 7;
    if ((avgGap - 30).abs() <= 4 && gaps.every((x) => (x - 30).abs() <= 4)) interval = 30;
    if (interval == null) continue;
    out.add(Recurring(recent.last.counterparty!, avg, interval, recent.last.occurredAt, g.length));
  }
  out.sort((a, b) => a.nextDue.compareTo(b.nextDue));
  return out;
}
