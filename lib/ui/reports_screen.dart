import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/analytics/analytics.dart';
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
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final months = lastMonths(s.txs, _month, 6);
    final byCat = spendByCategory(s.txs, _month);
    final totalSpent = byCat.fold<double>(0, (a, e) => a + e.value);
    final fees = feesByProvider(s.txs, month: _month).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final recurring = detectRecurring(s.txs);
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;

    return Scaffold(
      appBar: AppBar(title: Text(l.reports)),
      body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
          ),
          Text(monthName(_month, lang), style: theme.textTheme.titleMedium),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: isCurrent ? null : () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
          ),
        ]),
        SectionTitle(l.lastSixMonths),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InOutBars(
            labels: [for (final m in months) DateFormat.MMM(lang == 'am' ? 'am' : 'en').format(m.month)],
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
            title: Text(providerById(e.key)?.name ?? e.key),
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
