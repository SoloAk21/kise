import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'recurring_screen.dart';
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
    final withBalance = s.fundedAccounts;
    final total = s.netWorth;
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
            onPressed: () => openPage(context, const SettingsScreen()),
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
          if (s.backupStale)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Group(children: [
                ListTile(
                  leading: const Icon(Icons.cloud_off_outlined, color: Kc.warning),
                  title: Text(l.backupStale),
                  subtitle: Text(l.googleBackup),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openPage(context, const SettingsScreen()),
                ),
              ]),
            ),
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
                onTap: () => openPage(context, const UnrecognisedScreen()),
              ),
            ]),
          ],
          const SizedBox(height: 12),
          _Periods(now: now, month: month),
          if (upcoming.isNotEmpty) ...[
            SectionTitle(l.upcoming,
                action: TextButton(onPressed: () => openPage(context, const RecurringScreen()), child: Text(l.seeAll))),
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
            Group(children: [
              for (final t in s.txs.take(6))
                TxTile(
                    tx: t, category: s.category(t.categoryId), lang: lang, showDate: true, onTap: () => openTx(context, t.id)),
            ]),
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
    t.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500);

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
  final days = daysBetween(now, due);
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
    final shades = [for (final a in shown) providerColor(a.providerId), ink.withValues(alpha: 0.16)];

    // The hero sits on the page itself, not in a sheet: the number is the design.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(kRadius),
          onTap: () => openPage(context, const WalletsScreen()),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(l.netWorth.toUpperCase(),
                        style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.1))),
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
                ?.copyWith(fontWeight: FontWeight.w500)),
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
            style: theme.textTheme.titleLarge?.copyWith(color: color)),
        trailing: const Icon(Icons.chevron_right),
      ),
    ]);
  }
}

/// One card for the current day, week or month: a segmented switch, the date range, and money in,
/// out and net side by side with a bar showing how much of what came in went out.
class _Periods extends StatefulWidget {
  const _Periods({required this.now, required this.month});
  final DateTime now;
  final PeriodSummary month;
  @override
  State<_Periods> createState() => _PeriodsState();
}

class _PeriodsState extends State<_Periods> {
  int _sel = 2; // month

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = widget.now;
    final ws = weekStart(now);
    final (p, range) = switch (_sel) {
      0 => (today(s.txs, now), shortDate(now, lang)),
      1 => (thisWeek(s.txs, now), '${shortDate(ws, lang)} – ${shortDate(ws.add(const Duration(days: 6)), lang)}'),
      _ => (widget.month, monthName(now, lang)),
    };
    final fig = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);
    final outShare = p.income <= 0 ? (p.expense > 0 ? 1.0 : 0.0) : (p.expense / p.income).clamp(0.0, 1.0);

    Widget figure(IconData icon, Color color, String label, double v) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(child: Text(label, style: theme.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 2),
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(compact(v, lang), style: fig)),
          ]),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(
            color: fillOf(context),
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              segments: [
                ButtonSegment(value: 0, label: Text(l.day)),
                ButtonSegment(value: 1, label: Text(l.week)),
                ButtonSegment(value: 2, label: Text(l.monthLabel)),
              ],
              selected: {_sel},
              onSelectionChanged: (v) => setState(() => _sel = v.first),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(range, style: theme.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
            Text(l.txnCount(p.count), style: theme.textTheme.labelMedium),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            figure(Icons.south_west, positiveOf(context), l.filterIn, p.income),
            figure(Icons.north_east, mutedOf(context), l.filterOut, p.expense),
            figure(Icons.drag_handle, theme.colorScheme.onSurface, l.net, p.net),
          ]),
          const SizedBox(height: 10),
          Meter(outShare.toDouble()),
        ]),
      ),
    );
  }
}
