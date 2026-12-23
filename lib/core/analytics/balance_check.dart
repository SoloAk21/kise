/// "Why doesn't Kise's balance match my bank?": follows an account's messages one after the other
/// and finds where the balance a message states is not what the message before it, plus this one's
/// amount, gives. The difference is money that moved without a message Kise could read.
///
/// Everything here is worked out again from the transactions each time, never stored: when a late
/// message, a statement or a receipt fills the hole, the gap is simply gone.
///
/// Pure Dart: no I/O and no clock.
library;

import '../model/models.dart';

/// One movement on an account. [change] is signed; [stated] is the balance the message prints.
class BalanceEvent {
  const BalanceEvent(this.id, this.at, this.change, this.stated, {this.charges = 0});
  final int id;
  final DateTime at;
  final double change;
  final double? stated;

  /// The part of [change] that is fee and VAT.
  final double charges;

  static BalanceEvent of(Tx t) => BalanceEvent(t.id, t.occurredAt, t.signed, t.balanceAfter, charges: t.fee + t.vat);
}

/// What most likely explains a gap. A suggestion, never booked without the person's tap.
enum GapCause {
  /// A small bank charge, VAT or levy the messages do not name. Kept out of the alerts.
  charge,

  /// A round sum that left a bank account: cash from an ATM or a card payment.
  cash,

  /// A message in the same days that Kise could not read ([BalanceGap.related] is its SMS id).
  unread,

  /// The other side is on another of the person's accounts ([BalanceGap.related] is that transaction).
  ownTransfer,

  /// A transaction Kise counted that never moved the balance ([BalanceGap.related]).
  doubled,

  /// A transaction read the wrong way round ([BalanceGap.related]).
  wrongWay,

  /// Interest or profit, paid around the end of a month.
  interest,
  moneyIn,
  moneyOut,
}

class BalanceGap {
  const BalanceGap({
    required this.accountId,
    required this.amount,
    required this.from,
    required this.to,
    required this.afterId,
    required this.balance,
    this.cause = GapCause.moneyOut,
    this.related,
  });
  final int accountId;

  /// Signed: below zero, money left without a message; above zero, it came in without one.
  final double amount;

  /// It happened between these two messages.
  final DateTime from;
  final DateTime to;

  /// The transaction whose stated balance showed the gap.
  final int afterId;

  /// That stated balance.
  final double balance;
  final GapCause cause;
  final int? related;

  /// Too small or too ordinary to alert anyone about.
  bool get quiet => cause == GapCause.charge || cause == GapCause.interest;

  BalanceGap because(GapCause cause, [int? related]) => BalanceGap(
    accountId: accountId,
    amount: amount,
    from: from,
    to: to,
    afterId: afterId,
    balance: balance,
    cause: cause,
    related: related,
  );
}

class BalanceHealth {
  const BalanceHealth({
    this.gaps = const [],
    this.order = const [],
    this.proven = const {},
    this.matchedAt,
    this.statedAt,
    this.reliable = true,
    this.why = '',
  });

  /// Oldest first.
  final List<BalanceGap> gaps;

  /// The messages in the order the bank made them, which is not always the order they arrived in.
  final List<BalanceEvent> order;

  /// Transactions between two stated balances that agree: their amount and direction are certain.
  final Set<int> proven;

  /// The newest message whose balance is exactly what the ones before it give.
  final DateTime? matchedAt;

  /// The newest message that states a balance; null when this institution never does.
  final DateTime? statedAt;

  /// False when most balances do not follow each other (two accounts behind one name, a bank that
  /// prints another figure): then no single gap means anything and none is reported.
  final bool reliable;

  /// The counts behind [reliable], for the check of a real backup.
  final String why;
}

/// Below this a difference is rounding.
const _same = 0.05;
const _rounding = 0.5;
const _lateBy = Duration(days: 3);

bool _eq(double a, double b) => (a - b).abs() <= _same;
double _r(double v) => (v * 100).roundToDouble() / 100;

/// Follows [events] (oldest first, one account) and reports what does not add up.
BalanceHealth checkBalances(int accountId, List<BalanceEvent> events) {
  final normal = _follow(accountId, events, before: false);
  if (normal.reliable) return normal;
  // Some systems print the balance as it was before the transaction.
  final early = _follow(accountId, events, before: true);
  if (early.reliable) return early;
  return BalanceHealth(order: normal.order, statedAt: normal.statedAt, reliable: false, why: normal.why);
}

BalanceHealth _follow(int accountId, List<BalanceEvent> events, {required bool before}) {
  final order = <BalanceEvent>[], gaps = <(BalanceGap, int)>[], proven = <int>{};
  DateTime? matchedAt, statedAt;
  double? base; // The last stated balance, and what moved since.
  BalanceEvent? baseEvent;
  var freeBase = true; // Nothing before the base vouches for it (it starts the chain or follows a gap).
  var moved = 0.0, steps = 0, good = 0, jumps = 0, breaks = 0;
  // What the balance is after [e], from the figure it prints.
  double after(BalanceEvent e) => before ? e.stated! + e.change : e.stated!;
  final often = <int, int>{};
  for (final e in events) {
    if (e.stated == null) continue;
    final cents = (after(e) * 100).round();
    often[cents] = (often[cents] ?? 0) + 1;
  }
  final heads = <double>[]; // Balances left behind at a gap.
  final between = <BalanceEvent>[];
  final rest = [...events];
  for (var i = 0; i < rest.length; i++) {
    final e = rest[i];
    if (e.stated == null) {
      order.add(e);
      moved += e.change;
      between.add(e);
      continue;
    }
    statedAt = statedAt == null || e.at.isAfter(statedAt) ? e.at : statedAt;
    if (base == null) {
      base = after(e);
      baseEvent = e;
      moved = 0;
      between.clear();
      order.add(e);
      continue;
    }
    steps++;
    final gap = _r(after(e) - (base + moved + e.change));
    if (gap.abs() <= _rounding) {
      good++;
      proven.addAll([for (final x in between) x.id, e.id]);
      // The newest by time, not by the bank's order: a late message put back in its place still counts.
      matchedAt = matchedAt == null || e.at.isAfter(matchedAt) ? e.at : matchedAt;
      freeBase = false;
    } else {
      // Did messages overtake each other? Take the next few and look for an order that adds up.
      final sorted = _reorder(base + moved, rest, i, after);
      if (sorted != null) {
        for (var k = 0; k < sorted.length; k++) {
          rest[i + k] = sorted[k];
        }
        steps--;
        i--; // Read again, now in the bank's order.
        continue;
      }
      if (freeBase && between.isEmpty && _eq(after(e) + baseEvent!.change, base)) {
        // The very first message overtook this one.
        order.insert(order.length - 1, e);
        good++;
        proven.addAll([baseEvent.id, e.id]);
        matchedAt = matchedAt == null || baseEvent.at.isAfter(matchedAt) ? baseEvent.at : matchedAt;
        freeBase = false;
        continue; // The base, being later, stays the base.
      }
      if (e.at.isAfter(baseEvent!.at)) {
        gaps.add((
          _explain(
            BalanceGap(
              accountId: accountId,
              amount: gap,
              from: baseEvent.at,
              to: e.at,
              afterId: e.id,
              balance: after(e),
              cause: gap > 0 ? GapCause.moneyIn : GapCause.moneyOut,
            ),
            [...between, e],
          ),
          steps,
        ));
      }
      breaks++;
      // Carrying on from a balance left behind earlier: a second account behind the same name.
      // Not a balance met again and again (a wallet emptied to nothing), which proves nothing.
      if (heads.any((h) => _eq(h + e.change, after(e)) && (often[(h * 100).round()] ?? 0) <= 2)) jumps++;
      heads.add(base);
      if (heads.length > 30) heads.removeAt(0);
      freeBase = true;
    }
    base = after(e);
    baseEvent = e;
    moved = 0;
    between.clear();
    order.add(e);
  }

  // A gap that the next few messages undo (a payment taken and given back, a balance printed too
  // early) left nothing unexplained.
  for (var i = 0; i + 1 < gaps.length;) {
    final (a, at) = gaps[i];
    final (b, next) = gaps[i + 1];
    if (_eq(a.amount, -b.amount) && next - at <= 5 && b.to.difference(a.to) <= _lateBy) {
      gaps.removeRange(i, i + 2);
      if (i > 0) i--;
    } else {
      i++;
    }
  }
  return BalanceHealth(
    gaps: [for (final (g, _) in gaps) g],
    order: order,
    proven: proven,
    matchedAt: matchedAt,
    statedAt: statedAt,
    // Over years a wallet meets the same small balance again by chance; a second account behind the
    // name shows in most of the breaks.
    reliable: (jumps < 3 || jumps < breaks * 0.4) && (steps < 6 || good >= steps * 0.6),
    why: '$steps steps, $good good, $breaks breaks, $jumps jumps',
  );
}

/// An order of the next two to seven messages of [list] from [start] in which every stated balance
/// follows from the one before; null when there is none.
List<BalanceEvent>? _reorder(double base, List<BalanceEvent> list, int start, double Function(BalanceEvent) after) {
  final first = list[start].at;
  for (var n = 2; n <= 7 && start + n <= list.length; n++) {
    final last = list[start + n - 1];
    if (last.at.difference(first) > _lateBy) return null;
    if (last.stated == null) continue; // Nothing would confirm where it belongs.
    final left = list.sublist(start, start + n), out = <BalanceEvent>[];
    bool place(double bal) {
      if (left.isEmpty) return true;
      for (var k = 0; k < left.length; k++) {
        final e = left[k], next = bal + e.change;
        if (e.stated != null ? !_eq(after(e), next) : left.length == 1) continue;
        left.removeAt(k);
        out.add(e);
        if (place(e.stated == null ? next : after(e))) return true;
        out.removeLast();
        left.insert(k, e);
      }
      return false;
    }

    if (place(base)) return out;
  }
  return null;
}

/// Causes that show in the account's own messages.
BalanceGap _explain(BalanceGap g, List<BalanceEvent> window) {
  for (final e in window) {
    if (e.change.abs() <= _rounding) continue;
    if (_eq(g.amount, -e.change)) return g.because(GapCause.doubled, e.id);
    // Turned round, the charges would no longer be on top (or would start to be).
    if ((g.amount + 2 * e.change).abs() <= _same + 2 * e.charges) return g.because(GapCause.wrongWay, e.id);
  }
  final size = g.amount.abs();
  // The charges a message names are sometimes already inside its amount, sometimes not taken yet.
  if (window.any((e) => e.charges > 0 && _eq(size, e.charges))) return g.because(GapCause.charge);
  if (g.amount < 0) {
    final biggest = window.fold(0.0, (m, e) => e.change < 0 && -e.change > m ? -e.change : m);
    if (size <= 30 || (size <= 500 && size <= biggest * 0.012)) return g.because(GapCause.charge);
  } else {
    final monthEnd = g.from.year != g.to.year || g.from.month != g.to.month;
    if (size <= _rounding * 2 || (monthEnd && size <= g.balance * 0.01)) return g.because(GapCause.interest);
  }
  return g;
}

final _figure = RegExp(r'\d[\d,]*(?:\.\d+)?');

/// Looks for the cause of [g] outside the account: a message Kise could not read ([unread]: SMS id,
/// provider, text, time) or the other side on another of the person's accounts in [all].
BalanceGap explainGap(
  BalanceGap g, {
  required String providerId,
  required bool wallet,
  Iterable<(int, String, String, DateTime)> unread = const [],
  Iterable<Tx> all = const [],
}) {
  if (g.quiet || g.cause == GapCause.doubled || g.cause == GapCause.wrongWay) return g;
  final from = g.from.subtract(const Duration(minutes: 30)), to = g.to.add(const Duration(minutes: 30));
  bool inside(DateTime t) => !t.isBefore(from) && !t.isAfter(to);
  final size = g.amount.abs();
  int? some;
  for (final (id, provider, body, at) in unread) {
    if (provider != providerId || !inside(at)) continue;
    if (_figure.allMatches(body).any((m) => _eq(double.tryParse(m[0]!.replaceAll(',', '')) ?? 0, size))) {
      return g.because(GapCause.unread, id);
    }
    some ??= id;
  }
  for (final t in all) {
    if (t.accountId == null || t.accountId == g.accountId || t.apart || !inside(t.occurredAt)) continue;
    final here = g.amount < 0 ? Direction.credit : Direction.debit;
    if (t.direction != here) continue;
    // What left here may carry a charge the other side never sees.
    final extra = size - t.amount;
    if (_eq(extra, 0) || (g.amount < 0 && extra > 0 && extra <= 30)) return g.because(GapCause.ownTransfer, t.id);
  }
  if (some != null) return g.because(GapCause.unread, some);
  if (g.amount < 0 && !wallet && size >= 50 && size <= 30000 && size % 100 <= 15) return g.because(GapCause.cash);
  return g;
}
