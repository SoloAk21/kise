import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'loans_groups.dart';
import 'recurring_screen.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

final _amountFormatter = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));
double? _parse(String s) => double.tryParse(s.replaceAll(',', ''));

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final status = budgetStatus(s.txs, s.budgets, now);
    final monthSpent = thisMonth(s.txs, now).expense;
    final balances = s.balances;
    final avgSpend = averageMonthlySpend(s.txs, now);
    final cap = s.spendingCap;

    final ratios = [for (final b in status) b.ratio, if (cap != null && cap > 0) monthSpent / cap];
    final achieved = s.goals.where((g) => g.progressWith(balances) >= 1).length;
    final nearLimit = ratios.where((r) => r >= 0.8).length;
    final onTrack = ratios.where((r) => r < 0.8).length + s.goals.length - achieved;
    final hasEmergency = s.goals.any((g) => g.kind == GoalKind.balance);

    return Scaffold(
      appBar: AppBar(title: Text(l.plan)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Wrap(
              spacing: 18,
              runSpacing: 6,
              children: [
                _Stat(
                  icon: Icons.warning_amber_rounded,
                  text: l.nearLimitCount(nearLimit),
                  color: nearLimit > 0 ? warningOf(context) : null,
                ),
                _Stat(icon: Icons.track_changes, text: l.onTrackCount(onTrack)),
                _Stat(
                  icon: Icons.flag_outlined,
                  text: l.achievedCount(achieved),
                  color: achieved > 0 ? positiveOf(context) : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_repeat_outlined),
                  title: Text(l.recurring),
                  subtitle: Text(l.recurringCount(s.recurring.where((r) => r.status == RecurringStatus.active).length)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => openPage(context, const RecurringScreen()),
                ),
              ],
            ),
          ),
          SectionTitle(l.spendingCap),
          if (cap == null)
            _Suggestion(
              icon: Icons.speed,
              title: l.capSuggestionTitle,
              body: avgSpend > 0 ? l.capSuggestionBody(money(avgSpend, lang)) : l.capSuggestionNoData,
              onTap: () => _editCap(context, avgSpend),
            )
          else
            _CapCard(cap: cap, spent: monthSpent, onTap: () => _editCap(context, avgSpend)),
          SectionTitle(
            l.budgets,
            action: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l.addBudget),
              onPressed: () => _editBudget(context),
            ),
          ),
          if (status.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.budgetsEmpty))
          else
            for (final b in status)
              Builder(
                builder: (context) {
                  final cat = s.category(b.budget.categoryId);
                  return ListTile(
                    onTap: () => _editBudget(context, existing: b.budget),
                    leading: cat == null ? null : Avatar(icon: categoryIcon(cat.icon), size: 36),
                    title: Row(
                      children: [
                        Expanded(child: Text(cat?.label(lang) ?? '?')),
                        Text(money(b.spent, lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Meter(b.ratio),
                          const SizedBox(height: 4),
                          Text(
                            b.over
                                ? l.overBy(money(-b.left, lang))
                                : l.leftOf(money(b.left, lang), money(b.limit, lang)),
                            style: TextStyle(color: b.over ? Kc.negative : null),
                          ),
                          if (b.carried > 0)
                            Text(
                              l.carriedOver(money(b.carried, lang)),
                              style: theme.textTheme.bodySmall?.copyWith(color: positiveOf(context)),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          const SizedBox(height: 8),
          SectionTitle(
            l.goals,
            action: TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l.addGoal),
              onPressed: () => openGoalEditor(context),
            ),
          ),
          if (!hasEmergency && avgSpend > 0 && s.accounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Suggestion(
                icon: Icons.volunteer_activism_outlined,
                title: l.emergencyFund,
                body: l.emergencySuggestion(money(avgSpend * 3, lang)),
                onTap: () => openGoalEditor(
                  context,
                  preset: Goal(
                    id: 0,
                    name: l.emergencyFund,
                    target: (avgSpend * 3 / 1000).ceil() * 1000,
                    kind: GoalKind.balance,
                    accountIds: [for (final a in s.accounts) a.id],
                  ),
                ),
              ),
            ),
          if (s.goals.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.goalsEmpty))
          else
            for (final g in s.goals)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => openGoalEditor(context, existing: g),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Builder(
                        builder: (context) {
                          final cur = g.current(balances);
                          final p = g.progressWith(balances);
                          final names = [
                            for (final id in g.accountIds)
                              if (s.account(id) != null) accountLabel(s.account(id)!, lang),
                          ];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(g.name, style: theme.textTheme.titleMedium)),
                                  Text('${(p * 100).floor()}%', style: theme.textTheme.titleMedium),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p >= 1 ? l.goalReached : l.toGo(money(g.target - cur, lang)),
                                style: theme.textTheme.bodySmall?.copyWith(color: p >= 1 ? positiveOf(context) : null),
                              ),
                              const SizedBox(height: 10),
                              Meter(p),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(child: Text('${money(cur, lang)} / ${money(g.target, lang)}')),
                                  if (g.deadline != null) Text(shortDate(g.deadline!, lang)),
                                ],
                              ),
                              if (g.kind == GoalKind.balance)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${l.balanceOf} ${names.isEmpty ? '—' : names.join(', ')}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                )
                              else
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    icon: const Icon(Icons.add),
                                    label: Text(l.addMoney),
                                    onPressed: () => _addToGoal(context, g),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
          ...loansAndGroupsSections(context),
        ],
      ),
    );
  }

  Future<void> _editCap(BuildContext context, double avg) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    final suggested = avg > 0 ? (avg * 0.9 / 1000).round() * 1000.0 : 0.0;
    final c = TextEditingController(
      text: (s.spendingCap ?? (suggested > 0 ? suggested : null))?.toStringAsFixed(0) ?? '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.spendingCap),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.capExplain),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [_amountFormatter],
              decoration: InputDecoration(labelText: l.monthlyCap),
            ),
            if (avg > 0) ...[
              const SizedBox(height: 8),
              Text(l.yourAverage(money(avg, lang)), style: Theme.of(ctx).textTheme.bodySmall),
            ],
          ],
        ),
        actions: [
          if (s.spendingCap != null) TextButton(onPressed: () => Navigator.pop(ctx, -1), child: Text(l.delete)),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, _parse(c.text)), child: Text(l.save)),
        ],
      ),
    );
    if (result == null) return;
    s.setSpendingCap(result <= 0 ? null : result);
  }

  Future<void> _editBudget(BuildContext context, {Budget? existing}) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    int? cat = existing?.categoryId;
    var rollover = existing?.rollover ?? false;
    final limit = TextEditingController(text: existing?.monthlyLimit.toStringAsFixed(0) ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.addBudget),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.category(cat)?.label(lang) ?? l.category),
                trailing: const Icon(Icons.chevron_right),
                onTap: existing != null
                    ? null
                    : () async {
                        final c = await pickCategory(ctx, income: false, allowNone: false);
                        if (c != null && c != -1) set(() => cat = c);
                      },
              ),
              TextField(
                controller: limit,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [_amountFormatter],
                decoration: InputDecoration(labelText: l.limit),
              ),
              SwitchTile(
                contentPadding: EdgeInsets.zero,
                value: rollover,
                onChanged: (v) => set(() => rollover = v),
                title: Text(l.rollover),
              ),
            ],
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  s.mutate((r) => r.deleteBudget(existing.id));
                  Navigator.pop(ctx);
                },
                child: Text(l.delete),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(
              onPressed: () {
                final v = _parse(limit.text);
                if (cat == null || v == null || v <= 0) return;
                s.mutate((r) => r.setBudget(cat!, v, rollover: rollover));
                Navigator.pop(ctx);
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToGoal(BuildContext context, Goal g) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final c = TextEditingController();
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.addMoney),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [_amountFormatter],
          decoration: InputDecoration(labelText: l.amount),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, _parse(c.text)), child: Text(l.save)),
        ],
      ),
    );
    if (v == null || v <= 0) return;
    s.mutate((r) => r.saveGoal(id: g.id, name: g.name, target: g.target, saved: g.saved + v, deadline: g.deadline));
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = color ?? mutedOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: c),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: c)),
      ],
    );
  }
}

class _Suggestion extends StatelessWidget {
  const _Suggestion({required this.icon, required this.title, required this.body, required this.onTap});
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Group(
    children: [
      ListTile(
        minVerticalPadding: 14,
        leading: Avatar(icon: icon, size: 40),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(body),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    ],
  );
}

class _CapCard extends StatelessWidget {
  const _CapCard({required this.cap, required this.spent, required this.onTap});
  final double cap;
  final double spent;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final left = cap - spent;
    final over = left < 0;
    final resets = nextMonth(now);
    final days = daysLeftInMonth(now);
    return Group(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  over ? l.overBy(money(-left, lang)) : l.leftThisMonth(money(left, lang)),
                  style: theme.textTheme.titleLarge?.copyWith(color: over ? Kc.negative : positiveOf(context)),
                ),
                const SizedBox(height: 10),
                Meter(cap <= 0 ? 0 : spent / cap),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text('${money(spent, lang)} / ${money(cap, lang)}', style: theme.textTheme.bodySmall),
                    ),
                    Text(l.resetsIn(shortDate(resets, lang), days), style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-page editor for a goal: a manual savings goal, or one that follows wallet balances.
Future<void> openGoalEditor(BuildContext context, {Goal? existing, Goal? preset}) =>
    openPage(context, GoalEditor(existing: existing, preset: preset));

class GoalEditor extends StatefulWidget {
  const GoalEditor({super.key, this.existing, this.preset});
  final Goal? existing;
  final Goal? preset;
  @override
  State<GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<GoalEditor> {
  late final TextEditingController _name, _target, _saved;
  late GoalKind _kind;
  late Set<int> _accounts;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    final g = widget.existing ?? widget.preset;
    _name = TextEditingController(text: g?.name ?? '');
    _target = TextEditingController(text: g == null ? '' : g.target.toStringAsFixed(0));
    _saved = TextEditingController(text: g == null || g.saved == 0 ? '' : g.saved.toStringAsFixed(0));
    _kind = g?.kind ?? GoalKind.manual;
    _accounts = {...?g?.accountIds};
    _deadline = g?.deadline;
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    if (!s.isOpen) return const Scaffold();
    final existing = widget.existing;
    final balances = s.balances;
    final current = _kind == GoalKind.balance
        ? _accounts.fold<double>(0, (t, id) => t + (balances[id] ?? 0))
        : (_parse(_saved.text) ?? 0);
    final target = _parse(_target.text) ?? 0;
    final avg = averageMonthlySpend(s.txs, DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? l.addGoal : l.editGoal),
        actions: [
          if (existing != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                s.mutate((r) => r.deleteGoal(existing.id));
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.goalName),
          ),
          const SizedBox(height: 16),
          SegmentedButton<GoalKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: GoalKind.manual, label: Text(l.goalManual)),
              ButtonSegment(value: GoalKind.balance, label: Text(l.goalBalance)),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
          const SizedBox(height: 6),
          Text(_kind == GoalKind.manual ? l.goalManualBody : l.goalBalanceBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_amountFormatter],
            decoration: InputDecoration(labelText: l.target),
            onChanged: (_) => setState(() {}),
          ),
          if (avg > 0 && target > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.monthsOfExpenses((target / avg).toStringAsFixed(1)), style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 12),
          if (_kind == GoalKind.manual)
            TextField(
              controller: _saved,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [_amountFormatter],
              decoration: InputDecoration(labelText: l.savedSoFar),
              onChanged: (_) => setState(() {}),
            )
          else ...[
            Text(l.savingsWallets, style: theme.textTheme.titleSmall),
            for (final a in s.accounts)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _accounts.contains(a.id),
                onChanged: (v) => setState(() => v == true ? _accounts.add(a.id) : _accounts.remove(a.id)),
                title: Text(accountLabel(a, lang)),
                subtitle: Text(a.balance == null ? '—' : money(a.balance!, lang)),
              ),
          ],
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(_deadline == null ? l.deadlineOptional : dateOnly(_deadline!, lang)),
            trailing: _deadline == null
                ? null
                : IconButton(
                    tooltip: l.a11yClear,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _deadline = null),
                  ),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _deadline ?? DateTime.now().add(const Duration(days: 90)),
                firstDate: DateTime.now().subtract(const Duration(days: 1)),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => _deadline = d);
            },
          ),
          const SizedBox(height: 16),
          Meter(target <= 0 ? 0 : (current / target).clamp(0, 1).toDouble()),
          const SizedBox(height: 6),
          Text('${money(current, lang)} / ${money(target, lang)}', style: theme.textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () {
              final t = _parse(_target.text);
              if (_name.text.trim().isEmpty || t == null || t <= 0) return;
              if (_kind == GoalKind.balance && _accounts.isEmpty) return;
              s.mutate(
                (r) => r.saveGoal(
                  id: existing?.id,
                  name: _name.text.trim(),
                  target: t,
                  saved: _kind == GoalKind.manual ? (_parse(_saved.text) ?? 0) : 0,
                  deadline: _deadline,
                  kind: _kind,
                  accountIds: _accounts.toList()..sort(),
                ),
              );
              Navigator.pop(context);
            },
            child: Text(existing == null ? l.createGoal : l.save),
          ),
        ),
      ),
    );
  }
}
