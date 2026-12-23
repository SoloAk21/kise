/// "Is this payment real?": what the messages on this phone can and cannot tell about it.
///
/// Kise is offline, so it never says a payment is genuine. It can notice when a bank message's
/// balance does not follow from the message before it, which is what a made-up message looks like
/// (and also what a missing message looks like, so it is a reason to check, not a verdict).
library;

import '../model/models.dart';
import '../sms/parser.dart' show textDate;
import '../sms/reference.dart';

enum PaymentCheck {
  /// Not from the bank's SMS: added from text another app shared into Kise.
  notFromSms,

  /// Its transaction number was made on another day than the message.
  wrongDay,

  /// No balance in this message or no earlier one to compare with.
  unknown,

  /// Earlier balance and this amount give the balance printed here.
  addsUp,

  /// They do not.
  doesNotAddUp,
}

/// Checks [t] against the messages of the same account in [all] (any order). [shared]: it was added
/// from text shared into Kise. (A missing SMS id does not say that: restoring a backup clears it.)
PaymentCheck checkPayment(Tx t, Iterable<Tx> all, {bool shared = false}) {
  if (shared || t.raw == null) return PaymentCheck.notFromSms;
  final result = _byBalance(t, all);
  // The balance is the stronger sign; without one, the day inside the transaction number still tells.
  return result == PaymentCheck.unknown &&
          referenceFits(t.providerId, t.reference, t.occurredAt, body: t.raw!, written: textDate(t.raw!)) == false
      ? PaymentCheck.wrongDay
      : result;
}

PaymentCheck _byBalance(Tx t, Iterable<Tx> all) {
  final stated = t.balanceAfter;
  if (stated == null || t.accountId == null) return PaymentCheck.unknown;
  final before = [
    for (final o in all)
      if (o.accountId == t.accountId && o.id != t.id && o.raw != null && !o.occurredAt.isAfter(t.occurredAt)) o,
  ]..sort((a, b) {
      final c = b.occurredAt.compareTo(a.occurredAt);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
  // Messages of the same moment have no sure order; comparing them would guess.
  if (before.isNotEmpty && before.first.occurredAt == t.occurredAt) return PaymentCheck.unknown;
  var change = _change(t);
  for (final o in before.take(10)) {
    final b = o.balanceAfter;
    // Half a birr of slack: some banks round or leave a small levy out of the message.
    if (b != null) return (b + change - stated).abs() <= 0.5 ? PaymentCheck.addsUp : PaymentCheck.doesNotAddUp;
    change += _change(o);
  }
  return PaymentCheck.unknown;
}

double _change(Tx t) => t.direction == Direction.credit ? t.amount : -t.amount - t.fee - t.vat;
