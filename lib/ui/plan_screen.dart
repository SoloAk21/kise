import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/analytics/analytics.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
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
    final status = budgetStatus(s.txs, s.budgets, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: Text(l.plan)),
      body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        SectionTitle(l.budgets, action: TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addBudget),
          onPressed: () => _editBudget(context),
        )),
        if (status.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.budgetsEmpty))
        else
          for (final b in status)
            Builder(builder: (context) {
              final cat = s.category(b.budget.categoryId);
              return ListTile(
                onTap: () => _editBudget(context, existing: b.budget),
                leading: cat == null ? null : Avatar(icon: categoryIcon(cat.icon), size: 36),
                title: Row(children: [
                  Expanded(child: Text(cat?.label(lang) ?? '?')),
                  Text(money(b.spent, lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Meter(b.ratio),
                    const SizedBox(height: 4),
                    Text(
                      b.over
                          ? l.overBy(money(-b.left, lang))
                          : l.leftOf(money(b.left, lang), money(b.budget.monthlyLimit, lang)),
                      style: TextStyle(color: b.over ? Kc.negative : null),
                    ),
                  ]),
                ),
              );
            }),
        const SizedBox(height: 8),
        SectionTitle(l.goals, action: TextButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.addGoal),
          onPressed: () => _editGoal(context),
        )),
        if (s.goals.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.goalsEmpty))
        else
          for (final g in s.goals)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _editGoal(context, existing: g),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(g.name, style: theme.textTheme.titleMedium)),
                        Text('${(g.progress * 100).round()}%', style: theme.textTheme.titleMedium),
                      ]),
                      const SizedBox(height: 10),
                      Meter(g.progress),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: Text('${money(g.saved, lang)} / ${money(g.target, lang)}')),
                        if (g.deadline != null) Text(shortDate(g.deadline!, lang)),
                      ]),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          icon: const Icon(Icons.add),
                          label: Text(l.addMoney),
                          onPressed: () => _addToGoal(context, g),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
      ]),
    );
  }

  Future<void> _editBudget(BuildContext context, {Budget? existing}) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    int? cat = existing?.categoryId;
    final limit = TextEditingController(text: existing?.monthlyLimit.toStringAsFixed(0) ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.addBudget),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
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
          ]),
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
                s.mutate((r) => r.setBudget(cat!, v));
                Navigator.pop(ctx);
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editGoal(BuildContext context, {Goal? existing}) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    final name = TextEditingController(text: existing?.name ?? '');
    final target = TextEditingController(text: existing?.target.toStringAsFixed(0) ?? '');
    final saved = TextEditingController(text: existing?.saved.toStringAsFixed(0) ?? '');
    DateTime? deadline = existing?.deadline;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(existing == null ? l.addGoal : existing.name),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: InputDecoration(labelText: l.goalName)),
              const SizedBox(height: 8),
              TextField(
                controller: target,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [_amountFormatter],
                decoration: InputDecoration(labelText: l.target),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: saved,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [_amountFormatter],
                decoration: InputDecoration(labelText: l.savedSoFar),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text(deadline == null ? l.deadlineOptional : shortDate(deadline!, lang)),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: deadline ?? DateTime.now().add(const Duration(days: 90)),
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime(2100),
                  );
                  if (d != null) set(() => deadline = d);
                },
              ),
            ]),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  s.mutate((r) => r.deleteGoal(existing.id));
                  Navigator.pop(ctx);
                },
                child: Text(l.delete),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(
              onPressed: () {
                final t = _parse(target.text);
                if (name.text.trim().isEmpty || t == null || t <= 0) return;
                s.mutate((r) => r.saveGoal(
                    id: existing?.id, name: name.text.trim(), target: t, saved: _parse(saved.text) ?? 0, deadline: deadline));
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
