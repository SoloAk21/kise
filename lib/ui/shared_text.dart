import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/parser.dart';
import '../core/sms/providers.dart';
import '../core/sms/receipt.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'receipt_flow.dart';
import 'widgets.dart';

/// Text shared into Kise from another app: a bank receipt, a forwarded alert, or the text the
/// phone extracted from a payment screenshot (Samsung "Extract text", Google Lens). Read with the
/// same parser as SMS, shown for a check, then saved; nothing is sent anywhere.
Future<void> openSharedText(BuildContext context, String text) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final messenger = ScaffoldMessenger.of(context);
  // A receipt page shared from the browser ("Payer  ...", "Reference No  ..."): fill in its
  // transaction when Kise already has it.
  final receipt = text.contains('\n') ? readReceipt(text.split('\n')) : null;
  if (receipt != null && receipt.useful && await openReceipt(context, receipt, fallbackToNew: false)) return;
  if (!context.mounted) return;
  final provider = detectProvider(text);
  final p = parseBody(provider, text);
  if (p == null) {
    // Not readable: start a manual entry with the text as the note, so nothing is lost.
    openAddTransaction(context, prefillNote: text.length > 200 ? text.substring(0, 200) : text);
    messenger.showSnackBar(SnackBar(content: Text(l.sharedNotRead)));
    return;
  }
  final now = DateTime.now();
  var at = textDate(text) ?? now;
  if (at.isAfter(now)) at = now;
  final credit = p.direction == Direction.credit;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.sharedTitle, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l.sharedBody, style: TextStyle(color: mutedOf(ctx))),
            const SizedBox(height: 16),
            Row(
              children: [
                ProviderBadge(provider, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.counterparty ?? providerName(provider, lang), style: Theme.of(ctx).textTheme.titleMedium),
                      Text(providerName(provider, lang), style: TextStyle(color: mutedOf(ctx))),
                    ],
                  ),
                ),
                Text(
                  money(credit ? p.amount : -p.amount, lang, signed: true),
                  style: Theme.of(
                    ctx,
                  ).textTheme.titleLarge?.copyWith(color: credit ? positiveOf(ctx) : negativeOf(ctx)),
                ),
              ],
            ),
            if (p.totalCharges > 0) ...[
              const SizedBox(height: 8),
              Text('${l.serviceCharge}: ${money(p.totalCharges, lang)}', style: TextStyle(color: negativeOf(ctx))),
            ],
            if (p.reference != null) ...[
              const SizedBox(height: 4),
              Text('${l.reference}: ${p.reference}', style: TextStyle(color: mutedOf(ctx))),
            ],
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(l.date),
              subtitle: Text(longDate(at, lang)),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final d = await showDatePicker(context: ctx, initialDate: at, firstDate: DateTime(2015), lastDate: now);
                if (d != null) set(() => at = DateTime(d.year, d.month, d.day, at.hour, at.minute));
              },
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                const SizedBox(width: 8),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.addIt)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (ok != true) return;
  var added = false;
  s.mutate((r) => added = r.importText(text, p, at));
  messenger.showSnackBar(SnackBar(content: Text(added ? l.sharedAdded : l.sharedDuplicate)));
}
