/// Account histories in which messages were lost, came late, came twice or overtook each other, and
/// whether the balance check finds exactly what happened.
library;

import 'dart:math';

import 'package:kise/core/analytics/balance_check.dart';

double _r2(double v) => (v * 100).roundToDouble() / 100;

class ChainResult {
  int histories = 0, messages = 0, outOfOrder = 0;
  int lost = 0, found = 0, twice = 0, named = 0, falseAlarms = 0, wrongEnd = 0;
  final samples = <String>[];

  void add(ChainResult o) {
    histories += o.histories;
    messages += o.messages;
    outOfOrder += o.outOfOrder;
    lost += o.lost;
    found += o.found;
    twice += o.twice;
    named += o.named;
    falseAlarms += o.falseAlarms;
    wrongEnd += o.wrongEnd;
    samples.addAll(o.samples.take(5));
  }

  bool get good => wrongEnd == 0 && found >= lost * 0.99 && named >= twice * 0.99 && falseAlarms <= messages * 0.0005;

  @override
  String toString() =>
      '$histories histories, $messages messages, $outOfOrder out of order: $found of $lost gaps found exactly, '
      '$named of $twice doubled messages named, $falseAlarms false alarms, $wrongEnd wrong final balances'
      '${samples.isEmpty ? '' : '\n${samples.take(8).join('\n')}'}';
}

ChainResult runChains(int n, int seed) {
  final t0 = DateTime(2026, 3, 2, 9);
  BalanceEvent ev(int id, int minute, double change, double? stated, double charges) =>
      BalanceEvent(id, t0.add(Duration(minutes: minute)), change, stated, charges: charges);
  final rnd = Random(seed), res = ChainResult()..histories = n;
  for (var c = 0; c < n; c++) {
    var bal = _r2(rnd.nextDouble() * 50000);
    final truth = <BalanceEvent>[];
    var minute = 0;
    final len = 20 + rnd.nextInt(60);
    final silent = rnd.nextInt(100) < 20; // An institution that leaves the balance out of some messages.
    for (var i = 0; i < len; i++) {
      minute += 5 + rnd.nextInt(60 * 24 * 3);
      final fee = rnd.nextInt(3) == 0 ? _r2(rnd.nextDouble() * 12) : 0.0;
      final up = rnd.nextInt(3) == 0;
      final amt = _r2(35 + pow(rnd.nextDouble(), 3) * 20000);
      final change = _r2(up ? amt : -amt - fee);
      bal = _r2(bal + change);
      truth.add(ev(i, minute, change, silent && rnd.nextInt(3) == 0 ? null : bal, up ? 0 : fee));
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
    final late = <int>{};
    for (var i = 1; i + 2 < seen.length; i += 6) {
      if (rnd.nextInt(100) >= 15) continue;
      final e = seen[i], j = i + 1 + rnd.nextInt(2);
      final last = seen[j].at;
      if (last.difference(e.at).inHours > 60) continue;
      // Held back past a lost message, its place cannot be known.
      if (gone.any((g) => g > e.id - 2 && g <= seen[j].id + 1)) continue;
      if ([for (var k = i; k <= j; k++) seen[k].stated].contains(null)) continue;
      for (var k = i - 1; k <= j + 1 && k < seen.length; k++) {
        late.add(seen[k].id);
      }
      seen
        ..removeAt(i)
        ..insert(j, BalanceEvent(e.id, last.add(const Duration(minutes: 1)), e.change, e.stated, charges: e.charges));
      moved = true;
    }
    if (moved) res.outOfOrder++;
    // The bank sends the same message again an hour or more later (sooner, Kise drops it on arrival).
    final twice = <int, double>{};
    for (var i = 1; i + 1 < seen.length; i++) {
      final e = seen[i], next = seen[i + 1];
      if (rnd.nextInt(100) >= 2 || e.stated == null || next.at.difference(e.at).inMinutes < 90) continue;
      if ([e.id - 1, e.id, e.id + 1].any((k) => late.contains(k) || gone.contains(k))) continue;
      final id = 1000 + e.id;
      twice[id] = _r2(-e.change);
      seen.insert(
        i + 1,
        BalanceEvent(id, e.at.add(const Duration(minutes: 65)), e.change, e.stated, charges: e.charges),
      );
      i++;
    }
    res
      ..messages += seen.length
      ..twice += twice.length;
    final h = checkBalances(1, seen);
    // What should be reported: per stretch between stated balances, the sum of what was lost there.
    final want = <int, double>{};
    var sum = 0.0;
    for (final e in truth) {
      if (gone.contains(e.id)) {
        sum += e.change;
      } else if (e.stated != null) {
        if (sum.abs() > 0.5) want[e.id] = _r2(sum);
        sum = 0;
      }
    }
    final got = {for (final g in h.gaps) g.afterId: g};
    res.lost += want.length;
    for (final MapEntry(:key, :value) in want.entries) {
      if (got[key] != null && (got[key]!.amount - value).abs() < 0.02) {
        res.found++;
      } else if (res.samples.length < 5) {
        res.samples.add('history $c: want $want got ${[for (final g in h.gaps) (g.afterId, g.amount)]}');
      }
    }
    for (final MapEntry(:key, :value) in twice.entries) {
      // Either copy may be the one named: they are the same message.
      final g = got[key] ?? got[key - 1000];
      if (g != null && g.cause == GapCause.doubled && (g.amount - value).abs() < 0.02) {
        res.named++;
      } else if (res.samples.length < 5) {
        res.samples.add(
          'history $c: doubled $key $value got ${[for (final g in h.gaps) (g.afterId, g.amount, g.cause)]}',
        );
      }
    }
    for (final id in got.keys) {
      if (!want.containsKey(id) && !twice.containsKey(id) && !twice.containsKey(id + 1000)) res.falseAlarms++;
    }
    // Whatever was lost, the last balance is the bank's.
    final end = h.order.lastWhere((e) => e.stated != null).stated;
    if (end != truth.lastWhere((e) => e.stated != null && !gone.contains(e.id)).stated) res.wrongEnd++;
  }
  return res;
}
