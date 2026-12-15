import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/analytics.dart';
import 'package:kise/core/csv/csv_export.dart';
import 'package:kise/core/model/models.dart';

Tx tx(int id, Direction d, double amount, DateTime at,
        {double fee = 0, double vat = 0, int? cat, String? cp, bool excluded = false, String provider = 'cbe'}) =>
    Tx(
      id: id,
      accountId: 1,
      providerId: provider,
      direction: d,
      kind: TxKind.transfer,
      amount: amount,
      fee: fee,
      vat: vat,
      occurredAt: at,
      categoryId: cat,
      counterparty: cp,
      excluded: excluded,
    );

void main() {
  final dec = DateTime(2026, 12, 10);
  final txs = [
    tx(1, Direction.credit, 10000, DateTime(2026, 12, 1)),
    tx(2, Direction.debit, 400, DateTime(2026, 12, 2), fee: 0.53, vat: 0.08, cat: 1),
    tx(3, Direction.debit, 600, DateTime(2026, 12, 3), cat: 1),
    tx(4, Direction.debit, 50, DateTime(2026, 12, 4), cat: 2, provider: 'telebirr', fee: 1, vat: 0.15),
    tx(5, Direction.debit, 9999, DateTime(2026, 12, 5), excluded: true),
    tx(6, Direction.debit, 300, DateTime(2026, 11, 20), cat: 1),
  ];

  test('month summary counts charges and ignores excluded', () {
    final m = summarize(txs, dec);
    expect(m.income, 10000);
    expect(m.expense, closeTo(400.61 + 600 + 51.15, 1e-9));
    expect(m.fees, closeTo(0.61 + 1.15, 1e-9));
    expect(m.net, closeTo(10000 - 1051.76, 1e-9));
  });

  test('last months are oldest first', () {
    final l = lastMonths(txs, dec, 3);
    expect(l.map((m) => m.month.month), [10, 11, 12]);
    expect(l[1].expense, 300);
  });

  test('spend by category, largest first', () {
    final s = spendByCategory(txs, dec);
    expect(s.first.key, 1);
    expect(s.first.value, closeTo(1000.61, 1e-9));
  });

  test('budget status', () {
    final st = budgetStatus(txs, const [Budget(id: 1, categoryId: 1, monthlyLimit: 800)], dec).single;
    expect(st.over, isTrue);
    expect(st.left, closeTo(-200.61, 1e-9));
  });

  test('fees by provider', () {
    final f = feesByProvider(txs, month: dec);
    expect(f['cbe'], closeTo(0.61, 1e-9));
    expect(f['telebirr'], closeTo(1.15, 1e-9));
  });

  test('monthly recurring payment is detected, irregular is not', () {
    final rent = [
      for (var i = 0; i < 4; i++) tx(100 + i, Direction.debit, 8000, DateTime(2026, 8 + i, 1), cp: 'Landlord'),
    ];
    final random = [
      tx(200, Direction.debit, 100, DateTime(2026, 9, 1), cp: 'Shop'),
      tx(201, Direction.debit, 900, DateTime(2026, 9, 3), cp: 'Shop'),
      tx(202, Direction.debit, 50, DateTime(2026, 10, 20), cp: 'Shop'),
    ];
    final r = detectRecurring([...rent, ...random]);
    expect(r.single.counterparty, 'Landlord');
    expect(r.single.intervalDays, 30);
  });

  test('CSV escapes quotes and neutralises formulas', () {
    final csv = transactionsToCsv(
      [tx(1, Direction.debit, 5, DateTime(2026, 12, 1), cp: '=HYPERLINK("x")')],
      categoryName: (_) => 'Food, "fresh"',
      providerName: (id) => id,
    );
    expect(csv, contains('"\'=HYPERLINK(""x"")"'));
    expect(csv, contains('"Food, ""fresh"""'));
    expect(csv.startsWith('﻿'), isTrue);
  });

  test('periods, burn rate and safe-to-spend', () {
    final now = DateTime(2026, 12, 15, 18);
    final list = [
      tx(10, Direction.credit, 5000, DateTime(2026, 12, 15, 9)),
      tx(11, Direction.debit, 300, DateTime(2026, 12, 15, 10)),
      tx(12, Direction.debit, 700, DateTime(2026, 12, 14, 10)),
      tx(13, Direction.debit, 1000, DateTime(2026, 12, 1, 10)),
      tx(14, Direction.debit, 900, DateTime(2026, 11, 20, 10)),
    ];
    final d = today(list, now);
    expect(d.income, 5000);
    expect(d.expense, 300);
    expect(d.count, 2);
    expect(thisWeek(list, now).expense, 1000); // Mon 14th and Tue 15th
    expect(thisMonth(list, now).expense, 2000);
    // Data starts Nov 20, inside the 30-day window: 2900 over the 26 days covered.
    expect(burnRate(list, now), closeTo(2900 / 26, 1e-9));
    expect(runwayDays(3000, 100), 30);
    expect(runwayDays(3000, 0), isNull);
    // Cap 10 000: 1700 spent before today, 17 days left (15..31), 300 spent today.
    expect(safeToSpendToday(list, 10000, now), closeTo((10000 - 1700) / 17 - 300, 1e-9));
  });

  test('spent without a budget and people', () {
    final list = [
      tx(20, Direction.debit, 100, DateTime(2026, 12, 2), cat: 1, cp: 'Abebe Kebede'),
      tx(21, Direction.debit, 50, DateTime(2026, 12, 3), cat: 2, cp: 'abebe kebede'),
      tx(22, Direction.credit, 400, DateTime(2026, 12, 4), cp: 'Sara'),
      tx(23, Direction.debit, 30, DateTime(2026, 12, 5)),
    ];
    expect(spentWithoutBudget(list, const [Budget(id: 1, categoryId: 1, monthlyLimit: 500)], dec), 80);
    final p = people(list);
    expect(p.length, 2);
    expect(p.first.name, 'Sara');
    expect(p.first.received, 400);
    expect(p[1].sent, 150);
    expect(p[1].count, 2);
  });

  test('recurring detection reports confidence', () {
    final list = [
      for (var i = 0; i < 5; i++) tx(30 + i, Direction.debit, 17000, DateTime(2026, 7 + i, 29), cp: 'Landlord'),
      for (var i = 0; i < 3; i++) tx(40 + i, Direction.debit, 150 + i * 5, DateTime(2026, 11, 5 + i * 7), cp: 'Gym'),
      tx(50, Direction.debit, 100, DateTime(2026, 11, 1), cp: 'Once'),
    ];
    final r = detectRecurring(list);
    expect(r.map((x) => x.key), containsAll(['landlord', 'gym']));
    final rent = r.firstWhere((x) => x.key == 'landlord');
    expect(rent.intervalDays, 30);
    expect(rent.confidence, greaterThan(0.8));
    expect(r.first.key, 'landlord');
  });

  test('recurring item next due keeps the day of month', () {
    final rent = RecurringItem(id: 1, name: 'Rent', amount: 1, intervalDays: 30, anchor: DateTime(2026, 1, 31));
    expect(rent.nextDueFrom(DateTime(2026, 2, 10)), DateTime(2026, 2, 28));
    expect(rent.nextDueFrom(DateTime(2026, 3, 1)), DateTime(2026, 3, 31));
    final weekly = RecurringItem(id: 2, name: 'x', amount: 1, intervalDays: 7, anchor: DateTime(2026, 12, 3));
    expect(weekly.nextDueFrom(DateTime(2026, 12, 15)), DateTime(2026, 12, 17));
  });

  test('balance goals follow account balances', () {
    const g = Goal(id: 1, name: 'EF', target: 1000, kind: GoalKind.balance, accountIds: [1, 2]);
    expect(g.current({1: 300, 2: 200, 3: 9999}), 500);
    expect(g.progressWith({1: 300, 2: 200}), 0.5);
  });

  test('rollover budget carries last month\'s unspent money', () {
    // Category 1: Nov spent 300 of 1000 -> 700 carried; Dec spent 400.61 + 600.
    final st = budgetStatus(txs, [const Budget(id: 1, categoryId: 1, monthlyLimit: 1000, rollover: true)], dec).first;
    expect(st.carried, 700);
    expect(st.limit, 1700);
    expect(st.left, closeTo(1700 - 1000.61, 1e-9));
    final plain = budgetStatus(txs, [const Budget(id: 1, categoryId: 1, monthlyLimit: 1000)], dec).first;
    expect(plain.carried, 0);
    expect(plain.over, isTrue);
  });

  test('fees between dates, savings rate and month-end forecast', () {
    final (sum, n) = feesBetween(txs, DateTime(2026), DateTime(2027));
    expect(sum, closeTo(0.61 + 1.15, 1e-9));
    expect(n, 2);
    expect(savingsRate(summarize(txs, dec)), closeTo((10000 - 1051.76) / 10000, 1e-9));
    expect(savingsRate(MonthSummary(DateTime(2026), 0, 10, 0)), isNull);
    // Forecast never exceeds today's balance plus usual income still to come.
    expect(monthEndForecast(txs, 5000, DateTime(2026, 11, 25)), isNull, reason: 'under two weeks of history');
    final f = monthEndForecast(txs, 5000, dec)!;
    expect(f, lessThanOrEqualTo(5000));
  });

  test('loans and Equb groups', () {
    final now = DateTime(2026, 12, 10);
    final loan = Loan(id: 1, person: 'Kebede', side: LoanSide.lent, amount: 1000, repaid: 400,
        started: DateTime(2026, 11, 1), due: DateTime(2026, 12, 1));
    expect(loan.left, 600);
    expect(loan.overdue(now), isTrue);
    expect(Loan(id: 2, person: 'A', side: LoanSide.borrowed, amount: 50, repaid: 50, started: now).settled, isTrue);
    final equb = Circle(id: 1, name: 'Office', kind: CircleKind.equb, amount: 500, intervalDays: 30,
        anchor: DateTime(2026, 10, 5), members: 12, paid: 2);
    expect(equb.pot, 6000);
    expect(equb.contributed, 1000);
    expect(equb.nextDue, DateTime(2026, 12, 5), reason: 'third round');
    expect(now.isAfter(equb.nextDue), isTrue);
  });
}
