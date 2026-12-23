import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/learned.dart';
import '../core/sms/parser.dart' show toAmount;
import '../core/sms/providers.dart';
import '../core/sms/redact.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'balance_gaps.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

class UnrecognisedScreen extends StatelessWidget {
  const UnrecognisedScreen({super.key});

  /// The person reads the message for Kise: money in or out, which figure is the amount and which
  /// the balance. Kise stores it and reads later messages of the same shape the same way.
  /// [amount] and [credit]: what the balance says it was, chosen beforehand.
  static Future<void> teach(
    BuildContext context,
    int id,
    String provider,
    String body,
    DateTime at, {
    double? amount,
    bool credit = false,
  }) async {
    final s = AppScope.of(context);
    final l = L.of(context);
    final figures = figuresIn(body);
    var dir = credit ? Direction.credit : Direction.debit;
    var amountAt = amount == null ? 0 : figures.indexWhere((f) => ((toAmount(f) ?? 0) - amount).abs() < 0.05);
    if (amountAt < 0) amountAt = 0;
    int? balanceAt;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.teachKise, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(l.teachKiseHelp, style: TextStyle(color: mutedOf(ctx))),
                const SizedBox(height: 12),
                Text(body, style: Theme.of(ctx).textTheme.bodySmall),
                const SizedBox(height: 16),
                SegmentedButton<Direction>(
                  segments: [
                    ButtonSegment(value: Direction.debit, label: Text(l.spent)),
                    ButtonSegment(value: Direction.credit, label: Text(l.received)),
                  ],
                  selected: {dir},
                  onSelectionChanged: (v) => set(() => dir = v.first),
                ),
                const SizedBox(height: 16),
                Text(l.teachAmount, style: Theme.of(ctx).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < figures.length; i++)
                      ChoiceChip(
                        label: Text(figures[i]),
                        selected: amountAt == i,
                        onSelected: (_) => set(() {
                          amountAt = i;
                          if (balanceAt == i) balanceAt = null;
                        }),
                      ),
                  ],
                ),
                if (figures.length > 1) ...[
                  const SizedBox(height: 16),
                  Text(l.teachBalance, style: Theme.of(ctx).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l.noneShown),
                        selected: balanceAt == null,
                        onSelected: (_) => set(() => balanceAt = null),
                      ),
                      for (var i = 0; i < figures.length; i++)
                        if (i != amountAt)
                          ChoiceChip(
                            label: Text(figures[i]),
                            selected: balanceAt == i,
                            onSelected: (_) => set(() => balanceAt = i),
                          ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                    const SizedBox(width: 8),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    s.mutate(
      (r) => r.teachFormat(
        id,
        provider: provider,
        body: body,
        at: at,
        direction: dir,
        amountAt: amountAt,
        balanceAt: balanceAt,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.teachSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    if (!s.isOpen) return const Scaffold();
    final items = s.repo.unparsed();
    final check = s.txs.where((t) => t.needsReview && !t.excluded).toList();
    final gaps = s.balanceGaps.length;
    return Scaffold(
      appBar: AppBar(title: Text(l.toCheck)),
      body: items.isEmpty && check.isEmpty && gaps == 0
          ? ListView(children: [EmptyState(title: l.unrecognisedEmpty, body: '', icon: Icons.check_circle_outline)])
          : ListView(padding: const EdgeInsets.only(bottom: 32), children: [
              if (gaps > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Group(children: [
                    ListTile(
                      leading: const Icon(Icons.balance_outlined),
                      title: Text(l.gapTitle),
                      subtitle: Text(l.balDiffers(gaps)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const BalanceGapsScreen()),
                    ),
                  ]),
                ),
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
                        ]),
                        // Three labels do not fit one row on a small phone in every language: wrap.
                        OverflowBar(alignment: MainAxisAlignment.end, spacing: 8, overflowAlignment: OverflowBarAlignment.end, children: [
                          TextButton(onPressed: () => s.mutate((r) => r.dismissUnparsed(id)), child: Text(l.dismiss)),
                          if (figuresIn(body).isNotEmpty)
                            TextButton(
                              onPressed: () => teach(context, id, provider, body, at),
                              child: Text(l.teachKise),
                            ),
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
