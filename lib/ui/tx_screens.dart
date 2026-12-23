import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/model/models.dart';
import '../core/sms/official_links.dart';
import '../core/sms/parser.dart' show receiptUrl;
import 'payment_check_sheet.dart';
import '../core/sms/providers.dart';
import '../platform/native.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

void openTx(BuildContext context, int id) =>
    openPage(context, TxDetailScreen(id: id));

void openAddTransaction(BuildContext context, {String? prefillNote}) =>
    openPage(context, AddTxScreen(prefillNote: prefillNote));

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

  /// Fixes the amount or direction the parser was unsure about.
  Future<void> _correct(Tx t) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final ctrl = TextEditingController(text: t.amount.toStringAsFixed(2));
    var dir = t.direction;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(l.fixAmount),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SegmentedButton<Direction>(
              segments: [
                ButtonSegment(value: Direction.debit, label: Text(l.spent)),
                ButtonSegment(value: Direction.credit, label: Text(l.received)),
              ],
              selected: {dir},
              onSelectionChanged: (v) => set(() => dir = v.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l.amount),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.save)),
          ],
        ),
      ),
    );
    final v = double.tryParse(ctrl.text.replaceAll(',', '').trim());
    ctrl.dispose();
    if (ok != true || v == null || v <= 0 || !mounted) return;
    s.mutate((r) => r.correctTx(t.id, amount: v, direction: dir));
  }

  /// Files part of a payment under other categories (shopping that was half food, half home).
  Future<void> _splitCategories(Tx t) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    final parts = [...t.splits];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        final used = parts.fold(0.0, (a, p) => a + p.$2);
        final rest = t.amount - used;
        String name(int? id) => s.category(id)?.label(lang) ?? l.noCategory;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: ListView(shrinkWrap: true, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text(l.splitCategories, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l.splitCategoriesBody, style: TextStyle(color: mutedOf(ctx))),
            ),
            for (var i = 0; i < parts.length; i++)
              ListTile(
                title: Text(name(parts[i].$1)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(money(parts[i].$2, lang)),
                  IconButton(
                    tooltip: l.removeSender,
                    icon: const Icon(Icons.close),
                    onPressed: () => set(() => parts.removeAt(i)),
                  ),
                ]),
              ),
            ListTile(
              title: Text(name(t.categoryId)),
              subtitle: Text(l.splitRest),
              trailing: Text(money(rest + t.fee + t.vat, lang)),
            ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l.splitAddPart),
              enabled: rest > 0.004,
              onTap: () async {
                final c = await pickCategory(ctx, income: false, allowNone: false);
                if (c == null || !ctx.mounted) return;
                final ctrl = TextEditingController();
                final v = await showDialog<double>(
                  context: ctx,
                  builder: (d) => AlertDialog(
                    title: Text(name(c)),
                    content: TextField(
                      controller: ctrl,
                      autofocus: true,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l.amount, helperText: l.splitUpTo(money(rest, lang))),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
                      FilledButton(
                        onPressed: () => Navigator.pop(d, double.tryParse(ctrl.text.replaceAll(',', '').trim())),
                        child: Text(l.save),
                      ),
                    ],
                  ),
                );
                ctrl.dispose();
                if (v == null || v <= 0) return;
                set(() => parts.add((c, v > rest ? rest : (v * 100).roundToDouble() / 100)));
              },
            ),
            const SizedBox(height: 16),
          ]),
        );
      }),
    );
    if (!mounted) return;
    s.mutate((r) => r.updateTx(t.copyWith(splits: parts)));
  }

  /// Splits a bill equally with friends: each friend's share becomes money they owe (People).
  Future<void> _splitBill(Tx t) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    final names = TextEditingController();
    var includeMe = true;
    final people = await showDialog<List<String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, set) {
        final list = names.text.split(RegExp(r'[,\n]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        final parts = list.length + (includeMe ? 1 : 0);
        final share = parts == 0 ? 0.0 : (t.amount / parts * 100).roundToDouble() / 100;
        return AlertDialog(
          title: Text(l.splitBill),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: names,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.splitNames, helperText: l.splitNamesHint),
              onChanged: (_) => set(() {}),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: includeMe,
              title: Text(l.splitIncludeMe),
              onChanged: (v) => set(() => includeMe = v ?? true),
            ),
            if (list.isNotEmpty) Text(l.splitEach(money(share, lang))),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: list.isEmpty ? null : () => Navigator.pop(ctx, list), child: Text(l.save)),
          ],
        );
      }),
    );
    names.dispose();
    if (people == null || people.isEmpty || !mounted) return;
    final share = (t.amount / (people.length + (includeMe ? 1 : 0)) * 100).roundToDouble() / 100;
    final what = [t.counterparty ?? providerName(t.providerId, lang), shortDate(t.occurredAt, lang)].join(' · ');
    s.mutate((r) {
      for (final p in people) {
        r.saveLoan(person: p, side: LoanSide.lent, amount: share, started: t.occurredAt, note: what);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.splitDone(people.length, money(share, lang)))));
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

  /// A bank's own receipt page opens at once; any other link only after a warning, because a
  /// message's sender name can be faked.
  Future<void> _openReceipt(String url) async {
    if (!isOfficialLink(url)) {
      final l = L.of(context);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.linkUnknown),
          content: Text(l.linkUnknownBody(Uri.tryParse(url)?.host ?? url)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.linkOpen)),
            FilledButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          ],
        ),
      );
      if (ok != true) return;
    }
    await Native.openReceipt(url);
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
    final receipt = t.raw == null ? null : receiptUrl(t.raw!);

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
          onPressed: () {
            // Deleting is undoable: the transaction sits in the trash for 30 days.
            final messenger = ScaffoldMessenger.of(context);
            Navigator.pop(context);
            s.mutate((r) => r.deleteTx(t.id));
            messenger.showSnackBar(SnackBar(
              content: Text(l.movedToTrash),
              persist: false, // Goes away by itself; the trash keeps it 30 days anyway.
              duration: const Duration(seconds: 6),
              action: SnackBarAction(label: l.undo, onPressed: () => s.mutate((r) => r.restoreTx(t.id))),
            ));
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: [
        Row(children: [
          ProviderBadge(t.providerId, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.counterparty ?? providerName(t.providerId, langOf(context)), style: theme.textTheme.titleLarge),
              Text(longDate(t.occurredAt, lang)),
            ]),
          ),
        ]),
        const SizedBox(height: 20),
        FitLine(Text(money(credit ? t.amount : -t.amount, lang, signed: true),
            maxLines: 1,
            style: theme.textTheme.displaySmall?.copyWith(color: credit ? positiveOf(context) : negativeOf(context)))),
        const SizedBox(height: 12),
        if (t.needsReview) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.fact_check_outlined, color: negativeOf(context)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.notSure, style: theme.textTheme.titleMedium)),
                ]),
                const SizedBox(height: 6),
                Text(l.notSureBody),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(onPressed: () => _correct(t), child: Text(l.fixAmount)),
                  FilledButton.tonal(
                    onPressed: () => s.mutate((r) => r.markReviewed(t.id)),
                    child: Text(l.looksRight),
                  ),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        if (acct != null) row(l.account, accountLabel(acct, lang)),
        if (t.fee > 0) row(l.serviceCharge, money(t.fee, lang)),
        if (t.vat > 0) row(l.vat, money(t.vat, lang)),
        if (t.balanceAfter != null) row(l.balanceAfter, money(t.balanceAfter!, lang)),
        if (t.reference != null) row(l.reference, t.reference!),
        if (receipt != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(l.openReceipt(Uri.tryParse(receipt)?.host ?? '')),
              onPressed: () => _openReceipt(receipt),
            ),
          ),
        if (credit && t.raw != null) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.verified_outlined),
              title: Text(l.payCheck),
              subtitle: Text(l.payCheckHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showPaymentCheck(context, t),
            ),
          ),
        ],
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
        if (!credit) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.pie_chart_outline),
              title: Text(l.splitCategories),
              subtitle: Text(t.splits.isEmpty
                  ? l.splitCategoriesHint
                  : t.categoryParts
                      .map((p) => '${s.category(p.$1)?.label(lang) ?? l.noCategory} ${money(p.$2, lang)}')
                      .join(' · ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _splitCategories(t),
            ),
          ),
        ],
        if (!credit) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.call_split),
              title: Text(l.splitBill),
              subtitle: Text(l.splitBillBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _splitBill(t),
            ),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l.note),
          maxLines: null,
          onChanged: (v) => s.repo.updateTx(t.copyWith(note: v)),
          onEditingComplete: s.reload,
        ),
        if (t.apart)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(switch (t.whose) {
              Whose.business => l.apartBusiness,
              Whose.joint => l.apartJoint,
              _ => l.apartOther,
            }),
          ),
        SwitchTile(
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
          decoration: InputDecoration(labelText: l.amount, suffixText: currencyWord(lang)),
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
