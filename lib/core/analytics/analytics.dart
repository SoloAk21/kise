/// Pure calculations over transactions: monthly totals, category spend,
/// budget progress, fees and recurring payment detection.
library;

import '../calendar/calendar.dart';
import '../model/models.dart';

/// Month boundaries follow [activeCalendar] (Gregorian or Ethiopian).
DateTime monthStart(DateTime d) => monthStartIn(d);
DateTime nextMonth(DateTime d) => monthEndIn(d);

/// Counted in the person's own figures: not left out by hand, and not on a business account or
/// someone else's account.
bool _counts(Tx t) => !t.excluded && !t.apart;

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
  for (var i = count - 1; i >= 0; i--) summarize(txs, addMonths(last, -i)),
];

/// Spending per category id (null = uncategorised) in [month], largest first.
List<MapEntry<int?, double>> spendByCategory(Iterable<Tx> txs, DateTime month) {
  final from = monthStart(month), to = nextMonth(month);
  final map = <int?, double>{};
  for (final t in txs) {
    if (!_counts(t) || t.direction != Direction.debit) continue;
    if (t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    for (final (c, v) in t.categoryParts) {
      map[c] = (map[c] ?? 0) + v;
    }
  }
  return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}

class BudgetStatus {
  const BudgetStatus(this.budget, this.spent, {this.carried = 0});
  final Budget budget;
  final double spent;

  /// Unspent money brought from last month (rollover budgets only).
  final double carried;
  double get limit => budget.monthlyLimit + carried;
  double get ratio => limit <= 0 ? 0 : spent / limit;
  double get left => limit - spent;
  bool get over => spent > limit;
}

List<BudgetStatus> budgetStatus(Iterable<Tx> txs, List<Budget> budgets, DateTime month) {
  final spend = {for (final e in spendByCategory(txs, month)) e.key: e.value};
  final hasRollover = budgets.any((b) => b.rollover);
  final before = hasRollover ? {for (final e in spendByCategory(txs, addMonths(month, -1))) e.key: e.value} : const {};
  // Only carry over when there was activity last month, so a new install does not get a free month.
  final active = hasRollover && summarize(txs, addMonths(month, -1)).expense > 0;
  return [
    for (final b in budgets)
      BudgetStatus(
        b,
        spend[b.categoryId] ?? 0,
        carried: b.rollover && active
            ? (b.monthlyLimit - (before[b.categoryId] ?? 0)).clamp(0, b.monthlyLimit).toDouble()
            : 0,
      ),
  ];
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
  const Recurring(this.counterparty, this.amount, this.intervalDays, this.lastDate, this.count, {this.confidence = 1});
  final String counterparty;
  final double amount;
  final int intervalDays;
  final DateTime lastDate;
  final int count;

  /// 0–1: how steady the amounts and gaps are, and how often it was seen.
  final double confidence;
  DateTime get nextDue => lastDate.add(Duration(days: intervalDays));

  /// Lower-case counterparty, used to match confirmed or dismissed entries.
  String get key => counterparty.trim().toLowerCase();
}

/// Finds payments to the same counterparty with similar amounts (±15 %) at a
/// steady interval (weekly, ±2 days, or monthly, ±4 days), seen at least 3 times.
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
    if (avg <= 0) continue;
    final amountDev = amounts.map((a) => (a - avg).abs() / avg).reduce((a, b) => a > b ? a : b);
    if (amountDev > 0.15) continue;
    final gaps = <int>[
      for (var i = 1; i < recent.length; i++) recent[i].occurredAt.difference(recent[i - 1].occurredAt).inDays,
    ];
    int? interval;
    var gapDev = 0.0;
    for (final (target, tol) in [(7, 2), (30, 4)]) {
      final worst = gaps.map((x) => (x - target).abs()).reduce((a, b) => a > b ? a : b);
      if (worst <= tol) {
        interval = target;
        gapDev = worst / tol;
        break;
      }
    }
    if (interval == null) continue;
    final seen = ((recent.length - 2) / 4).clamp(0.0, 1.0);
    final conf = 0.55 + 0.2 * (1 - amountDev / 0.15) + 0.15 * (1 - gapDev) + 0.1 * seen;
    out.add(
      Recurring(
        recent.last.counterparty!,
        avg,
        interval,
        recent.last.occurredAt,
        g.length,
        confidence: conf.clamp(0.0, 1.0),
      ),
    );
  }
  out.sort((a, b) => b.confidence.compareTo(a.confidence));
  return out;
}

// ---------------------------------------------------------------- periods

class PeriodSummary {
  const PeriodSummary(this.from, this.to, this.income, this.expense, this.count);
  final DateTime from;

  /// Exclusive end.
  final DateTime to;
  final double income;
  final double expense;
  final int count;
  double get net => income - expense;
}

PeriodSummary summarizeRange(Iterable<Tx> txs, DateTime from, DateTime to) {
  var inc = 0.0, exp = 0.0, n = 0;
  for (final t in txs) {
    if (!_counts(t) || t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    n++;
    if (t.direction == Direction.credit) {
      inc += t.amount;
    } else {
      exp += t.amount + t.fee + t.vat;
    }
  }
  return PeriodSummary(from, to, inc, exp, n);
}

PeriodSummary today(Iterable<Tx> txs, DateTime now) {
  final d = dayStart(now);
  return summarizeRange(txs, d, d.add(const Duration(days: 1)));
}

PeriodSummary thisWeek(Iterable<Tx> txs, DateTime now) {
  final w = weekStart(now);
  return summarizeRange(txs, w, w.add(const Duration(days: 7)));
}

PeriodSummary thisMonth(Iterable<Tx> txs, DateTime now) => summarizeRange(txs, monthStart(now), nextMonth(now));

// ---------------------------------------------------------------- spending pace

/// Average money out per day over the last [days] days (charges included).
double burnRate(Iterable<Tx> txs, DateTime now, {int days = 30}) {
  final from = dayStart(now).subtract(Duration(days: days - 1));
  final s = summarizeRange(txs, from, dayStart(now).add(const Duration(days: 1)));
  // Use the span actually covered by data so a new install is not diluted by empty days.
  DateTime? first;
  for (final t in txs) {
    if (!_counts(t)) continue;
    if (first == null || t.occurredAt.isBefore(first)) first = t.occurredAt;
  }
  if (first == null) return 0;
  final covered = dayStart(now).difference(dayStart(first.isAfter(from) ? first : from)).inDays + 1;
  return s.expense / covered.clamp(1, days);
}

/// Days the [balance] lasts at [perDay]; null when nothing is being spent.
int? runwayDays(double balance, double perDay) {
  if (perDay <= 0 || balance <= 0) return balance <= 0 && perDay > 0 ? 0 : null;
  return (balance / perDay).floor();
}

/// Average money out per month over the last [months] full months; falls back to the
/// current month projected when there is no full month yet.
double averageMonthlySpend(Iterable<Tx> txs, DateTime now, {int months = 3}) {
  final cur = monthStart(now);
  var total = 0.0, n = 0;
  for (var i = 1; i <= months; i++) {
    final m = summarize(txs, addMonths(cur, -i));
    if (m.expense > 0 || m.income > 0) {
      total += m.expense;
      n++;
    }
  }
  if (n > 0) return total / n;
  final m = summarize(txs, now);
  final elapsed = dayStart(now).difference(cur).inDays + 1;
  final length = nextMonth(now).difference(cur).inDays;
  return elapsed <= 0 ? 0 : m.expense / elapsed * length;
}

/// What can still be spent today so the month ends within [cap]: the remaining cap
/// (before today) spread over the days left, minus what was already spent today.
double safeToSpendToday(Iterable<Tx> txs, double cap, DateTime now) {
  final start = monthStart(now);
  final todayStart = dayStart(now);
  final before = summarizeRange(txs, start, todayStart).expense;
  final spentToday = today(txs, now).expense;
  final daysLeft = daysLeftInMonth(now);
  if (daysLeft <= 0) return 0;
  return (cap - before) / daysLeft - spentToday;
}

/// Money out this month in categories that have no budget (uncategorised included).
double spentWithoutBudget(Iterable<Tx> txs, List<Budget> budgets, DateTime month) {
  final budgeted = {for (final b in budgets) b.categoryId};
  var sum = 0.0;
  for (final e in spendByCategory(txs, month)) {
    if (!budgeted.contains(e.key)) sum += e.value;
  }
  return sum;
}

/// Service charges, VAT and levies paid from [from] (inclusive) to [to] (exclusive), and how many
/// transactions carried one.
(double, int) feesBetween(Iterable<Tx> txs, DateTime from, DateTime to) {
  var sum = 0.0, n = 0;
  for (final t in txs) {
    if (!_counts(t) || t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    final f = t.fee + t.vat;
    if (f > 0) {
      sum += f;
      n++;
    }
  }
  return (sum, n);
}

/// Share of income kept in [m]: (in - out) / in, or null when nothing came in.
double? savingsRate(MonthSummary m) => m.income <= 0 ? null : m.net / m.income;

/// Expected total balance at the end of the current month: today's [balance], minus the usual daily
/// spending for the days left, plus income that normally arrives each month and has not come yet.
/// Null with less than two weeks of history, when the usual spending is not known yet.
double? monthEndForecast(Iterable<Tx> txs, double balance, DateTime now) {
  DateTime? first;
  for (final t in txs) {
    if (_counts(t) && (first == null || t.occurredAt.isBefore(first))) first = t.occurredAt;
  }
  if (first == null || daysBetween(first, now) < 14) return null;
  final daysLeft = daysLeftInMonth(now) - 1;
  final cur = monthStart(now);
  var income = 0.0, n = 0;
  for (var i = 1; i <= 3; i++) {
    final m = summarize(txs, addMonths(cur, -i));
    if (m.expense > 0 || m.income > 0) {
      income += m.income;
      n++;
    }
  }
  final usualIncome = n == 0 ? 0.0 : income / n;
  final incomeSoFar = summarize(txs, now).income;
  final stillToCome = (usualIncome - incomeSoFar).clamp(0, double.infinity);
  return balance - burnRate(txs, now) * (daysLeft < 0 ? 0 : daysLeft) + stillToCome;
}

// ---------------------------------------------------------------- people

class PersonSummary {
  const PersonSummary(this.name, this.sent, this.received, this.count, this.last);
  final String name;
  final double sent;
  final double received;
  final int count;
  final DateTime last;
  double get net => received - sent;
}

/// Totals per counterparty, most recent first. Names are grouped case-insensitively.
List<PersonSummary> people(Iterable<Tx> txs) {
  final map = <String, (String, double, double, int, DateTime)>{};
  for (final t in txs) {
    if (!_counts(t)) continue;
    final name = t.counterparty?.trim();
    if (name == null || name.isEmpty) continue;
    final k = name.toLowerCase();
    final cur = map[k] ?? (name, 0.0, 0.0, 0, t.occurredAt);
    final credit = t.direction == Direction.credit;
    map[k] = (
      cur.$1,
      cur.$2 + (credit ? 0 : t.amount),
      cur.$3 + (credit ? t.amount : 0),
      cur.$4 + 1,
      t.occurredAt.isAfter(cur.$5) ? t.occurredAt : cur.$5,
    );
  }
  final out = [for (final v in map.values) PersonSummary(v.$1, v.$2, v.$3, v.$4, v.$5)];
  out.sort((a, b) => b.last.compareTo(a.last));
  return out;
}

/// A year at a glance ("Kise Wrapped"): totals, where money went, and a few highlights.
class YearReview {
  YearReview(this.from, this.to);
  final DateTime from, to;
  double income = 0, expense = 0, fees = 0;
  int count = 0, days = 0;
  final byCategory = <int?, double>{};
  final byPerson = <String, double>{};
  final byMonth = <DateTime, double>{};
  Tx? biggest;
  double get net => income - expense;
  MapEntry<int?, double>? get topCategory => _top(byCategory);
  MapEntry<String, double>? get topPerson => _top(byPerson);
  MapEntry<DateTime, double>? get busiestMonth => _top(byMonth);
  static MapEntry<K, double>? _top<K>(Map<K, double> m) =>
      m.isEmpty ? null : m.entries.reduce((a, b) => b.value > a.value ? b : a);
}

YearReview yearInReview(Iterable<Tx> txs, DateTime from, DateTime to) {
  final r = YearReview(from, to);
  final active = <int>{};
  for (final t in txs) {
    if (!_counts(t) || t.occurredAt.isBefore(from) || !t.occurredAt.isBefore(to)) continue;
    r.count++;
    active.add(daysBetween(from, t.occurredAt));
    r.fees += t.fee + t.vat;
    if (t.direction == Direction.credit) {
      r.income += t.amount;
      continue;
    }
    final out = t.amount + t.fee + t.vat;
    r.expense += out;
    for (final (c, v) in t.categoryParts) {
      r.byCategory[c] = (r.byCategory[c] ?? 0) + v;
    }
    final who = t.counterparty?.trim();
    if (who != null && who.isNotEmpty) r.byPerson[who] = (r.byPerson[who] ?? 0) + out;
    final m = monthStartIn(t.occurredAt);
    r.byMonth[m] = (r.byMonth[m] ?? 0) + out;
    if (r.biggest == null || t.amount > r.biggest!.amount) r.biggest = t;
  }
  r.days = active.length;
  return r;
}
