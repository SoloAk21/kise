import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'home_screen.dart' show dueLabel;
import 'theme.dart';
import 'widgets.dart';

/// Confirmed and detected repeating payments.
class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});
  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  bool _showAll = false;
  bool _allDetected = false;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final known = {for (final r in s.recurring) r.key};
    final detected = detectRecurring(s.txs).where((r) => !known.contains(r.key)).toList();
    final active = s.recurring.where((r) => r.status == RecurringStatus.active).toList()
      ..sort((a, b) => a.nextDueFrom(now).compareTo(b.nextDueFrom(now)));
    final dismissed = s.recurring.where((r) => r.status == RecurringStatus.dismissed).toList();
    final monthly = active.fold<double>(0, (t, r) => t + r.amount * 30 / r.intervalDays);
    final shownDetected = _allDetected ? detected : detected.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.recurring)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addRecurring,
        onPressed: () => editRecurring(context),
        child: const Icon(Icons.add),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 104), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: Row(children: [
            ChoiceChip(label: Text(l.active), selected: !_showAll, onSelected: (_) => setState(() => _showAll = false)),
            const SizedBox(width: 8),
            ChoiceChip(label: Text(l.filterAll), selected: _showAll, onSelected: (_) => setState(() => _showAll = true)),
          ]),
        ),
        if (active.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.perMonth, style: theme.textTheme.titleSmall),
              Text(money(monthly, lang), style: theme.textTheme.headlineSmall),
            ]),
          ),
          SectionTitle(l.yourRecurring),
          Group(children: [
            for (final r in active) _ItemTile(item: r),
          ]),
        ] else
          EmptyState(icon: Icons.event_repeat_outlined, title: l.nothingRecurring,
              body: detected.isEmpty ? l.nothingRecurringBody : l.confirmDetected),
        if (detected.isNotEmpty) ...[
          SectionTitle(l.detectedForYou(detected.length)),
          Group(children: [
            for (final r in shownDetected)
              ListTile(
                minVerticalPadding: 12,
                title: Text(r.counterparty, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text([
                  money(r.amount, lang),
                  r.intervalDays == 7 ? l.everyWeek : l.everyMonth,
                  l.seenTimes(r.count),
                  l.matchPercent((r.confidence * 100).round()),
                ].join(' · ')),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: l.dismiss,
                    icon: const Icon(Icons.close),
                    onPressed: () => s.mutate((repo) => repo.saveRecurring(
                        name: r.counterparty, amount: r.amount, intervalDays: r.intervalDays,
                        anchor: r.lastDate, status: RecurringStatus.dismissed)),
                  ),
                  IconButton.filledTonal(
                    tooltip: l.confirm,
                    icon: const Icon(Icons.check),
                    onPressed: () => s.mutate((repo) => repo.saveRecurring(
                        name: r.counterparty, amount: r.amount, intervalDays: r.intervalDays, anchor: r.lastDate)),
                  ),
                ]),
              ),
          ]),
          if (detected.length > 3 && !_allDetected)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                    onPressed: () => setState(() => _allDetected = true),
                    child: Text(l.showMore(detected.length - 3))),
              ),
            ),
        ],
        if (_showAll && dismissed.isNotEmpty) ...[
          SectionTitle(l.dismissed),
          Group(children: [
            for (final r in dismissed)
              ListTile(
                title: Text(r.name, style: TextStyle(color: mutedOf(context))),
                subtitle: Text(money(r.amount, lang)),
                trailing: TextButton(
                  onPressed: () => s.mutate((repo) => repo.saveRecurring(
                      id: r.id, name: r.name, amount: r.amount, intervalDays: r.intervalDays, anchor: r.anchor,
                      manual: r.manual)),
                  child: Text(l.restoreItem),
                ),
              ),
          ]),
        ],
      ]),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});
  final RecurringItem item;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final now = DateTime.now();
    final due = item.nextDueFrom(now);
    final every = switch (item.intervalDays) { 7 => l.everyWeek, 365 => l.everyYear, _ => l.everyMonth };
    return ListTile(
      minVerticalPadding: 12,
      leading: Avatar(text: item.name.isEmpty ? '?' : item.name.characters.first.toUpperCase(), size: 36),
      title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('$every · ${dueLabel(l, due, now, lang)}'),
      trailing: Text(money(item.amount, lang),
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.w500, fontFeatures: const [FontFeature.tabularFigures()])),
      onTap: () => editRecurring(context, existing: item),
    );
  }
}

/// Add or edit a recurring payment.
Future<void> editRecurring(BuildContext context, {RecurringItem? existing}) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final name = TextEditingController(text: existing?.name ?? '');
  final amount = TextEditingController(text: existing?.amount.toStringAsFixed(0) ?? '');
  var interval = existing?.intervalDays ?? 30;
  var next = existing?.nextDueFrom(DateTime.now()) ?? dayStart(DateTime.now()).add(const Duration(days: 1));
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(existing == null ? l.addRecurring : existing.name),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: InputDecoration(labelText: l.name), autofocus: existing == null),
            const SizedBox(height: 8),
            TextField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.amount),
            ),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 7, label: Text(l.weekly)),
                ButtonSegment(value: 30, label: Text(l.monthly)),
                ButtonSegment(value: 365, label: Text(l.yearly)),
              ],
              selected: {interval},
              onSelectionChanged: (v) => set(() => interval = v.first),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(l.nextPayment),
              subtitle: Text(dateOnly(next, lang)),
              onTap: () async {
                final d = await showDatePicker(
                  context: ctx,
                  initialDate: next,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime(2100),
                );
                if (d != null) set(() => next = d);
              },
            ),
          ]),
        ),
        actions: [
          if (existing != null)
            TextButton(
              onPressed: () {
                s.mutate((r) => existing.manual
                    ? r.deleteRecurring(existing.id)
                    : r.saveRecurring(
                        id: existing.id, name: existing.name, amount: existing.amount,
                        intervalDays: existing.intervalDays, anchor: existing.anchor,
                        status: RecurringStatus.dismissed));
                Navigator.pop(ctx);
              },
              child: Text(existing.manual ? l.delete : l.stopTracking),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(amount.text.replaceAll(',', ''));
              if (name.text.trim().isEmpty || v == null || v <= 0) return;
              s.mutate((r) => r.saveRecurring(
                  id: existing?.id, name: name.text.trim(), amount: v, intervalDays: interval, anchor: next,
                  manual: existing?.manual ?? true));
              Navigator.pop(ctx);
            },
            child: Text(l.save),
          ),
        ],
      ),
    ),
  );
}
