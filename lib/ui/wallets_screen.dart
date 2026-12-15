import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'manage_screens.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

/// Every account grouped by bank or wallet, with totals.
class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    if (!s.isOpen) return const Scaffold();

    final groups = <String, List<Account>>{};
    for (final a in s.accounts) {
      groups.putIfAbsent(a.providerId, () => []).add(a);
    }
    double sum(List<Account> as) => as.fold(0, (t, a) => t + (a.balance ?? 0));
    final ordered = groups.entries.toList()..sort((a, b) => sum(b.value).compareTo(sum(a.value)));
    final hasCash = groups.containsKey(cashProvider.id);
    final total = sum(s.accounts);

    return Scaffold(
      appBar: AppBar(title: Text(l.wallets), actions: [
        IconButton(
          tooltip: l.manageAccounts,
          icon: const Icon(Icons.tune),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsScreen())),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.netWorth, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(money(total, lang), style: theme.textTheme.headlineSmall),
            Text(l.accountsCount(s.accounts.length), style: theme.textTheme.bodySmall),
          ]),
        ),
        for (final e in ordered) ...[
          SectionTitle(_providerName(e.key, lang), action: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(money(sum(e.value), lang),
                style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface, fontFeatures: const [FontFeature.tabularFigures()])),
          )),
          Group(children: [
            for (final a in e.value)
              ListTile(
                leading: ProviderBadge(a.providerId, size: 36),
                title: Text(a.numberHint.isEmpty ? accountLabel(a, lang) : '••• ${a.numberHint}',
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: a.balanceAt == null ? null : Text(l.updated(shortDate(a.balanceAt!, lang))),
                trailing: Text(a.balance == null ? '—' : money(a.balance!, lang),
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()])),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountTxScreen(account: a))),
              ),
            if (e.key == cashProvider.id)
              ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: Text(l.countCash),
                onTap: () => countCash(context),
              ),
          ]),
        ],
        if (!hasCash) ...[
          SectionTitle(cashProvider.name),
          Group(children: [
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l.countCash),
              subtitle: Text(l.countCashBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => countCash(context),
            ),
          ]),
        ],
      ]),
    );
  }

  static String _providerName(String id, String lang) {
    final p = providerById(id);
    if (p == null) return id;
    return lang == 'am' ? p.nameAm : p.name;
  }
}

/// Transactions of one account.
class AccountTxScreen extends StatelessWidget {
  const AccountTxScreen({super.key, required this.account});
  final Account account;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final lang = langOf(context);
    final l = L.of(context);
    final list = s.txs.where((t) => t.accountId == account.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(accountLabel(account, lang))),
      body: list.isEmpty
          ? ListView(children: [EmptyState(title: l.noTransactions, body: '')])
          : ListView(padding: const EdgeInsets.only(bottom: 40), children: [
              for (final t in list)
                TxTile(
                    tx: t,
                    category: s.category(t.categoryId),
                    lang: lang,
                    showDate: true,
                    onTap: () => openTx(context, t.id)),
            ]),
    );
  }
}

/// Ethiopian birr notes and coins in circulation.
const _denominations = <double>[200, 100, 50, 10, 5, 1];

/// Lets the person count their notes; saves the total as the cash balance.
Future<void> countCash(BuildContext context) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final counts = {for (final d in _denominations) d: 0};
  final coins = TextEditingController();
  final total = await showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
      final sum = counts.entries.fold<double>(0, (t, e) => t + e.key * e.value) +
          (double.tryParse(coins.text.replaceAll(',', '')) ?? 0);
      final theme = Theme.of(ctx);
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.countCash, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(l.countCashBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          for (final d in _denominations)
            Row(children: [
              SizedBox(
                  width: 72,
                  child: Text('${d.toStringAsFixed(0)} ×', style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: '−',
                onPressed: counts[d]! == 0 ? null : () => set(() => counts[d] = counts[d]! - 1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 40,
                child: Text('${counts[d]}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              ),
              IconButton(
                tooltip: '+',
                onPressed: () => set(() => counts[d] = counts[d]! + 1),
                icon: const Icon(Icons.add_circle_outline),
              ),
              const Spacer(),
              Text(money(d * counts[d]!, lang), style: theme.textTheme.bodyMedium),
            ]),
          const SizedBox(height: 8),
          TextField(
            controller: coins,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(labelText: l.coinsAndOther),
            onChanged: (_) => set(() {}),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Text(l.total, style: theme.textTheme.titleMedium),
            const Spacer(),
            Text(money(sum, lang), style: theme.textTheme.titleLarge),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: () => Navigator.pop(ctx, sum), child: Text(l.saveCashBalance)),
          ),
        ]),
      );
    }),
  );
  if (total == null) return;
  s.setCashBalance(total);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.cashSaved(money(total, lang)))));
  }
}
