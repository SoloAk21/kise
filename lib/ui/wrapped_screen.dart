import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'fees_screen.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

/// "Your year with Kise": the year's money in a few cards, to look back on or share.
class WrappedScreen extends StatefulWidget {
  const WrappedScreen({super.key});
  @override
  State<WrappedScreen> createState() => _WrappedScreenState();
}

class _WrappedScreenState extends State<WrappedScreen> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final (from, to) = feePeriodRange(FeePeriod.year, DateTime.now(), _offset);
    final y = yearInReview(s.txs, from, to);
    final year = activeCalendar == CalendarKind.ethiopian ? '${EthDate.fromGregorian(from).year}' : '${from.year}';
    final cat = y.topCategory == null ? null : s.category(y.topCategory!.key);
    final muted = mutedOf(context);

    Widget card(String label, String value, {String? sub, Color? color, VoidCallback? onTap}) => Group(children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(label, style: theme.textTheme.labelLarge?.copyWith(color: muted)),
                const SizedBox(height: 6),
                Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: color)),
                if (sub != null) ...[const SizedBox(height: 4), Text(sub, style: TextStyle(color: muted))],
              ]),
            ),
          ),
        ]);

    final lines = <String>[
      l.wrappedTitle(year),
      '${l.moneyIn}: ${money(y.income, lang)}',
      '${l.moneyOut}: ${money(y.expense, lang)}',
      if (cat != null) '${l.wrappedTopCategory}: ${cat.label(lang)}',
      '${l.feesTitle}: ${money(y.fees, lang)}',
      l.wrappedActive(y.days, y.count),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.wrappedTitle(year)), actions: [
        if (y.count > 0)
          IconButton(
            tooltip: l.share,
            icon: const Icon(Icons.ios_share),
            onPressed: () => Native.shareText(l.wrappedTitle(year), lines.join('\n')),
          ),
      ]),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            tooltip: l.previous,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _offset++),
          ),
          Text(year, style: theme.textTheme.titleMedium),
          IconButton(
            tooltip: l.next,
            icon: const Icon(Icons.chevron_right),
            onPressed: _offset == 0 ? null : () => setState(() => _offset--),
          ),
        ]),
        if (y.count == 0)
          EmptyState(title: l.wrappedEmpty, body: l.noTransactionsBody)
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(l.wrappedActive(y.days, y.count), style: theme.textTheme.bodyLarge),
          ),
          card(l.moneyIn, money(y.income, lang), color: positiveOf(context)),
          const SizedBox(height: 12),
          card(l.moneyOut, money(y.expense, lang), color: negativeOf(context),
              sub: y.net >= 0 ? l.wrappedKept(money(y.net, lang)) : l.wrappedOver(money(-y.net, lang))),
          if (cat != null) ...[
            const SizedBox(height: 12),
            card(l.wrappedTopCategory, cat.label(lang), sub: money(y.topCategory!.value, lang)),
          ],
          if (y.topPerson != null) ...[
            const SizedBox(height: 12),
            card(l.wrappedTopPerson, y.topPerson!.key, sub: money(y.topPerson!.value, lang)),
          ],
          if (y.busiestMonth != null) ...[
            const SizedBox(height: 12),
            card(l.wrappedBusiestMonth, monthName(y.busiestMonth!.key, lang), sub: money(y.busiestMonth!.value, lang)),
          ],
          if (y.biggest != null) ...[
            const SizedBox(height: 12),
            card(l.wrappedBiggest, money(y.biggest!.amount, lang),
                sub: [y.biggest!.counterparty, shortDate(y.biggest!.occurredAt, lang)].whereType<String>().join(' · '),
                onTap: () => openTx(context, y.biggest!.id)),
          ],
          const SizedBox(height: 12),
          card(l.feesTitle, money(y.fees, lang),
              color: negativeOf(context), onTap: () => openPage(context, const FeesScreen())),
        ],
      ]),
    );
  }
}
