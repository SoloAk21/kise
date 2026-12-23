import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'balance_gaps.dart';
import 'recurring_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'shell.dart';
import '../core/sms/telecom.dart';
import 'theme.dart';
import 'to_file_screen.dart';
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
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The name is written next to it, so the mark itself is not read out twice.
            const ExcludeSemantics(child: KiseLogo(size: 34)),
            const SizedBox(width: 10),
            Text(l.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.hideAmounts ? l.showAmounts : l.hideAmounts,
            icon: Icon(s.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: s.toggleHideAmounts,
          ),
          if (s.busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(tooltip: l.checkMessages, icon: const Icon(Icons.refresh), onPressed: () => _rescan(context)),
          // Profile, with Settings one tap further: the person's own corner, like a phone's account icon.
          IconButton(
            tooltip: l.profile,
            icon: ProfileAvatar(name: s.profileName, size: 34),
            onPressed: () => openPage(context, ProfileScreen(shell: shell)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _rescan(context),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 104),
          children: [
            // Past 50 years the line says nothing useful, so it steps aside.
            if (runway != null && perDay > 0 && runway < 50 * 365) _RunwayLine(days: runway, perDay: perDay),
            if (s.backupStale)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Group(
                  margin: EdgeInsets.zero,
                  children: [
                    ListTile(
                      leading: Icon(Icons.cloud_off_outlined, color: warningOf(context)),
                      title: Text(l.backupStale),
                      subtitle: Text(l.googleBackup),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const SettingsScreen(page: SettingsPage.backup)),
                    ),
                  ],
                ),
              ),
            if (s.alertsOn && s.popupNotAsked) const _PopupAsk(),
            _NetWorth(accounts: withBalance, total: total, monthNet: month.net),
            _QuickActions(shell: shell),
            const SizedBox(height: 12),
            _AllowanceCard(cap: s.spendingCap, onTap: () => shell?.go(2)),
            if (s.unparsedCount > 0 || s.reviewCount > 0 || s.gapCount > 0 || s.fileThisWeek) ...[
              const SizedBox(height: 12),
              Group(
                children: [
                  if (s.gapCount > 0)
                    ListTile(
                      leading: const Icon(Icons.balance_outlined),
                      title: Text(l.gapBanner(s.gapCount)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const BalanceGapsScreen()),
                    ),
                  if (s.fileThisWeek)
                    ListTile(
                      leading: const Icon(Icons.sell_outlined),
                      title: Text(l.fileBanner(s.toFile.fold(0, (n, u) => n + u.txs.length))),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const ToFileScreen()),
                    ),
                  if (s.reviewCount > 0)
                    ListTile(
                      leading: const Icon(Icons.fact_check_outlined),
                      title: Text(l.checkTheseBanner(s.reviewCount)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const UnrecognisedScreen()),
                    ),
                  if (s.unparsedCount > 0)
                    ListTile(
                      leading: const Icon(Icons.error_outline),
                      title: Text(l.unrecognisedBanner(s.unparsedCount)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, const UnrecognisedScreen()),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            _Periods(now: now, month: month),
            if (upcoming.isNotEmpty) ...[
              SectionTitle(
                l.upcoming,
                action: TextButton(onPressed: () => openPage(context, const RecurringScreen()), child: Text(l.seeAll)),
              ),
              Group(
                children: [
                  for (final (r, due) in upcoming)
                    ListTile(
                      leading: const Icon(Icons.event_repeat_outlined),
                      title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(dueLabel(l, due, now, lang)),
                      trailing: Text(money(r.amount, lang), style: _tabular(theme)),
                    ),
                ],
              ),
            ],
            if (s.packages.isNotEmpty) ...[
              SectionTitle(l.packagesTitle),
              Group(
                children: [for (final p in s.packages.take(4)) _PackageTile(p: p, lang: lang)],
              ),
            ],
            SectionTitle(
              l.recent,
              action: s.txs.isEmpty ? null : TextButton(onPressed: () => shell?.go(1), child: Text(l.seeAll)),
            ),
            if (s.txs.isEmpty)
              EmptyState(title: l.noTransactions, body: l.noTransactionsBody)
            else
              Group(
                children: [
                  for (final t in s.txs.take(6))
                    TxTile(
                      tx: t,
                      category: s.category(t.categoryId),
                      lang: lang,
                      showDate: true,
                      onTap: () => openTx(context, t.id),
                    ),
                ],
              ),
          ],
        ),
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

TextStyle? _tabular(ThemeData t) => t.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500);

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
        : days < 730
        ? l.nMonths(days ~/ 30)
        : l.nYears(days ~/ 365);
    final color = warn ? warningOf(context) : mutedOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Icon(warn ? Icons.warning_amber_rounded : Icons.timelapse, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.runway(span, compact(perDay, lang)),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: warn ? color : null),
            ),
          ),
        ],
      ),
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
    final huge = accounts.isNotEmpty && total.abs() >= 1e9;
    const white = Kc.onBrand; // text on the brand-green card
    final soft = white.withValues(alpha: 0.7);

    // The "pocket": one deep-green card that holds the balance and every account in it.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Kc.brand),
          ),
          child: InkWell(
            onTap: () => openPage(context, const WalletsScreen()),
            child: CustomPaint(
              painter: const _CardLines(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.netWorth, style: theme.textTheme.bodyMedium?.copyWith(color: soft)),
                        ),
                        if (accounts.isNotEmpty && monthNet != 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${up ? '↑' : '↓'} ${compact(monthNet.abs(), lang)}'
                              '${pct == null || amountsHidden || pct.abs() >= 1000 ? '' : ' · ${pct.abs().toStringAsFixed(1)}%'}',
                              style: theme.textTheme.labelMedium?.copyWith(color: white, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Up to hundreds of millions the full amount fits (shrinking a little if needed);
                    // past a billion the big line says "1.25B ETB" and the exact amount sits below it.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        accounts.isEmpty
                            ? '—'
                            : (huge ? '${compact(total, lang)} ${currencyWord(lang)}' : money(total, lang)),
                        // TalkBack reads the exact amount below instead of both.
                        semanticsLabel: huge && !amountsHidden ? '' : null,
                        maxLines: 1,
                        style: theme.textTheme.displaySmall?.copyWith(color: white),
                      ),
                    ),
                    if (huge && !amountsHidden)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(money(total, lang), style: theme.textTheme.bodySmall?.copyWith(color: soft)),
                      ),
                    if (accounts.isEmpty)
                      Text(l.balanceUnknown, style: theme.textTheme.bodySmall?.copyWith(color: soft))
                    else ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: accounts.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final a = accounts[i];
                            return Container(
                              padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ProviderBadge(a.providerId, size: 32),
                                  const SizedBox(width: 8),
                                  Text(
                                    compact(a.balance!, lang),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fine lines on the balance card, like the guilloche on a bank card: quarter circles spreading
/// from the bottom-right corner, faint enough that the numbers stay the only thing you read.
class _CardLines extends CustomPainter {
  const _CardLines();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Kc.onBrand.withValues(alpha: 0.07);
    final c = Offset(size.width * 1.02, size.height * 1.05);
    for (var r = 36.0; r < size.width * 0.95; r += 13) {
      canvas.drawCircle(c, r, paint);
    }
    // A second, wider set from the top left, crossing the first one softly.
    final p2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Kc.onBrand.withValues(alpha: 0.04);
    final c2 = Offset(-size.width * 0.2, -size.height * 0.6);
    for (var r = size.height * 0.7; r < size.width * 0.9; r += 18) {
      canvas.drawCircle(c2, r, p2);
    }
  }

  @override
  bool shouldRepaint(_CardLines oldDelegate) => false;
}

/// Four round shortcuts under the balance: the things people do most.
class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.shell});
  final ShellState? shell;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget item(IconData icon, String label, VoidCallback onTap, {bool primary = false}) {
      final theme = Theme.of(context);
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primary ? theme.colorScheme.primary : fillOf(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(icon, color: primary ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Row(
        children: [
          item(Icons.add, l.add, () => openAddTransaction(context), primary: true),
          item(Icons.flag_outlined, l.plan, () => shell?.go(2)),
          item(Icons.insights_outlined, l.reports, () => shell?.go(3)),
          item(Icons.account_balance_outlined, l.accountsShort, () => openPage(context, const WalletsScreen())),
        ],
      ),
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
      if (v <= 0) color = negativeOf(context);
    } else {
      label = l.spentWithoutBudget;
      value = money(spentWithoutBudget(s.txs, s.budgets, now), lang);
      icon = Icons.add_circle_outline;
    }
    return Group(
      children: [
        ListTile(
          onTap: onTap,
          minVerticalPadding: 14,
          leading: Icon(icon),
          title: Text(label, style: theme.textTheme.bodySmall),
          subtitle: Text(value, style: theme.textTheme.titleLarge?.copyWith(color: color)),
          trailing: const Icon(Icons.chevron_right),
        ),
      ],
    );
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
  late int _sel = AppScope.read(context).homePeriod; // Settings > General > Home opens on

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(label, style: theme.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              compact(v, lang),
              style: color == theme.colorScheme.onSurface ? fig : fig?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        decoration: BoxDecoration(color: fillOf(context), borderRadius: BorderRadius.circular(kRadius)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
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
            Row(
              children: [
                Expanded(
                  child: Text(range, style: theme.textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Text(l.txnCount(p.count), style: theme.textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                figure(Icons.south_west, positiveOf(context), l.filterIn, p.income),
                figure(Icons.north_east, negativeOf(context), l.filterOut, p.expense),
                figure(Icons.drag_handle, theme.colorScheme.onSurface, l.net, p.net),
              ],
            ),
            const SizedBox(height: 10),
            Meter(outShare.toDouble()),
          ],
        ),
      ),
    );
  }
}

/// Asked once, after an update, of people who set Kise up before the pop-up card existed.
class _PopupAsk extends StatefulWidget {
  const _PopupAsk();
  @override
  State<_PopupAsk> createState() => _PopupAskState();
}

class _PopupAskState extends State<_PopupAsk> {
  bool? _on;
  late final _life = AppLifecycleListener(onResume: _check);

  void _check() => Native.popupState().then((v) {
    if (!mounted) return;
    setState(() => _on = v);
    if (v) AppScope.read(context).markPopupAsked();
  });

  @override
  void initState() {
    super.initState();
    _life;
    _check();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_on != false) return const SizedBox.shrink();
    final l = L.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Group(
        margin: EdgeInsets.zero,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.picture_in_picture_alt_outlined, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 14),
                    Expanded(child: Text(l.popupAsk, style: Theme.of(context).textTheme.bodyLarge)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  children: [
                    TextButton(onPressed: AppScope.read(context).markPopupAsked, child: Text(l.notNow)),
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
                      onPressed: () => turnOnPopup(context),
                      child: Text(l.turnOn),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One running phone package: what it is, how much is used or left, and when it ends.
class _PackageTile extends StatelessWidget {
  const _PackageTile({required this.p, required this.lang});
  final PhonePackage p;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final exp = p.expires;
    final soon = exp != null && exp.difference(DateTime.now()) < const Duration(hours: 3);
    final status = [
      if (p.left != null) l.packageLeft(p.left!) else if (p.usedPct != null) l.packageUsed(p.usedPct!),
      if (exp != null) l.packageUntil('${dateOnly(exp, lang)} ${timeOnly(exp, lang)}'),
    ].join(' · ');
    return ListTile(
      leading: Icon(switch (p.kind) {
        PackageKind.data => Icons.signal_cellular_alt,
        PackageKind.voice => Icons.call_outlined,
        PackageKind.sms => Icons.sms_outlined,
        PackageKind.other => Icons.speed,
      }),
      title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(status, style: soon ? TextStyle(color: negativeOf(context)) : null),
          if (p.usedPct != null) ...[const SizedBox(height: 6), Meter(p.usedPct! / 100)],
        ],
      ),
    );
  }
}
