import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'settings_screen.dart';
import 'shell.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'unrecognised_screen.dart';
import 'wallets_screen.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final withBalance = s.accounts.where((a) => a.balance != null).toList()
      ..sort((a, b) => b.balance!.compareTo(a.balance!));
    final total = withBalance.fold<double>(0, (sum, a) => sum + a.balance!);
    final month = thisMonth(s.txs, now);
    final perDay = burnRate(s.txs, now);
    final runway = withBalance.isEmpty ? null : runwayDays(total, perDay);
    final upcoming = upcomingRecurring(s.recurring, s.txs, now).take(3).toList();
    final shell = context.findAncestorStateOfType<ShellState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          IconButton(
            tooltip: s.hideAmounts ? l.showAmounts : l.hideAmounts,
            icon: Icon(s.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: s.toggleHideAmounts,
          ),
          if (s.busy)
            const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
          else
            IconButton(
              tooltip: l.checkMessages,
              icon: const Icon(Icons.refresh),
              onPressed: () => _rescan(context),
            ),
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => openAddTransaction(context),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => _rescan(context),
        child: ListView(padding: const EdgeInsets.only(bottom: 104), children: [
          if (runway != null && perDay > 0) _RunwayLine(days: runway, perDay: perDay),
          _NetWorth(accounts: withBalance, total: total, monthNet: month.net),
          const SizedBox(height: 12),
          _AllowanceCard(cap: s.spendingCap, onTap: () => shell?.go(2)),
          if (s.unparsedCount > 0) ...[
            const SizedBox(height: 12),
            Group(children: [
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(l.unrecognisedBanner(s.unparsedCount)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UnrecognisedScreen())),
              ),
            ]),
          ],
          SectionTitle(l.currentPeriods),
          SizedBox(
            height: 148,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _PeriodCard(title: l.day, range: shortDate(now, lang), p: today(s.txs, now)),
                _PeriodCard(
                  title: l.week,
                  range: '${shortDate(weekStart(now), lang)} – ${shortDate(weekStart(now).add(const Duration(days: 6)), lang)}',
                  p: thisWeek(s.txs, now),
                ),
                _PeriodCard(title: l.monthLabel, range: monthName(now, lang), p: month),
              ],
            ),
          ),
          if (upcoming.isNotEmpty) ...[
            SectionTitle(l.upcoming,
                action: TextButton(onPressed: () => shell?.go(3), child: Text(l.seeAll))),
            Group(children: [
              for (final (r, due) in upcoming)
                ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(dueLabel(l, due, now, lang)),
                  trailing: Text(money(r.amount, lang), style: _tabular(theme)),
                ),
            ]),
          ],
          SectionTitle(l.recent,
              action: s.txs.isEmpty ? null : TextButton(onPressed: () => shell?.go(1), child: Text(l.seeAll))),
          if (s.txs.isEmpty)
            EmptyState(title: l.noTransactions, body: l.noTransactionsBody)
          else
            for (final t in s.txs.take(8))
              TxTile(
                  tx: t, category: s.category(t.categoryId), lang: lang, showDate: true, onTap: () => openTx(context, t.id)),
        ]),
      ),
    );
  }

  Future<void> _rescan(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final n = await s.importNew();
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rescanDone(n))));
  }
}

TextStyle? _tabular(ThemeData t) =>
    t.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()]);

/// Active recurring payments due within the next two weeks, soonest first, skipping ones
/// already paid in this cycle.
List<(RecurringItem, DateTime)> upcomingRecurring(List<RecurringItem> items, List<Tx> txs, DateTime now) {
  final today = dayStart(now);
  final out = <(RecurringItem, DateTime)>[];
  for (final r in items) {
    if (r.status != RecurringStatus.active) continue;
    final due = r.nextDueFrom(today);
    if (due.difference(today).inDays > 14) continue;
    out.add((r, due));
  }
  out.sort((a, b) => a.$2.compareTo(b.$2));
  return out;
}

String dueLabel(L l, DateTime due, DateTime now, String lang) {
  final days = DateTime.utc(due.year, due.month, due.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days == 0) return l.dueToday;
  if (days == 1) return l.dueTomorrow;
  return l.dueOn(shortDate(due, lang));
}

class _RunwayLine extends StatelessWidget {
  const _RunwayLine({required this.days, required this.perDay});
  final int days;
  final double perDay;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final warn = days < 30;
    final span = days < 14
        ? l.nDays(days)
        : days < 90
            ? l.nWeeks(days ~/ 7)
            : l.nMonths(days ~/ 30);
    final color = warn ? Kc.warning : mutedOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(children: [
        Icon(warn ? Icons.warning_amber_rounded : Icons.timelapse, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(l.runway(span, compact(perDay, lang)),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: warn ? color : null)),
        ),
      ]),
    );
  }
}

class _NetWorth extends StatelessWidget {
  const _NetWorth({required this.accounts, required this.total, required this.monthNet});
  final List<Account> accounts;
  final double total;
  final double monthNet;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final start = total - monthNet;
    final pct = start.abs() < 1 ? null : monthNet / start.abs() * 100;
    final up = monthNet >= 0;
    final positives = accounts.where((a) => a.balance! > 0).toList();
    final shown = positives.take(3).toList();
    final rest = positives.skip(3).toList();
    final restSum = rest.fold<double>(0, (a, b) => a + b.balance!);
    final ink = theme.colorScheme.onSurface;
    final shades = [ink, ink.withValues(alpha: 0.55), ink.withValues(alpha: 0.32), ink.withValues(alpha: 0.16)];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: fillOf(context),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen())),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(l.netWorth, style: theme.textTheme.titleSmall)),
                if (accounts.isNotEmpty && monthNet != 0)
                  Text(
                    '${up ? '↑' : '↓'} ${compact(monthNet.abs(), lang)}'
                    '${pct == null || amountsHidden ? '' : ' · ${pct.abs().toStringAsFixed(1)}%'} · ${l.mtd}',
                    style: theme.textTheme.labelMedium?.copyWith(
                        color: up ? positiveOf(context) : Kc.negative, fontWeight: FontWeight.w600),
                  ),
              ]),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(accounts.isEmpty ? '—' : money(total, lang), style: theme.textTheme.displaySmall),
              ),
              if (accounts.isEmpty)
                Text(l.balanceUnknown, style: theme.textTheme.bodySmall)
              else if (total > 0 && positives.isNotEmpty) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 8,
                    child: Row(children: [
                      for (var i = 0; i < shown.length; i++)
                        Expanded(
                          flex: (shown[i].balance! / total * 1000).round().clamp(1, 1000),
                          child: Container(
                              margin: EdgeInsets.only(right: i == shown.length - 1 && rest.isEmpty ? 0 : 2),
                              color: shades[i]),
                        ),
                      if (rest.isNotEmpty)
                        Expanded(flex: (restSum / total * 1000).round().clamp(1, 1000), child: Container(color: shades[3])),
                    ]),
                  ),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < shown.length; i++)
                  _LegendRow(color: shades[i], label: accountLabel(shown[i], lang), value: shown[i].balance!),
                if (rest.isNotEmpty) _LegendRow(color: shades[3], label: l.otherAccounts(rest.length), value: restSum),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label, required this.value});
  final Color color;
  final String label;
  final double value;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium)),
        Text(compact(value, langOf(context)),
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }
}

/// "Today you can spend" when a monthly cap exists; otherwise what went out without any budget.
class _AllowanceCard extends StatelessWidget {
  const _AllowanceCard({required this.cap, required this.onTap});
  final double? cap;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final String label, value;
    IconData icon;
    Color? color;
    if (cap != null) {
      final v = safeToSpendToday(s.txs, cap!, now);
      label = l.todayYouCanSpend;
      value = money(v < 0 ? 0 : v, lang);
      icon = Icons.today_outlined;
      if (v <= 0) color = Kc.negative;
    } else {
      label = l.spentWithoutBudget;
      value = money(spentWithoutBudget(s.txs, s.budgets, now), lang);
      icon = Icons.add_circle_outline;
    }
    return Group(children: [
      ListTile(
        onTap: onTap,
        minVerticalPadding: 14,
        leading: Icon(icon),
        title: Text(label, style: theme.textTheme.bodySmall),
        subtitle: Text(value,
            style: theme.textTheme.titleLarge?.copyWith(color: color, fontFeatures: const [FontFeature.tabularFigures()])),
        trailing: const Icon(Icons.chevron_right),
      ),
    ]);
  }
}

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({required this.title, required this.range, required this.p});
  final String title;
  final String range;
  final PeriodSummary p;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final small = theme.textTheme.labelMedium;
    final fig = theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]);
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: fillOf(context), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(l.txnCount(p.count), style: small),
        ]),
        Text(range, style: small, maxLines: 1, overflow: TextOverflow.ellipsis),
        const Spacer(),
        Row(children: [
          Text(l.net, style: small),
          const Spacer(),
          Text(compact(p.net, lang), style: fig?.copyWith(fontSize: 18)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.south_west, size: 14, color: positiveOf(context)),
          const SizedBox(width: 4),
          Text(compact(p.income, lang), style: fig),
          const Spacer(),
          Icon(Icons.north_east, size: 14, color: mutedOf(context)),
          const SizedBox(width: 4),
          Text(compact(p.expense, lang), style: fig),
        ]),
      ]),
    );
  }
}
