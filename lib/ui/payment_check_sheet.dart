import 'package:material_ui/material_ui.dart';

import '../core/analytics/payment_check.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

/// "Is this payment real?" for money that came in. Kise says what the messages show and always
/// ends with the only real proof: the balance in the person's own bank or wallet app.
Future<void> showPaymentCheck(BuildContext context, Tx t) {
  final s = AppScope.read(context);
  final l = L.of(context);
  final result = checkPayment(t, s.txs, shared: s.repo.isShared(t.id));
  final (icon, title, body, color) = switch (result) {
    PaymentCheck.addsUp => (Icons.check_circle_outline, l.payOk, l.payOkBody, positiveOf(context)),
    PaymentCheck.doesNotAddUp => (Icons.error_outline, l.payOff, l.payOffBody, negativeOf(context)),
    PaymentCheck.wrongDay => (Icons.error_outline, l.payOff, l.payRefBody, negativeOf(context)),
    PaymentCheck.notFromSms => (Icons.error_outline, l.payShared, l.paySharedBody, negativeOf(context)),
    PaymentCheck.unknown => (Icons.help_outline, l.payUnknown, l.payUnknownBody, mutedOf(context)),
  };
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(l.payCheck, style: Theme.of(ctx).textTheme.titleLarge),
          ),
          StatusCard(icon: icon, title: title, body: body, color: color),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(l.payAdvice, style: Theme.of(ctx).textTheme.bodyLarge),
          ),
        ]),
      ),
    ),
  );
}
