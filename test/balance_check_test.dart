// Histories of thousands of accounts with messages lost, late, doubled and out of order, checked
// against what really happened. KISE_CHAINS=20000 flutter test test/balance_check_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/balance_check.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/balance_repair.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

import 'support/chains.dart';

final t0 = DateTime(2026, 3, 2, 9);
BalanceEvent ev(int id, int minute, double change, double? stated, {double charges = 0}) =>
    BalanceEvent(id, t0.add(Duration(minutes: minute)), change, stated, charges: charges);

BalanceHealth run(List<BalanceEvent> e) => checkBalances(1, e);

double r2(double v) => (v * 100).roundToDouble() / 100;

void main() {
  test('balances that follow have no gap and prove what lies between them', () {
    final h = run([ev(1, 0, 100, 1000), ev(2, 10, -200, null), ev(3, 20, -50, 750), ev(4, 30, 250, 1000)]);
    expect(h.gaps, isEmpty);
    expect(h.proven, {2, 3, 4});
    expect(h.matchedAt, t0.add(const Duration(minutes: 30)));
  });

  test('a missing message is found with its amount and the time it falls in', () {
    final g = run([ev(1, 0, 100, 1000), ev(2, 600, -200, 370)]).gaps.single;
    expect((g.amount, g.from, g.to, g.afterId, g.quiet), (-430.0, t0, t0.add(const Duration(minutes: 600)), 2, false));
  });

  test('messages that overtook each other are put back in order', () {
    // Really: 1000, -200 = 800, +50 = 850, -100 = 750.
    final h = run([ev(1, 0, 0, 1000), ev(3, 5, 50, 850), ev(4, 6, -100, 750), ev(2, 7, -200, 800), ev(5, 60, 10, 760)]);
    expect(h.gaps, isEmpty);
    expect([for (final e in h.order) e.id], [1, 2, 3, 4, 5]);
    // A message that arrives last but belongs before the newest one: the account still matches.
    final late = run([ev(1, 0, 0, 7000), ev(2, 1, -300, 6700), ev(3, 2, -150, 5550), ev(4, 4, -1000, 5700)]);
    expect(late.gaps, isEmpty);
    expect(late.matchedAt, late.statedAt);
    // At the very start, and at the very end.
    expect(run([ev(2, 5, -200, 800), ev(1, 6, 300, 1000)]).gaps, isEmpty);
    expect(
      [
        for (final e in run([ev(0, 0, 0, 700), ev(2, 5, -200, 800), ev(1, 6, 300, 1000)]).order) e.id,
      ],
      [0, 1, 2],
    );
  });

  test('causes', () {
    GapCause cause(List<BalanceEvent> e) => run(e).gaps.single.cause;
    expect(cause([ev(1, 0, 0, 1000), ev(2, 5, -200, 794.25)]), GapCause.charge);
    expect(cause([ev(1, 0, 0, 1000), ev(2, 5, -200, 800), ev(3, 90, -200, 800)]), GapCause.doubled);
    expect(cause([ev(1, 0, 0, 1000), ev(2, 5, 200, 800)]), GapCause.wrongWay);
    expect(cause([ev(1, 0, 0, 1000), ev(2, 60 * 24 * 31, -200, 804.1)]), GapCause.interest);
    expect(cause([ev(1, 0, 0, 1000), ev(2, 5, -200, 5800)]), GapCause.moneyIn);
    // The charge is already inside the amount.
    expect(cause([ev(1, 0, 0, 10000), ev(2, 5, -5057.5, 5000, charges: 57.5)]), GapCause.charge);
  });

  test('causes outside the account', () {
    BalanceGap gap(double amount) => BalanceGap(
      accountId: 1,
      amount: amount,
      from: t0,
      to: t0.add(const Duration(days: 1)),
      afterId: 9,
      balance: 500,
    );
    BalanceGap explain(
      BalanceGap g, {
      bool wallet = false,
      List<(int, String, String, DateTime)> unread = const [],
      List<Tx> all = const [],
    }) => explainGap(g, providerId: 'cbe', wallet: wallet, unread: unread, all: all);
    expect(explain(gap(-2000)).cause, GapCause.cash);
    expect(explain(gap(-2000), wallet: true).cause, GapCause.moneyOut);
    expect(explain(gap(-1234.56)).cause, GapCause.moneyOut);
    final at = t0.add(const Duration(hours: 3));
    final g = explain(
      gap(-1234.56),
      unread: [(7, 'cbe', 'Something new 1.00', at), (8, 'cbe', 'New wording 1,234.56 ETB', at)],
    );
    expect((g.cause, g.related), (GapCause.unread, 8));
    expect(explain(gap(-1234.56), unread: [(8, 'boa', 'New wording 1,234.56 ETB', at)]).cause, GapCause.moneyOut);
    final other = Tx(
      id: 5,
      accountId: 2,
      providerId: 'telebirr',
      direction: Direction.credit,
      kind: TxKind.transfer,
      amount: 1230,
      occurredAt: at,
    );
    final own = explain(gap(-1234.56), all: [other]);
    expect((own.cause, own.related), (GapCause.ownTransfer, 5));
  });

  test('two accounts mixed behind one name are not reported', () {
    final rnd = Random(3);
    var a = 5000.0, b = 90000.0;
    final list = <BalanceEvent>[];
    for (var i = 0; i < 60; i++) {
      final c = r2(-10 - rnd.nextDouble() * 50);
      list.add(rnd.nextBool() ? ev(i, i * 999, c, a = r2(a + c)) : ev(i, i * 999, c, b = r2(b + c)));
    }
    final h = run(list);
    expect((h.reliable, h.gaps.length), (false, 0));
  });

  test('a wallet emptied to nothing again and again is still one account', () {
    var bal = 0.0;
    final rnd = Random(9), list = <BalanceEvent>[];
    for (var i = 0; i < 600; i++) {
      // Fill with a round sum, spend it all: the same few balances return for years.
      final c = bal == 0 ? 100.0 * (1 + rnd.nextInt(5)) : -bal;
      bal = r2(bal + c);
      if (rnd.nextInt(100) < 8) continue; // No message came.
      list.add(ev(i, i * 5000, c, bal));
    }
    final h = run(list);
    expect(h.reliable, isTrue, reason: h.why);
    expect(h.gaps, isNotEmpty);
  });

  test('a bank that prints the balance before the transaction', () {
    var bal = 1000.0;
    final list = <BalanceEvent>[];
    for (var i = 0; i < 12; i++) {
      final c = i.isEven ? 100.0 + i : -50.0 - i;
      list.add(ev(i, i * 100, c, bal));
      bal += c;
    }
    final h = run(list);
    expect((h.reliable, h.gaps.length), (true, 0));
  });

  final n = int.tryParse(Platform.environment['KISE_CHAINS'] ?? '') ?? 400;
  test('$n account histories with lost, late, doubled and overtaking messages', () {
    final res = runChains(n, 77);
    // ignore: avoid_print
    print(res);
    expect(res.good, isTrue, reason: '$res');
  });

  group('on the database', () {
    late Repository r;
    setUp(() => r = Repository(openDatabase(':memory:', null))..seedIfEmpty());
    tearDown(() => r.close());
    RawSms cbe(int id, int minute, String verb, String amount, String balance) => RawSms(
      id: id,
      address: 'CBE',
      body:
          'Dear Customer your Account 1*****1234 has been $verb with ETB $amount. Your Current Balance is ETB $balance.',
      date: t0.add(Duration(minutes: minute)),
    );
    List<BalanceGap> gaps() {
      final a = r.accounts().single.id;
      return checkBalances(a, r.balanceEvents(a)).gaps;
    }

    test('filling a gap closes it; the late message takes the place of the filler', () {
      r.importSms([cbe(1, 0, 'Credited', '500.00', '1,000.00'), cbe(3, 900, 'Debited', '100.00', '400.00')]);
      final g = gaps().single;
      expect(g.amount, -500);
      final id = r.fillGap(g, kind: TxKind.withdrawal);
      expect(gaps(), isEmpty);
      expect(r.accounts().single.balance, 400);
      expect(r.isGapFill(id), isTrue);
      // The lost message comes after all: one transaction, not two.
      r.importSms([cbe(2, 400, 'Debited', '500.00', '500.00')]);
      expect([for (final t in r.transactions()) t.amount], [100, 500, 500]);
      expect(r.transactions().where((t) => t.manual), isEmpty);
      expect(gaps(), isEmpty);
    });

    test('a filler shrinks to what is still missing', () {
      r.importSms([cbe(1, 0, 'Credited', '500.00', '1,000.00'), cbe(4, 900, 'Debited', '100.00', '200.00')]);
      r.fillGap(gaps().single, kind: TxKind.payment); // 700 out, really 500 and 200.
      r.importSms([cbe(2, 400, 'Debited', '500.00', '500.00')]);
      final filler = r.transactions().singleWhere((t) => t.manual);
      expect(filler.amount, 200);
      expect(gaps(), isEmpty);
    });

    test('a gap left alone stays quiet until its amount changes', () {
      r.importSms([cbe(1, 0, 'Credited', '500.00', '1,000.00'), cbe(4, 900, 'Debited', '100.00', '200.00')]);
      r.leaveGap(gaps().single);
      expect(r.gapLeft(gaps().single), isTrue);
      r.importSms([cbe(2, 400, 'Debited', '500.00', '500.00')]);
      expect(r.gapLeft(gaps().single), isFalse);
    });

    test('messages that overtook each other leave the later balance', () {
      r.importSms([
        cbe(1, 0, 'Credited', '500.00', '1,000.00'),
        cbe(3, 10, 'Debited', '100.00', '700.00'),
        cbe(2, 11, 'Debited', '200.00', '800.00'),
      ]);
      expect(r.accounts().single.balance, 700);
      expect(gaps(), isEmpty);
    });
  });
}
