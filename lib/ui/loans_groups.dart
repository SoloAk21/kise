import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

final _amountFormatter = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));
double? _parse(String s) => double.tryParse(s.replaceAll(',', ''));

/// Plan sections for Equb / Idir groups and money lent or borrowed.
List<Widget> loansAndGroupsSections(BuildContext context) {
  final s = AppScope.of(context);
  final l = L.of(context);
  final lang = langOf(context);
  final theme = Theme.of(context);
  final now = DateTime.now();
  final owedToMe = s.loans.where((x) => x.side == LoanSide.lent).fold<double>(0, (t, x) => t + x.left);
  final iOwe = s.loans.where((x) => x.side == LoanSide.borrowed).fold<double>(0, (t, x) => t + x.left);

  return [
    SectionTitle(
      l.equbIdir,
      action: TextButton.icon(
        icon: const Icon(Icons.add),
        label: Text(l.addGroup),
        onPressed: () => openPage(context, const CircleEditor()),
      ),
    ),
    if (s.circles.isEmpty)
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.groupsEmpty))
    else
      Group(
        children: [
          for (final c in s.circles)
            ListTile(
              onTap: () => openPage(context, CircleEditor(existing: c)),
              leading: Avatar(
                icon: c.kind == CircleKind.equb ? Icons.groups_outlined : Icons.diversity_3_outlined,
                size: 40,
              ),
              title: Text(c.name),
              subtitle: Text(
                [
                  '${c.kind == CircleKind.equb ? l.equb : l.idir} · ${money(c.amount, lang)} '
                      '${c.intervalDays == 7 ? l.everyWeek : l.everyMonth}',
                  l.nextPaymentOn(shortDate(c.nextDue, lang)),
                  if (c.kind == CircleKind.equb && c.myTurn != null && !c.received)
                    l.potOn(money(c.pot, lang), shortDate(c.myTurn!, lang)),
                ].join('\n'),
              ),
              isThreeLine: c.kind == CircleKind.equb && c.myTurn != null && !c.received,
              trailing: IconButton(
                tooltip: l.paidThisRound,
                icon: const Icon(Icons.check_circle_outline),
                onPressed: () => s.mutate(
                  (r) => r.saveCircle(
                    id: c.id,
                    name: c.name,
                    kind: c.kind,
                    amount: c.amount,
                    intervalDays: c.intervalDays,
                    anchor: c.anchor,
                    members: c.members,
                    myTurn: c.myTurn,
                    paid: c.paid + 1,
                    received: c.received,
                  ),
                ),
              ),
            ),
        ],
      ),
    SectionTitle(
      l.loans,
      action: TextButton.icon(
        icon: const Icon(Icons.add),
        label: Text(l.addLoan),
        onPressed: () => openPage(context, const LoanEditor()),
      ),
    ),
    if (s.loans.isEmpty)
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.loansEmpty))
    else ...[
      if (owedToMe > 0 || iOwe > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Wrap(
            spacing: 18,
            children: [
              if (owedToMe > 0)
                Text(
                  l.owedToYou(money(owedToMe, lang)),
                  style: theme.textTheme.labelLarge?.copyWith(color: positiveOf(context)),
                ),
              if (iOwe > 0) Text(l.youOwe(money(iOwe, lang)), style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      Group(
        children: [
          for (final x in s.loans)
            ListTile(
              onTap: () => openPage(context, LoanEditor(existing: x)),
              leading: Avatar(text: initialsOf(x.person), size: 40),
              title: Text(x.person),
              subtitle: Text(
                x.settled
                    ? l.settled
                    : x.overdue(now)
                    ? '${l.overdue} · ${shortDate(x.due!, lang)}'
                    : x.due == null
                    ? shortDate(x.started, lang)
                    : l.dueOn(shortDate(x.due!, lang)),
                style: TextStyle(color: x.overdue(now) ? Kc.negative : null),
              ),
              trailing: Text(
                '${x.side == LoanSide.lent ? '+' : '−'}${money(x.left, lang)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: x.settled
                      ? mutedOf(context)
                      : x.side == LoanSide.lent
                      ? positiveOf(context)
                      : null,
                ),
              ),
            ),
        ],
      ),
    ],
  ];
}

Future<DateTime?> _pickDate(BuildContext context, DateTime? initial) => showDatePicker(
  context: context,
  initialDate: initial ?? DateTime.now(),
  firstDate: DateTime(2000),
  lastDate: DateTime(2100),
);

class CircleEditor extends StatefulWidget {
  const CircleEditor({super.key, this.existing});
  final Circle? existing;
  @override
  State<CircleEditor> createState() => _CircleEditorState();
}

class _CircleEditorState extends State<CircleEditor> {
  late final TextEditingController _name, _amount, _members, _paid;
  late CircleKind _kind;
  late int _interval;
  late DateTime _anchor;
  DateTime? _myTurn;
  late bool _received;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _name = TextEditingController(text: c?.name ?? '');
    _amount = TextEditingController(text: c == null ? '' : c.amount.toStringAsFixed(0));
    _members = TextEditingController(text: '${c?.members ?? 10}');
    _paid = TextEditingController(text: '${c?.paid ?? 0}');
    _kind = c?.kind ?? CircleKind.equb;
    _interval = c?.intervalDays ?? 30;
    _anchor = c?.anchor ?? dayStart(DateTime.now());
    _myTurn = c?.myTurn;
    _received = c?.received ?? false;
  }

  @override
  void dispose() {
    for (final c in [_name, _amount, _members, _paid]) {
      c.dispose();
    }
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
    final amount = _parse(_amount.text) ?? 0;
    final members = int.tryParse(_members.text) ?? 1;
    final paid = int.tryParse(_paid.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? l.addGroup : l.editGroup),
        actions: [
          if (existing != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                s.mutate((r) => r.deleteCircle(existing.id));
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          SegmentedButton<CircleKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: CircleKind.equb, label: Text(l.equb)),
              ButtonSegment(value: CircleKind.idir, label: Text(l.idir)),
            ],
            selected: {_kind},
            onSelectionChanged: (v) => setState(() => _kind = v.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.name),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_amountFormatter],
            decoration: InputDecoration(labelText: l.eachPayment),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 7, label: Text(l.weekly)),
              ButtonSegment(value: 30, label: Text(l.monthly)),
            ],
            selected: {_interval},
            onSelectionChanged: (v) => setState(() => _interval = v.first),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(l.firstPayment),
            trailing: Text(dateOnly(_anchor, lang)),
            onTap: () async {
              final d = await _pickDate(context, _anchor);
              if (d != null) setState(() => _anchor = d);
            },
          ),
          if (_kind == CircleKind.equb) ...[
            TextField(
              controller: _members,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l.members),
              onChanged: (_) => setState(() {}),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.savings_outlined),
              title: Text(_myTurn == null ? l.myTurnOptional : dateOnly(_myTurn!, lang)),
              subtitle: amount > 0 && members > 0 ? Text('${l.total} ${money(amount * members, lang)}') : null,
              trailing: _myTurn == null
                  ? null
                  : IconButton(
                      tooltip: l.a11yClear,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _myTurn = null),
                    ),
              onTap: () async {
                final d = await _pickDate(context, _myTurn ?? _anchor);
                if (d != null) setState(() => _myTurn = d);
              },
            ),
            SwitchTile(
              contentPadding: EdgeInsets.zero,
              value: _received,
              onChanged: (v) => setState(() => _received = v),
              title: Text(l.potReceivedLabel),
            ),
          ],
          TextField(
            controller: _paid,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l.roundsPaid),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Text(l.paidSoFar(money(amount * paid, lang)), style: theme.textTheme.bodySmall),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () {
              final a = _parse(_amount.text);
              if (_name.text.trim().isEmpty || a == null || a <= 0) return;
              s.mutate(
                (r) => r.saveCircle(
                  id: existing?.id,
                  name: _name.text.trim(),
                  kind: _kind,
                  amount: a,
                  intervalDays: _interval,
                  anchor: _anchor,
                  members: _kind == CircleKind.equb ? (members < 1 ? 1 : members) : 1,
                  myTurn: _kind == CircleKind.equb ? _myTurn : null,
                  paid: paid,
                  received: _kind == CircleKind.equb && _received,
                ),
              );
              Navigator.pop(context);
            },
            child: Text(l.save),
          ),
        ),
      ),
    );
  }
}

class LoanEditor extends StatefulWidget {
  const LoanEditor({super.key, this.existing});
  final Loan? existing;
  @override
  State<LoanEditor> createState() => _LoanEditorState();
}

class _LoanEditorState extends State<LoanEditor> {
  late final TextEditingController _person, _amount, _repaid, _note;
  late LoanSide _side;
  late DateTime _started;
  DateTime? _due;

  @override
  void initState() {
    super.initState();
    final x = widget.existing;
    _person = TextEditingController(text: x?.person ?? '');
    _amount = TextEditingController(text: x == null ? '' : x.amount.toStringAsFixed(0));
    _repaid = TextEditingController(text: x == null || x.repaid == 0 ? '' : x.repaid.toStringAsFixed(0));
    _note = TextEditingController(text: x?.note ?? '');
    _side = x?.side ?? LoanSide.lent;
    _started = x?.started ?? dayStart(DateTime.now());
    _due = x?.due;
  }

  @override
  void dispose() {
    for (final c in [_person, _amount, _repaid, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addRepayment() async {
    final l = L.of(context);
    final c = TextEditingController();
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.addRepayment),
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
    setState(() => _repaid.text = ((_parse(_repaid.text) ?? 0) + v).toStringAsFixed(0));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    if (!s.isOpen) return const Scaffold();
    final existing = widget.existing;
    final amount = _parse(_amount.text) ?? 0;
    final repaid = _parse(_repaid.text) ?? 0;
    final people = s.peopleSummary.map((p) => p.name).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? l.addLoan : l.editLoan),
        actions: [
          if (existing != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                s.mutate((r) => r.deleteLoan(existing.id));
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          SegmentedButton<LoanSide>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: LoanSide.lent, label: Text(l.iLent)),
              ButtonSegment(value: LoanSide.borrowed, label: Text(l.iBorrowed)),
            ],
            selected: {_side},
            onSelectionChanged: (v) => setState(() => _side = v.first),
          ),
          const SizedBox(height: 16),
          Autocomplete<String>(
            initialValue: TextEditingValue(text: _person.text),
            optionsBuilder: (v) => v.text.isEmpty
                ? const <String>[]
                : people.where((p) => p.toLowerCase().contains(v.text.toLowerCase())).take(6),
            onSelected: (v) => _person.text = v,
            fieldViewBuilder: (context, controller, focus, onSubmit) {
              return TextField(
                controller: controller,
                focusNode: focus,
                onChanged: (v) => _person.text = v,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.personName),
              );
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [_amountFormatter],
            decoration: InputDecoration(labelText: l.amount),
            onChanged: (_) => setState(() {}),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.today_outlined),
            title: Text(l.date),
            trailing: Text(dateOnly(_started, lang)),
            onTap: () async {
              final d = await _pickDate(context, _started);
              if (d != null) setState(() => _started = d);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(_due == null ? l.dueDateOptional : dateOnly(_due!, lang)),
            trailing: _due == null
                ? null
                : IconButton(
                    tooltip: l.a11yClear,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _due = null),
                  ),
            onTap: () async {
              final d = await _pickDate(context, _due ?? _started.add(const Duration(days: 30)));
              if (d != null) setState(() => _due = d);
            },
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _repaid,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [_amountFormatter],
                  decoration: InputDecoration(labelText: l.repaidSoFar),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(tooltip: l.addRepayment, icon: const Icon(Icons.add), onPressed: _addRepayment),
            ],
          ),
          const SizedBox(height: 16),
          Meter(amount <= 0 ? 0 : (repaid / amount).clamp(0, 1).toDouble()),
          const SizedBox(height: 6),
          Text('${money(repaid, lang)} / ${money(amount, lang)}', style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l.note),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () {
              final a = _parse(_amount.text);
              if (_person.text.trim().isEmpty || a == null || a <= 0) return;
              s.mutate(
                (r) => r.saveLoan(
                  id: existing?.id,
                  person: _person.text.trim(),
                  side: _side,
                  amount: a,
                  repaid: (_parse(_repaid.text) ?? 0).clamp(0, a).toDouble(),
                  started: _started,
                  due: _due,
                  note: _note.text,
                ),
              );
              Navigator.pop(context);
            },
            child: Text(l.save),
          ),
        ),
      ),
    );
  }
}
