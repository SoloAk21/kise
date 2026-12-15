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
}
