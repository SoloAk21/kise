import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'balance_gaps.dart';
import 'bank_card.dart';
import 'manage_screens.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

/// Every account as the card it stands for, in a carousel; the chosen card's details and latest
/// transactions underneath.
class WalletsScreen extends StatefulWidget {
  const WalletsScreen({super.key});
  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  int _index = 0;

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
    final cards = [for (final e in ordered) ...(e.value..sort((a, b) => (b.balance ?? 0).compareTo(a.balance ?? 0)))];
    final hasCash = groups.containsKey(cashProvider.id);
    final i = cards.isEmpty ? 0 : _index.clamp(0, cards.length - 1);
    final a = cards.isEmpty ? null : cards[i];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.wallets),
        actions: [
          IconButton(
            tooltip: l.manageAccounts,
            icon: const Icon(Icons.tune),
            onPressed: () => openPage(context, const AccountsScreen()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.netWorth, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                FitLine(Text(money(s.netWorth, lang), maxLines: 1, style: theme.textTheme.headlineSmall)),
                Text(l.accountsCount(s.accounts.length), style: theme.textTheme.bodySmall),
                // Borrowed money sits in the accounts above but isn't the person's; money lent out is.
                if (s.loansBalance.abs() >= 0.005)
                  Text(l.afterLoans(money(s.netWorth + s.loansBalance, lang)), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          // What Kise worked out by itself but isn't sure of: one tap confirms, a tap on the row changes it.
          if (s.whoseQuestions.isNotEmpty || s.unnamedAccounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Group(
                children: [
                  for (final (a, name) in s.whoseQuestions)
                    _ConfirmRow(
                      leading: ProviderBadge(a.providerId),
                      title: '${accountLabel(a, lang)} · ${whoseLabel(a.whose, l)}',
                      body: l.whoseGreets(name),
                      onChange: () => chooseWhose(context, s.account(a.id) ?? a),
                      onConfirm: () => s.confirmWhose(a.id),
                    ),
                  if (s.unnamedAccounts.isNotEmpty)
                    _ConfirmRow(
                      leading: const Icon(Icons.how_to_reg_outlined),
                      title: '${s.unnamedAccounts.map((a) => accountLabel(a, lang)).join(', ')} · ${l.whoseMine}',
                      body: l.unnamedBody,
                      onChange: () => _pickNotMine(context, s.unnamedAccounts),
                      onConfirm: () => s.confirmMine(s.unnamedAccounts),
                    ),
                ],
              ),
            ),
          if (cards.isNotEmpty)
            CardCarousel(
              count: cards.length,
              initial: i,
              onChanged: (v) => setState(() => _index = v),
              builder: (context, k) => _Tappable(
                label: _cardLabel(
                  context,
                  cards[k],
                  s.hideAmounts ? null : s.accountNumber(cards[k].id),
                  s.hideAmounts ? '' : s.accountSeen(cards[k].id),
                ),
                onTap: () => openPage(context, AccountTxScreen(account: cards[k])),
                child: BankCard(
                  account: cards[k],
                  lang: lang,
                  holder: s.holderName(cards[k]),
                  fullNumber: s.accountNumber(cards[k].id),
                  seenNumber: s.accountSeen(cards[k].id),
                  hideNumber: s.hideAmounts,
                ),
              ),
            ),
          if (a != null) ...[const SizedBox(height: 8), _CardDetails(account: a, holder: s.holderName(a)), _Latest(account: a)],
          Group(
            children: [
              ListTile(
                leading: const SizedBox(width: 40, child: Icon(Icons.calculate_outlined)),
                title: Text(l.countCash),
                subtitle: hasCash ? null : Text(l.countCashBody, maxLines: 2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => countCash(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A card as one button for TalkBack: what it is, its number and balance, and that it opens.
String _cardLabel(BuildContext context, Account a, String? full, String seen) {
  final l = L.of(context);
  final lang = langOf(context);
  final p = providerById(a.providerId) ?? cashProvider;
  final kind = p.id == cashProvider.id ? l.cardCash : (p.isWallet ? l.cardWallet : l.cardBank);
  final number = cardNumber(a.numberHint, full, seen);
  return l.a11yCard(
    providerFullName(p.id, lang),
    kind,
    number.isEmpty ? '—' : number.replaceAll('•', '').trim(),
    a.balance == null ? '—' : money(a.balance!, lang),
  );
}

/// A tappable card: ripple clipped to its corners, read as one button.
class _Tappable extends StatelessWidget {
  const _Tappable({required this.label, required this.onTap, required this.child});
  final String label;
  final VoidCallback onTap;
  final Widget child;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: child),
    ),
  );
}

/// Number (copy, or type the whole one), holder, last update and whether it counts in net worth.
class _CardDetails extends StatelessWidget {
  const _CardDetails({required this.account, required this.holder});
  final Account account;
  final String? holder;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final a = account;
    final isCash = a.providerId == cashProvider.id;
    final full = s.accountNumber(a.id);
    final shown = s.hideAmounts ? cardNumber(a.numberHint, null) : cardNumber(a.numberHint, full, s.accountSeen(a.id));

    Future<void> editNumber() async {
      final c = TextEditingController(text: full ?? '');
      final v = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.cardNumber),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.cardNumberBody),
              const SizedBox(height: 12),
              TextField(
                controller: c,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                  LengthLimitingTextInputFormatter(24),
                ],
                decoration: InputDecoration(labelText: accountLabel(a, lang)),
                onSubmitted: (v) => Navigator.pop(ctx, v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.save)),
          ],
        ),
      );
      if (v != null) s.setAccountNumber(a.id, v);
    }

    Future<void> editName() async {
      final c = TextEditingController(text: holder ?? '');
      final v = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.cardHolder),
          content: TextField(
            controller: c,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.name),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.save)),
          ],
        ),
      );
      if (v != null) s.setHolderName(a, v);
    }

    return Group(
      children: [
        if (!isCash)
          ListTile(
            leading: const Icon(Icons.numbers),
            title: Text(l.cardNumber),
            subtitle: Text(
              full == null ? [if (shown.isNotEmpty) shown, l.cardAddNumber].join(' · ') : shown,
              maxLines: 2,
              style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
            ),
            trailing: IconButton(
              tooltip: l.copy,
              icon: const Icon(Icons.copy_rounded, size: 20),
              onPressed: full == null && a.numberHint.isEmpty
                  ? null
                  : () {
                      // Marked sensitive (no clipboard preview) and cleared after a minute.
                      Native.copySensitive(full ?? a.numberHint);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
                    },
            ),
            onTap: editNumber,
          ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: Text(l.cardHolder),
          subtitle: Text(holder ?? l.cardAddName, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: editName,
        ),
        ListTile(
          leading: const Icon(Icons.account_balance_wallet_outlined),
          title: Text(l.cardBalance),
          subtitle: Text(
            [
              if (a.balanceAt != null) l.cardUpdated(shortDate(a.balanceAt!, lang)),
              if (a.whose != Whose.mine) whoseLabel(a.whose, l),
              if (!a.inTotal || a.apart) l.notCounted,
            ].join(' · '),
            maxLines: 2,
          ),
          trailing: FitAmount(
            Text(
              a.balance == null ? '—' : money(a.balance!, lang),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          onTap: isCash ? () => countCash(context) : () => correctBalance(context, a),
        ),
      ],
    );
  }
}

/// The chosen card's newest transactions, with a way to all of them.
class _Latest extends StatelessWidget {
  const _Latest({required this.account});
  final Account account;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final list = s.txs.where((t) => t.accountId == account.id).take(4).toList();
    if (list.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l.recent),
        Group(
          children: [
            for (final t in list)
              TxTile(
                tx: t,
                category: s.category(t.categoryId),
                lang: lang,
                showDate: true,
                onTap: () => openTx(context, t.id),
              ),
            ListTile(
              title: Text(l.cardSeeTx),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage(context, AccountTxScreen(account: account)),
            ),
          ],
        ),
      ],
    );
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
    final current = s.account(account.id) ?? account;
    return Scaffold(
      appBar: AppBar(
        title: Text(accountLabel(account, lang)),
        actions: [
          if (account.providerId != cashProvider.id)
            IconButton(
              tooltip: l.correctBalance,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => correctBalance(context, account),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: BankCard(
              account: s.account(account.id) ?? account,
              lang: lang,
              holder: s.holderName(s.account(account.id) ?? account),
              fullNumber: s.accountNumber(account.id),
              seenNumber: s.accountSeen(account.id),
              hideNumber: s.hideAmounts,
            ),
          ),
          if (account.providerId != cashProvider.id)
            Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: Text(l.whoseAccount),
                  subtitle: Text(
                    [whoseLabel(current.whose, l), if (s.whoseAuto(current.id)) l.whoseAuto].join(' · '),
                  ),
                  trailing: s.whoseQuestions.any((q) => q.$1.id == current.id)
                      ? TextButton(onPressed: () => s.confirmWhose(current.id), child: Text(l.confirm))
                      : const Icon(Icons.chevron_right),
                  onTap: () => chooseWhose(context, current),
                ),
                // A business's or someone else's account is always out of the person's totals.
                if (current.whose == Whose.mine || current.whose == Whose.joint)
                  SwitchTile(
                    secondary: const Icon(Icons.functions),
                    title: Text(l.countInTotal),
                    subtitle: Text(current.whose == Whose.joint ? l.countJointBody : l.countInTotalBody),
                    value: current.inTotal,
                    onChanged: (v) => s.mutate((r) => r.updateAccount(account.id, inTotal: v)),
                  ),
                if (current.whose == Whose.joint && current.inTotal)
                  ListTile(
                    leading: const Icon(Icons.pie_chart_outline),
                    title: Text(l.myShare),
                    subtitle: Text(l.myShareBody),
                    trailing: Text('${s.shareOf(current)}%', style: Theme.of(context).textTheme.titleMedium),
                    onTap: () => _chooseShare(context, current),
                  ),
                if (current.whose == Whose.other && s.repo.canDrop(current.id))
                  ListTile(
                    leading: Icon(Icons.delete_outline, color: negativeOf(context)),
                    title: Text(l.dropAccount),
                    subtitle: Text(l.dropAccountBody),
                    onTap: () => _dropAccount(context, current),
                  ),
              ],
            ),
          if (current.providerId != cashProvider.id && !current.apart) ...[
            BalanceStatus(account: current),
            const SizedBox(height: 12),
          ],
          if (list.isEmpty) EmptyState(title: l.noTransactions, body: ''),
          for (final t in list)
            TxTile(
              tx: t,
              category: s.category(t.categoryId),
              lang: lang,
              showDate: true,
              onTap: () => openTx(context, t.id),
            ),
        ],
      ),
    );
  }
}

/// Ethiopian birr notes and coins in circulation.
const _denominations = <double>[200, 100, 50, 10, 5, 1];

/// Lets the person count their notes; saves the total as the cash balance.
/// Lets the person type the balance their bank app shows when Kise's differs.
Future<void> correctBalance(BuildContext context, Account a) async {
  final s = AppScope.of(context);
  final l = L.of(context);
  final lang = langOf(context);
  final c = TextEditingController(text: a.balance?.toStringAsFixed(2) ?? '');
  final v = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.correctBalance),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.correctBalanceBody),
          const SizedBox(height: 12),
          TextField(
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]'))],
            decoration: InputDecoration(labelText: accountLabel(a, lang), suffixText: 'ETB'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, double.tryParse(c.text.replaceAll(',', '').trim())),
          child: Text(l.save),
        ),
      ],
    ),
  );
  if (v == null) return;
  s.setAccountBalance(a.id, v);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.balanceSet(money(v, lang)))));
    if (a.balance != null && a.providerId != cashProvider.id) await askWhatItWas(context, a, v - a.balance!);
  }
}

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
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final sum =
            counts.entries.fold<double>(0, (t, e) => t + e.key * e.value) +
            (double.tryParse(coins.text.replaceAll(',', '')) ?? 0);
        final theme = Theme.of(ctx);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.countCash, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(l.countCashBody, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              for (final d in _denominations)
                Row(
                  children: [
                    SizedBox(width: 72, child: Text('${d.toStringAsFixed(0)} ×', style: theme.textTheme.titleMedium)),
                    IconButton(
                      tooltip: '−',
                      onPressed: counts[d]! == 0 ? null : () => set(() => counts[d] = counts[d]! - 1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text('${counts[d]}', textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                    ),
                    IconButton(
                      tooltip: '+',
                      onPressed: () => set(() => counts[d] = counts[d]! + 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                    const Spacer(),
                    Text(money(d * counts[d]!, lang), style: theme.textTheme.bodyMedium),
                  ],
                ),
              const SizedBox(height: 8),
              TextField(
                controller: coins,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                decoration: InputDecoration(labelText: l.coinsAndOther),
                onChanged: (_) => set(() {}),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(l.total, style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(money(sum, lang), style: theme.textTheme.titleLarge),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.pop(ctx, sum), child: Text(l.saveCashBalance)),
              ),
            ],
          ),
        );
      },
    ),
  );
  if (total == null) return;
  s.setCashBalance(total);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.cashSaved(money(total, lang)))));
  }
}

/// One quiet line for something Kise decided by itself: "Confirm" keeps it, a tap opens the choice.
class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({
    required this.leading,
    required this.title,
    required this.body,
    required this.onChange,
    required this.onConfirm,
  });
  final Widget leading;
  final String title, body;
  final VoidCallback onChange, onConfirm;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: leading,
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(body),
    trailing: TextButton(onPressed: onConfirm, child: Text(L.of(context).confirm)),
    onTap: onChange,
  );
}

Future<void> _pickNotMine(BuildContext context, List<Account> accounts) async {
  final l = L.of(context);
  final lang = langOf(context);
  final a = await showDialog<Account>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(l.unnamedWhich),
      children: [
        for (final a in accounts)
          ListTile(
            leading: ProviderBadge(a.providerId),
            title: Text(accountLabel(a, lang)),
            onTap: () => Navigator.pop(ctx, a),
          ),
      ],
    ),
  );
  if (a != null && context.mounted) await chooseWhose(context, a);
}

Future<void> _chooseShare(BuildContext context, Account a) async {
  final s = AppScope.read(context);
  final v = await showDialog<int>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(L.of(ctx).myShare),
      children: [
        for (final p in const [100, 75, 67, 50, 33, 25])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, p),
            child: Text('$p%', style: Theme.of(ctx).textTheme.titleMedium),
          ),
      ],
    ),
  );
  if (v != null) s.setShare(a.id, v);
}

Future<void> _dropAccount(BuildContext context, Account a) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.dropAccount),
      content: Text(l.dropAccountAsk),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  Navigator.pop(context); // This account's page is about to have nothing to show.
  await s.dropAccount(a.id);
}

/// "Joint", "Business", "Someone else's" or "Mine".
String whoseLabel(Whose w, L l) => switch (w) {
  Whose.mine => l.whoseMine,
  Whose.joint => l.whoseJoint,
  Whose.business => l.whoseBusiness,
  Whose.other => l.whoseOther,
};

/// Asks whose money account [a] holds and saves the answer.
Future<void> chooseWhose(BuildContext context, Account a) async {
  final s = AppScope.of(context);
  final l = L.of(context);
  final theme = Theme.of(context);
  String body(Whose w) => switch (w) {
    Whose.mine => l.whoseMineBody,
    Whose.joint => l.whoseJointBody,
    Whose.business => l.whoseBusinessBody,
    Whose.other => l.whoseOtherBody,
  };
  final picked = await showDialog<Whose>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(l.whoseAccount),
      children: [
        for (final w in Whose.values)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  w == a.whose ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: w == a.whose ? theme.colorScheme.primary : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(whoseLabel(w, l), style: theme.textTheme.titleSmall),
                      Text(body(w), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
  if (picked != null && picked != a.whose) s.setWhose(a.id, picked);
}
