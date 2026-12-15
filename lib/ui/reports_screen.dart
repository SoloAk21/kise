import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  /// Months back from the current one (0 = this month). Kept as an offset so a calendar switch just works.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final month = addMonths(DateTime.now(), _offset);
    final months = lastMonths(s.txs, month, 6);
    final byCat = spendByCategory(s.txs, month);
    final totalSpent = byCat.fold<double>(0, (a, e) => a + e.value);
    final fees = feesByProvider(s.txs, month: month).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final recurring = s.detectedRecurring;
    final isCurrent = _offset == 0;
    final cur = summarize(s.txs, month);
    final prev = summarize(s.txs, addMonths(month, -1));
    final rate = savingsRate(cur);
    final change = prev.expense > 0 ? (cur.expense - prev.expense) / prev.expense : null;
    final yearStart = DateTime(DateTime.now().year);
    final forecast = isCurrent && s.fundedAccounts.isNotEmpty ? monthEndForecast(s.txs, s.netWorth, DateTime.now()) : null;
    final (yearFees, feeCount) = feesBetween(s.txs, yearStart, DateTime.now().add(const Duration(days: 1)));

    return Scaffold(
      appBar: AppBar(title: Text(l.reports)),
      body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _offset--),
          ),
          Text(monthName(month, lang), style: theme.textTheme.titleMedium),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: isCurrent ? null : () => setState(() => _offset++),
          ),
        ]),
        SectionTitle(l.summary),
        Group(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _Figure(label: l.moneyIn, value: compact(cur.income, lang), color: positiveOf(context))),
                Expanded(child: _Figure(label: l.moneyOut, value: compact(cur.expense, lang))),
                Expanded(child: _Figure(label: l.net, value: compact(cur.net, lang))),
              ]),
              if (rate != null) ...[
                const SizedBox(height: 14),
                Meter(rate.clamp(0, 1).toDouble()),
                const SizedBox(height: 6),
                Text(l.savedOfIncome('${(rate * 100).round()}'), style: theme.textTheme.bodyMedium),
              ],
              if (change != null && change.abs() >= 0.01) ...[
                const SizedBox(height: 4),
                Text(
                  change > 0
                      ? l.spendingUp('${(change * 100).round()}')
                      : l.spendingDown('${(-change * 100).round()}'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: change > 0 ? Kc.warning : positiveOf(context)),
                ),
              ],
            ]),
          ),
          if (forecast != null)
            ListTile(
              leading: const Icon(Icons.trending_flat),
              title: Text(l.monthEnd),
              subtitle: Text(l.monthEndBody),
              trailing: Text(money(forecast, lang),
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            ),
          if (yearFees > 0)
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: Text(l.feesThisYear),
              subtitle: Text(l.feesYearBody('$feeCount')),
              trailing: Text(money(yearFees, lang),
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: Kc.negative)),
            ),
        ]),
        SectionTitle(l.lastSixMonths),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InOutBars(
            labels: [for (final m in months) monthShort(m.month, lang)],
            income: [for (final m in months) m.income],
            expense: [for (final m in months) m.expense],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Legend([(positiveOf(context), l.moneyIn), (theme.colorScheme.onSurface, l.moneyOut)]),
        ),
        SectionTitle(l.byCategory),
        if (byCat.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.nothingThisMonth))
        else
          for (final e in byCat)
            Builder(builder: (context) {
              final cat = s.category(e.key);
              final share = totalSpent == 0 ? 0.0 : e.value / totalSpent;
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(cat == null ? Icons.label_outline : categoryIcon(cat.icon),
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(cat?.label(lang) ?? l.noCategory)),
                    Text('${(share * 100).round()}%  ', style: theme.textTheme.labelMedium),
                    Text(money(e.value, lang), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                  const SizedBox(height: 6),
                  Meter(share),
                ]),
              );
            }),
        SectionTitle(l.feesByBank),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(l.feesExplain, style: theme.textTheme.bodySmall),
        ),
        for (final e in fees)
          ListTile(
            leading: ProviderBadge(e.key, size: 36),
            title: Text(providerName(e.key, langOf(context))),
            trailing: Text(money(e.value, lang), style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
          ),
        SectionTitle(l.recurring),
        if (recurring.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.recurringEmpty))
        else
          for (final r in recurring)
            ListTile(
              leading: const Icon(Icons.event_repeat),
              title: Text(r.counterparty),
              subtitle: Text('${r.intervalDays == 7 ? l.everyWeek : l.everyMonth} · ${l.dueOn(shortDate(r.nextDue, lang))}'),
              trailing: Text(money(r.amount, lang)),
            ),
      ]),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: theme.textTheme.labelMedium?.copyWith(color: mutedOf(context))),
      const SizedBox(height: 2),
      Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: color)),
    ]);
  }
}
