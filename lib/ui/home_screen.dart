import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'settings_screen.dart';
import 'shell.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'unrecognised_screen.dart';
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
    final month = summarize(s.txs, now);
    final withBalance = s.accounts.where((a) => a.balance != null).toList();
    final total = withBalance.fold<double>(0, (sum, a) => sum + a.balance!);
    final upcoming =
        detectRecurring(s.txs).where((r) => r.nextDue.isAfter(now.subtract(const Duration(days: 3)))).take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          if (s.busy)
            const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))),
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
        onRefresh: () async {
          final n = await s.importNew();
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rescanDone(n))));
        },
        child: ListView(padding: const EdgeInsets.only(bottom: 104), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.totalBalance, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(withBalance.isEmpty ? '—' : money(total, lang), style: theme.textTheme.displaySmall),
              ),
              if (withBalance.isEmpty)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.balanceUnknown, style: theme.textTheme.bodySmall)),
              const SizedBox(height: 24),
              Text(l.thisMonth, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(children: [
                _Figure(label: l.moneyIn, value: money(month.income, lang),
                    color: positiveOf(context)),
                _Figure(label: l.moneyOut, value: money(month.expense, lang)),
                _Figure(label: l.fees, value: money(month.fees, lang)),
              ]),
            ]),
          ),
          if (s.unparsedCount > 0) ...[
            const SizedBox(height: 20),
            Group(children: [
              ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(l.unrecognisedBanner(s.unparsedCount)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UnrecognisedScreen())),
              ),
            ]),
          ],
          if (s.accounts.isNotEmpty) ...[
            SectionTitle(l.accounts),
            Group(children: [
              for (final a in s.accounts)
                ListTile(
                  leading: ProviderBadge(a.providerId, size: 36),
                  title: Text(accountLabel(a, lang), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: a.balanceAt == null ? null : Text(shortDate(a.balanceAt!, lang)),
                  trailing: Text(a.balance == null ? '—' : money(a.balance!, lang),
                      style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()])),
                ),
            ]),
          ],
          if (upcoming.isNotEmpty) ...[
            SectionTitle(l.upcoming),
            Group(children: [
              for (final r in upcoming)
                ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: Text(r.counterparty),
                  subtitle: Text(l.dueOn(shortDate(r.nextDue, lang))),
                  trailing: Text(money(r.amount, lang)),
                ),
            ]),
          ],
          SectionTitle(l.recent,
              action: s.txs.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () => context.findAncestorStateOfType<ShellState>()?.go(1), child: Text(l.seeAll))),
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
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ]),
      );
}
