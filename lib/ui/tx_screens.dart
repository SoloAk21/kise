import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

void openTx(BuildContext context, int id) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => TxDetailScreen(id: id)));

void openAddTransaction(BuildContext context, {String? prefillNote}) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => AddTxScreen(prefillNote: prefillNote)));

/// Bottom sheet listing categories; returns the chosen id, or -1 for "none".
Future<int?> pickCategory(BuildContext context, {bool? income, bool allowNone = true}) {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final cats = s.categories.where((c) => income == null || c.isIncome == income).toList();
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      builder: (ctx, controller) => ListView(controller: controller, children: [
        if (allowNone)
          ListTile(leading: const Icon(Icons.block), title: Text(l.noCategory), onTap: () => Navigator.pop(ctx, -1)),
        for (final c in cats)
          ListTile(
            leading: Icon(categoryIcon(c.icon)),
            title: Text(c.label(lang)),
            onTap: () => Navigator.pop(ctx, c.id),
          ),
      ]),
    ),
  );
}

class TxDetailScreen extends StatefulWidget {
  const TxDetailScreen({super.key, required this.id});
  final int id;
  @override
  State<TxDetailScreen> createState() => _TxDetailScreenState();
}

class _TxDetailScreenState extends State<TxDetailScreen> {
  late final TextEditingController _note;
  bool _showRaw = false;

  @override
  void initState() {
    super.initState();
    _note = TextEditingController(text: AppScope.read(context).repo.transaction(widget.id)?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _changeCategory(Tx t) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final picked = await pickCategory(context, income: t.direction == Direction.credit);
    if (picked == null || !mounted) return;
    final catId = picked == -1 ? null : picked;
    s.mutate((r) => r.updateTx(t.copyWith(categoryId: catId, clearCategory: catId == null)));
    final name = t.counterparty;
    if (catId == null || name == null || name.isEmpty || !mounted) return;
    final always = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.alwaysUseCategory(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.onlyThisOne)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.always)),
        ],
      ),
    );
    if (always == true && mounted) {
      var n = 0;
      s.mutate((r) {
        r.addRule(name, catId);
        n = r.recategorize(name, catId);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.updatedSimilar(n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final t = s.isOpen ? s.repo.transaction(widget.id) : null;
    if (t == null) return const Scaffold();
    final cat = s.category(t.categoryId);
    final acct = s.account(t.accountId);
    final credit = t.direction == Direction.credit;

    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 130, child: Text(k, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline))),
            Expanded(child: SelectableText(v)),
          ]),
        );

    return Scaffold(
      appBar: AppBar(actions: [
        IconButton(
          tooltip: l.delete,
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            final ok = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                content: Text(l.deleteConfirm),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                  FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.delete)),
                ],
              ),
            );
            if (ok == true && context.mounted) {
              Navigator.pop(context);
              s.mutate((r) => r.deleteTx(t.id));
            }
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: [
        Row(children: [
          ProviderBadge(t.providerId, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.counterparty ?? (providerById(t.providerId)?.name ?? ''), style: theme.textTheme.titleLarge),
              Text(longDate(t.occurredAt, lang)),
            ]),
          ),
        ]),
        const SizedBox(height: 20),
        Text(money(credit ? t.amount : -t.amount, lang, signed: true),
            style: theme.textTheme.displaySmall?.copyWith(color: credit ? positiveOf(context) : null)),
        const SizedBox(height: 12),
        const SizedBox(height: 12),
        if (acct != null) row(l.account, accountLabel(acct, lang)),
        if (t.fee > 0) row(l.serviceCharge, money(t.fee, lang)),
        if (t.vat > 0) row(l.vat, money(t.vat, lang)),
        if (t.balanceAfter != null) row(l.balanceAfter, money(t.balanceAfter!, lang)),
        if (t.reference != null) row(l.reference, t.reference!),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: cat == null ? const Icon(Icons.label_outline) : Icon(categoryIcon(cat.icon)),
            title: Text(l.category),
            subtitle: Text(cat?.label(lang) ?? l.noCategory),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _changeCategory(t),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l.note),
          maxLines: null,
          onChanged: (v) => s.repo.updateTx(t.copyWith(note: v)),
          onEditingComplete: s.reload,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: t.excluded,
          title: Text(l.excludeFromTotals),
          subtitle: Text(l.excludeHint),
          onChanged: (v) => s.mutate((r) => r.updateTx(t.copyWith(excluded: v))),
        ),
        if (t.raw != null) ...[
          TextButton.icon(
            icon: Icon(_showRaw ? Icons.expand_less : Icons.expand_more),
            label: Text(l.originalMessage),
            onPressed: () => setState(() => _showRaw = !_showRaw),
          ),
          if (_showRaw)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
              ),
              child: SelectableText(t.raw!, style: theme.textTheme.bodySmall),
            ),
        ],
      ]),
    );
  }
}

class AddTxScreen extends StatefulWidget {
  const AddTxScreen({super.key, this.prefillNote});
  final String? prefillNote;
  @override
  State<AddTxScreen> createState() => _AddTxScreenState();
}

class _AddTxScreenState extends State<AddTxScreen> {
  final _amount = TextEditingController();
  final _payee = TextEditingController();
  late final TextEditingController _note = TextEditingController(text: widget.prefillNote);
  Direction _dir = Direction.debit;
  int? _cat;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _payee.dispose();
    _note.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_amount.text.replaceAll(',', ''));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final cat = s.category(_cat);
    return Scaffold(
      appBar: AppBar(title: Text(l.addTransaction)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        SegmentedButton<Direction>(
          segments: [
            ButtonSegment(value: Direction.debit, label: Text(l.spent), icon: const Icon(Icons.north_east)),
            ButtonSegment(value: Direction.credit, label: Text(l.received), icon: const Icon(Icons.south_west)),
          ],
          selected: {_dir},
          onSelectionChanged: (v) => setState(() {
            _dir = v.first;
            _cat = null;
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          decoration: InputDecoration(labelText: l.amount, suffixText: lang == 'am' ? 'ብር' : 'ETB'),
          style: Theme.of(context).textTheme.headlineSmall,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(controller: _payee, decoration: InputDecoration(labelText: l.payee)),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: cat == null ? const Icon(Icons.label_outline) : Icon(categoryIcon(cat.icon)),
            title: Text(cat?.label(lang) ?? l.category),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final c = await pickCategory(context, income: _dir == Direction.credit);
              if (c != null) setState(() => _cat = c == -1 ? null : c);
            },
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event),
            title: Text(l.date),
            subtitle: Text(shortDate(_date, lang)),
            onTap: () async {
              final d = await showDatePicker(
                  context: context, initialDate: _date, firstDate: DateTime(2015), lastDate: DateTime.now());
              if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
            },
          ),
        ),
        const SizedBox(height: 12),
        TextField(controller: _note, decoration: InputDecoration(labelText: l.note), maxLines: null),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: (_value ?? 0) <= 0
              ? null
              : () {
                  s.mutate((r) => r.addManual(
                        direction: _dir,
                        amount: _value!,
                        at: _date,
                        categoryId: _cat,
                        counterparty: _payee.text.trim().isEmpty ? null : _payee.text.trim(),
                        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                      ));
                  Navigator.pop(context);
                },
          child: Text(l.save),
        ),
      ]),
    );
  }
}
