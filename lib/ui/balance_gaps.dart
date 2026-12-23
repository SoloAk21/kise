import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../core/analytics/balance_check.dart';
import '../core/model/models.dart';
import '../data/balance_repair.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'unrecognised_screen.dart';
import 'wallets_screen.dart';
import 'widgets.dart';

/// Whether an account's balance is the bank's, and when it last agreed with the messages.
class BalanceStatus extends StatelessWidget {
  const BalanceStatus({super.key, required this.account});
  final Account account;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final health = s.balanceHealth[account.id];
    if (health == null || account.balance == null) return const SizedBox.shrink();
    final gaps = s.balanceGaps.where((g) => g.accountId == account.id && !g.quiet).length;
    final stated = health.statedAt, matched = health.matchedAt;
    final Widget tile;
    if (gaps > 0) {
      tile = ListTile(
        leading: Icon(Icons.balance_outlined, color: warningOf(context)),
        title: Text(l.balDiffers(gaps)),
        subtitle: Text(l.balDiffersBody),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openPage(context, BalanceGapsScreen(accountId: account.id)),
      );
    } else if (matched != null && matched == stated) {
      tile = ListTile(
        leading: Icon(Icons.verified_outlined, color: positiveOf(context)),
        title: Text(l.balMatches),
        subtitle: Text(l.balMatchesOn(shortDate(matched, lang))),
      );
    } else if (stated != null) {
      tile = ListTile(
        leading: const Icon(Icons.account_balance_outlined),
        title: Text(l.balStated),
        subtitle: Text(l.balStatedOn(shortDate(stated, lang))),
      );
    } else {
      // Messages without balances: only the person can compare. Asked again after a month.
      final typed = s.balanceTypedAt(account.id);
      final due = typed == null || DateTime.now().difference(typed).inDays >= 30;
      tile = ListTile(
        leading: Icon(Icons.edit_note_outlined, color: due ? warningOf(context) : null),
        title: Text(due ? l.balConfirm : l.balWorkedOut),
        subtitle: Text(l.balWorkedOutBody),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => correctBalance(context, account),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Group(children: [tile]),
    );
  }
}

/// Every stretch where the bank's balance moved more than the messages explain, with a one-tap
/// answer for each. Small charges and interest wait together at the end.
class BalanceGapsScreen extends StatelessWidget {
  const BalanceGapsScreen({super.key, this.accountId});
  final int? accountId;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    if (!s.isOpen) return const Scaffold();
    final all = [
      for (final g in s.balanceGaps)
        if (accountId == null || g.accountId == accountId) g,
    ];
    final big = [
      for (final g in all)
        if (!g.quiet) g,
    ];
    final charges = [
      for (final g in all)
        if (g.quiet && g.amount < 0) g,
    ];
    final interest = [
      for (final g in all)
        if (g.quiet && g.amount > 0) g,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.gapTitle)),
      body: all.isEmpty
          ? ListView(
              children: [EmptyState(title: l.balMatches, body: '', icon: Icons.check_circle_outline)],
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: big.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                    child: Text(l.gapHelp, style: TextStyle(color: mutedOf(context))),
                  );
                }
                if (i <= big.length) return _GapCard(big[i - 1]);
                return Column(
                  children: [
                    if (charges.isNotEmpty) _SmallOnes(charges, credit: false),
                    if (interest.isNotEmpty) _SmallOnes(interest, credit: true),
                  ],
                );
              },
            ),
    );
  }
}

int? _category(AppState s, String name) => s.categories.where((c) => c.name == name).firstOrNull?.id;

class _SmallOnes extends StatelessWidget {
  const _SmallOnes(this.gaps, {required this.credit});
  final List<BalanceGap> gaps;
  final bool credit;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final sum = money(gaps.fold(0.0, (t, g) => t + g.amount.abs()), langOf(context));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Group(
        children: [
          ListTile(
            title: Text(credit ? l.gapInterests(sum) : l.gapCharges(sum)),
            subtitle: Text(l.gapSmall(gaps.length)),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
              child: TextButton(
                onPressed: () => s.mutate((r) {
                  final cat = _category(s, credit ? 'Other income' : 'Bank fees');
                  for (final g in gaps) {
                    r.fillGap(g, kind: TxKind.other, categoryId: cat);
                  }
                }),
                child: Text(l.gapAddAll),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GapCard extends StatelessWidget {
  const _GapCard(this.gap);
  final BalanceGap gap;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final account = s.account(gap.accountId);
    if (account == null) return const SizedBox.shrink();
    final out = gap.amount < 0;
    final amount = money(gap.amount.abs(), lang);
    final tx = s.txs.where((t) => t.id == gap.related).firstOrNull;
    final figure = tx == null ? amount : money(tx.amount, lang);
    final message = gap.cause == GapCause.unread
        ? s.repo.unparsed().where((u) => u.$1 == gap.related).firstOrNull
        : null;
    final why = switch (gap.cause) {
      GapCause.cash => l.gapWhyCash,
      GapCause.unread => l.gapWhyUnread,
      GapCause.ownTransfer => l.gapWhyOwn(switch (s.account(tx?.accountId)) {
        final a? => accountLabel(a, lang),
        _ => '',
      }),
      GapCause.doubled => l.gapWhyDoubled(figure),
      GapCause.wrongWay => l.gapWhyTurned(figure),
      _ => l.gapWhyOther,
    };
    // Not money without a message but one Kise read wrongly.
    final ours = tx != null && (gap.cause == GapCause.doubled || gap.cause == GapCause.wrongWay);
    final answers = _answers(context, gap);
    // What fixes it when the cause is one of Kise's own transactions or an unread message.
    final (String, VoidCallback)? direct = switch (gap.cause) {
      GapCause.unread when message != null => (
        l.gapRead,
        () => UnrecognisedScreen.teach(
          context,
          message.$1,
          message.$2,
          message.$3,
          message.$4,
          amount: gap.amount.abs(),
          credit: !out,
        ),
      ),
      GapCause.doubled when tx != null => (
        l.gapRemove,
        () {
          s.mutate((r) => r.deleteTx(tx.id));
          _say(context, l.gapFixed);
        },
      ),
      GapCause.wrongWay when tx != null => (
        l.gapTurn,
        () {
          s.mutate(
            (r) => r.correctTx(
              tx.id,
              amount: tx.amount,
              direction: tx.direction == Direction.credit ? Direction.debit : Direction.credit,
            ),
          );
          _say(context, l.gapFixed);
        },
      ),
      _ => null,
    };
    final first = direct ?? answers.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ProviderBadge(account.providerId, size: 24),
                  const SizedBox(width: 8),
                  Expanded(child: Text(accountLabel(account, lang))),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ours ? why : (out ? l.gapOut(amount) : l.gapIn(amount)),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: ours ? null : (out ? negativeOf(context) : positiveOf(context)),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l.gapBetween(longDate(gap.from, lang), longDate(gap.to, lang)),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: mutedOf(context)),
              ),
              if (!ours) ...[const SizedBox(height: 8), Text(why)],
              const SizedBox(height: 8),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                children: [
                  TextButton(onPressed: () => s.mutate((r) => r.leaveGap(gap)), child: Text(l.gapLeave)),
                  if (tx != null) TextButton(onPressed: () => openTx(context, tx.id), child: Text(l.gapSee)),
                  TextButton(
                    onPressed: () => _pick(context, direct == null ? answers.sublist(1) : answers),
                    child: Text(l.gapOther),
                  ),
                  FilledButton.tonal(onPressed: first.$2, child: Text(first.$1)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

void _fill(BuildContext context, BalanceGap gap, TxKind kind, String category, {bool own = false}) {
  final s = AppScope.read(context);
  final text = L.of(context).gapAdded;
  s.mutate((r) => r.fillGap(gap, kind: kind, categoryId: _category(s, category), ownTransfer: own));
  _say(context, text);
}

/// (label, what it does) for every answer that fits the direction, the likely one first.
List<(String, VoidCallback)> _answers(BuildContext context, BalanceGap gap) {
  final l = L.of(context);
  final cash = (l.gapCash, () => _fill(context, gap, TxKind.withdrawal, 'Cash withdrawal'));
  final own = (
    l.gapOwn,
    () => _fill(context, gap, TxKind.transfer, gap.amount < 0 ? 'Transfers out' : 'Money received', own: true),
  );
  if (gap.amount > 0) {
    final got = (l.gapGot, () => _fill(context, gap, TxKind.transfer, 'Money received'));
    final interest = (l.gapInterest, () => _fill(context, gap, TxKind.other, 'Other income'));
    return gap.cause == GapCause.ownTransfer ? [own, got, interest] : [got, interest, own];
  }
  final spent = (l.gapSpent, () => _fill(context, gap, TxKind.payment, 'Other spending'));
  final fee = (l.gapFee, () => _fill(context, gap, TxKind.other, 'Bank fees'));
  return switch (gap.cause) {
    GapCause.ownTransfer => [own, cash, spent, fee],
    GapCause.cash => [cash, spent, own, fee],
    _ => [spent, cash, own, fee],
  };
}

Future<void> _pick(BuildContext context, List<(String, VoidCallback)> answers, {String? title}) async {
  final pick = await showModalBottomSheet<VoidCallback>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
              ),
            for (final (label, act) in answers) ListTile(title: Text(label), onTap: () => Navigator.pop(ctx, act)),
            if (title != null) ListTile(title: Text(L.of(ctx).gapLeave), onTap: () => Navigator.pop(ctx)),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
  pick?.call();
}

/// The person typed a balance that differs from Kise's by [amount]: what was the difference?
Future<void> askWhatItWas(BuildContext context, Account before, double amount) async {
  if (amount.abs() < 0.5) return;
  final l = L.of(context);
  final now = DateTime.now();
  final gap = BalanceGap(
    accountId: before.id,
    amount: (amount * 100).roundToDouble() / 100,
    from: before.balanceAt ?? now,
    to: now,
    afterId: -1,
    balance: (before.balance ?? 0) + amount,
  );
  final text = money(amount.abs(), langOf(context));
  await _pick(context, _answers(context, gap), title: amount < 0 ? l.gapOut(text) : l.gapIn(text));
}
