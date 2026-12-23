import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/receipt.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import '../core/sms/providers.dart';
import 'theme.dart';
import 'tx_screens.dart';

/// A receipt PDF shared or opened with Kise (downloaded from the bank's receipt link in the
/// person's browser). Its text is read on the phone; nothing is sent anywhere.
Future<void> openReceiptPdf(BuildContext context, List<int> bytes) async {
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);
  List<String> lines;
  try {
    lines = await Native.pdfText(Uint8List.fromList(bytes));
  } on PdfTextError catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(e.reason == 'unsupported' ? l.statementPdfUnsupported : l.receiptUnreadable)),
    );
    return;
  }
  if (!context.mounted) return;
  final r = readReceipt(lines);
  if (r == null) {
    messenger.showSnackBar(SnackBar(content: Text(l.receiptUnreadable)));
    return;
  }
  await openReceipt(context, r);
}

/// Shows what the receipt adds to its transaction and saves it on a tap. Returns false when no
/// transaction matches, so the caller can offer a new entry instead.
Future<bool> openReceipt(BuildContext context, Receipt r, {bool fallbackToNew = true}) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final t = s.repo.receiptMatch(r);
  if (t == null) {
    if (!fallbackToNew) return false;
    final note = [r.reason, r.payer, r.receiver, r.reference].whereType<String>().join(' · ');
    openAddTransaction(context, prefillNote: note.isEmpty ? null : note);
    messenger.showSnackBar(SnackBar(content: Text(l.receiptNoMatch)));
    return false;
  }
  final credit = t.direction == Direction.credit;
  final other = credit ? r.payer : r.receiver;
  final own = credit ? r.receiverAccount : r.payerAccount;
  final rows = <(String, String)>[
    if (other != null) (l.payee, other),
    if (r.reason != null) (l.note, r.reason!),
    if (r.reference != null) (l.reference, r.reference!),
    if (r.fee + r.vat > 0) (l.serviceCharge, money(r.fee + r.vat, lang)),
    if (own != null) (l.receiptYourAccount, own),
  ];
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.receiptTitle, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l.receiptBody, style: TextStyle(color: mutedOf(ctx))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  t.counterparty ?? providerName(t.providerId, lang),
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              Text(
                money(credit ? t.amount : -t.amount, lang, signed: true),
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(color: credit ? positiveOf(ctx) : negativeOf(ctx)),
              ),
            ],
          ),
          Text(longDate(t.occurredAt, lang), style: TextStyle(color: mutedOf(ctx))),
          const SizedBox(height: 12),
          for (final (k, v) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 130,
                    child: Text(k, style: TextStyle(color: mutedOf(ctx))),
                  ),
                  Expanded(child: Text(v)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
              const SizedBox(width: 8),
              FilledButton(onPressed: rows.isEmpty ? null : () => Navigator.pop(ctx, true), child: Text(l.receiptAdd)),
            ],
          ),
        ],
      ),
    ),
  );
  if (ok != true) return true;
  var changed = <String>[];
  s.mutate((repo) => changed = repo.applyReceipt(t, r));
  messenger.showSnackBar(SnackBar(content: Text(changed.isEmpty ? l.receiptNothingNew : l.receiptAdded)));
  return true;
}
