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
    return Scaffold(
      appBar: AppBar(title: Text(l.unrecognised)),
      body: items.isEmpty
          ? ListView(children: [EmptyState(title: l.unrecognisedEmpty, body: '', icon: Icons.check_circle_outline)])
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.unrecognisedHelp),
              const SizedBox(height: 12),
              for (final (id, provider, body, at) in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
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
            ]),
    );
  }
}
