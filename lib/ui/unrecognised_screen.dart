import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/sms/providers.dart';
import '../core/sms/redact.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

class UnrecognisedScreen extends StatelessWidget {
  const UnrecognisedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    if (!s.isOpen) return const Scaffold();
    final items = s.repo.unparsed();
    final check = s.txs.where((t) => t.needsReview && !t.excluded).toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.toCheck)),
      body: items.isEmpty && check.isEmpty
          ? ListView(children: [EmptyState(title: l.unrecognisedEmpty, body: '', icon: Icons.check_circle_outline)])
          : ListView(padding: const EdgeInsets.only(bottom: 32), children: [
              if (check.isNotEmpty) ...[
                SectionTitle(l.checkThese),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  child: Text(l.checkTheseHelp, style: TextStyle(color: mutedOf(context))),
                ),
                Group(children: [
                  for (final t in check.take(100))
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      TxTile(
                        tx: t,
                        category: s.category(t.categoryId),
                        lang: lang,
                        showDate: true,
                        onTap: () => openTx(context, t.id),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
                        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          TextButton(onPressed: () => openTx(context, t.id), child: Text(l.fixAmount)),
                          TextButton(
                            onPressed: () => s.mutate((r) => r.markReviewed(t.id)),
                            child: Text(l.looksRight),
                          ),
                        ]),
                      ),
                    ]),
                ]),
              ],
              if (items.isNotEmpty) ...[
              SectionTitle(l.unrecognised),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                child: Text(l.unrecognisedHelp, style: TextStyle(color: mutedOf(context))),
              ),
              for (final (id, provider, body, at) in items)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          ProviderBadge(provider, size: 24),
                          const SizedBox(width: 8),
                          Expanded(child: Text(providerName(provider, langOf(context)))),
                          Text(shortDate(at, lang)),
                        ]),
                        const SizedBox(height: 8),
                        SelectableText(body),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          IconButton(
                            tooltip: l.copyRedacted,
                            icon: const Icon(Icons.content_copy_outlined),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: redactSms(body)));
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
                            },
                          ),
                          IconButton(
                            tooltip: l.shareToDeveloper,
                            icon: const Icon(Icons.share_outlined),
                            onPressed: () async {
                              final v = await Native.appVersion();
                              await Native.shareText(l.shareSubject,
                                  'Kise $v · ${providerName(provider, 'en')}\n\n${redactSms(body)}');
                            },
                          ),
                          const Spacer(),
                          TextButton(onPressed: () => s.mutate((r) => r.dismissUnparsed(id)), child: Text(l.dismiss)),
                          FilledButton.tonal(
                            onPressed: () {
                              s.mutate((r) => r.dismissUnparsed(id));
                              openAddTransaction(context, prefillNote: body.length > 120 ? body.substring(0, 120) : body);
                            },
                            child: Text(l.addByHand),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ],
            ]),
    );
  }
}
