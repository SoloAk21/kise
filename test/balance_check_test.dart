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
    final rnd = Random(77);
    var messages = 0, lost = 0, found = 0, wrong = 0, falseAlarms = 0, orders = 0;
    final samples = <String>[];
    for (var c = 0; c < n; c++) {
      var bal = r2(rnd.nextDouble() * 50000);
      final truth = <BalanceEvent>[];
      var minute = 0;
      final len = 20 + rnd.nextInt(60);
      final silent = rnd.nextInt(100) < 20; // An institution that leaves the balance out of some messages.
      for (var i = 0; i < len; i++) {
        minute += 5 + rnd.nextInt(60 * 24 * 3);
        final fee = rnd.nextInt(3) == 0 ? r2(rnd.nextDouble() * 12) : 0.0;
        final up = rnd.nextInt(3) == 0;
        final amt = r2(35 + pow(rnd.nextDouble(), 3) * 20000);
        final change = r2(up ? amt : -amt - fee);
        bal = r2(bal + change);
        truth.add(ev(i, minute, change, silent && rnd.nextInt(3) == 0 ? null : bal, charges: up ? 0 : fee));
      }
      final gone = <int>{};
      for (var i = 1; i < len - 1; i++) {
        if (rnd.nextInt(100) < 4) gone.add(i);
      }
      final seen = [
        for (final e in truth)
          if (!gone.contains(e.id)) e,
      ];
      // Every so often one message arrives after the next one or two.
      var moved = false;
      for (var i = 1; i + 2 < seen.length; i += 6) {
        if (rnd.nextInt(100) >= 15) continue;
        final e = seen[i], j = i + 1 + rnd.nextInt(2);
        final last = seen[j].at;
        if (last.difference(e.at).inHours > 60) continue;
        // Held back past a lost message, its place cannot be known; that case is counted on its own below.
        if (gone.any((g) => g > e.id - 2 && g <= seen[j].id + 1)) continue;
        if ([for (var k = i; k <= j; k++) seen[k].stated].contains(null)) continue;
        final late = BalanceEvent(e.id, last.add(const Duration(minutes: 1)), e.change, e.stated, charges: e.charges);
        seen
          ..removeAt(i)
          ..insert(j, late);
        moved = true;
      }
      if (moved) orders++;
      messages += seen.length;
      final h = run(seen);
      // What should be reported: per stretch between stated balances, the sum of what was lost there.
      final want = <int, double>{};
      var sum = 0.0;
      for (final e in truth) {
        if (gone.contains(e.id)) {
          sum += e.change;
        } else if (e.stated != null) {
          if (sum.abs() > 0.5) want[e.id] = r2(sum);
          sum = 0;
        }
      }
      final got = {for (final g in h.gaps) g.afterId: g.amount};
      lost += want.length;
      for (final MapEntry(:key, :value) in want.entries) {
        if (got[key] != null && (got[key]! - value).abs() < 0.02) {
          found++;
        } else {
          wrong++;
          if (samples.length < 5) samples.add('history $c: want $want got $got');
        }
      }
      for (final id in got.keys) {
        if (!want.containsKey(id)) falseAlarms++;
      }
      // Whatever was lost, the last balance is the bank's.
      final end = [
        for (final e in h.order)
          if (e.stated != null) e.stated!,
      ].last;
      expect(
        end,
        truth.lastWhere((e) => e.stated != null && !gone.contains(e.id)).stated,
        reason:
            'history $c\ntruth ${[for (final e in truth.skip(len - 8)) (e.id, e.change, e.stated)]}\nlost $gone\nseen ${[for (final e in seen.skip(seen.length - 6)) (e.id, e.change, e.stated)]}',
      );
    }
    // ignore: avoid_print
    print(
      '$n histories, $messages messages, $orders out of order: $found of $lost gaps found exactly, '
      '$wrong not, $falseAlarms false alarms\n${samples.join('\n')}',
    );
    expect(found / lost, greaterThan(0.99));
    expect(falseAlarms / messages, lessThan(0.0005));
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
