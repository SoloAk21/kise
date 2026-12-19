import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/calendar/calendar.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'fees_screen.dart' show FeePeriod, feePeriodRange;
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

enum _Filter { all, income, expense, uncategorised }

/// Time spans for the Activity filter, in the calendar the user picked.
enum _Span { all, thisWeek, thisMonth, lastMonth, thisYear }

(DateTime, DateTime)? _spanRange(_Span s, DateTime now) => switch (s) {
      _Span.all => null,
      _Span.thisWeek => (weekStart(now), weekStart(now).add(const Duration(days: 7))),
      _Span.thisMonth => (monthStartIn(now), monthEndIn(now)),
      _Span.lastMonth => (addMonths(now, -1), monthStartIn(now)),
      _Span.thisYear => feePeriodRange(FeePeriod.year, now, 0),
    };

/// ">1000" and "<500" typed in the search box set the amount range.
final _amountToken = RegExp(r'([<>])\s*([\d][\d,]*(?:\.\d+)?)');

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String _q = '';
  _Filter _filter = _Filter.all;
  bool _people = false;
  int? _account;
  double? _min, _max;
  _Span _span = _Span.all;

  bool get _extraFilters => _account != null || _min != null || _max != null || _span != _Span.all;
  bool get _narrowed => _extraFilters || _filter != _Filter.all || _q.isNotEmpty;

  bool _matches(Tx t, AppScopeLookup cat) {
    switch (_filter) {
      case _Filter.income:
        if (t.direction != Direction.credit) return false;
      case _Filter.expense:
        if (t.direction != Direction.debit) return false;
      case _Filter.uncategorised:
        if (t.categoryId != null) return false;
      case _Filter.all:
    }
    if (_account != null && t.accountId != _account) return false;
    if (_min != null && t.amount < _min!) return false;
    if (_max != null && t.amount > _max!) return false;
    final range = _spanRange(_span, DateTime.now());
    if (range != null && (t.occurredAt.isBefore(range.$1) || !t.occurredAt.isBefore(range.$2))) return false;
    var q = _q.toLowerCase();
    for (final m in _amountToken.allMatches(q)) {
      final v = double.tryParse(m[2]!.replaceAll(',', '')) ?? 0;
      if (m[1] == '>' && t.amount <= v) return false;
      if (m[1] == '<' && t.amount >= v) return false;
    }
    q = q.replaceAll(_amountToken, '').trim();
    if (q.isEmpty) return true;
    return (t.counterparty ?? '').toLowerCase().contains(q) ||
        (t.note ?? '').toLowerCase().contains(q) ||
        (cat(t.categoryId) ?? '').toLowerCase().contains(q) ||
        t.amount.toStringAsFixed(2).contains(q);
  }

  Future<void> _openFilters(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    int? account = _account;
    var span = _span;
    final min = TextEditingController(text: _min?.toStringAsFixed(0) ?? '');
    final max = TextEditingController(text: _max?.toStringAsFixed(0) ?? '');
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(ctx).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.filters, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (v, label) in [
                (_Span.all, l.filterAll),
                (_Span.thisWeek, l.spanThisWeek),
                (_Span.thisMonth, l.spanThisMonth),
                (_Span.lastMonth, l.spanLastMonth),
                (_Span.thisYear, l.spanThisYear),
              ])
                ChoiceChip(label: Text(label), selected: span == v, onSelected: (_) => set(() => span = v)),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              initialValue: account,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.account),
              items: [
                DropdownMenuItem(value: null, child: Text(l.allAccounts)),
                for (final a in s.accounts) DropdownMenuItem(value: a.id, child: Text(accountLabel(a, lang))),
              ],
              onChanged: (v) => set(() => account = v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: min,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l.minAmount),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: max,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: l.maxAmount),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.clearFilters)),
              const SizedBox(width: 8),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.save)),
            ]),
          ]),
        ),
      ),
    );
    if (apply == null || !mounted) return;
    double? p(String v) => double.tryParse(v.replaceAll(',', ''));
    setState(() {
      _account = apply ? account : null;
      _span = apply ? span : _Span.all;
      _min = apply ? p(min.text) : null;
      _max = apply ? p(max.text) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    String? catName(int? id) => s.category(id)?.label(lang);
    final list = s.txs.where((t) => _matches(t, catName)).toList();

    final today = DateTime.now();
    String dayLabel(DateTime d) {
      final diff = daysBetween(d, today);
      if (diff == 0) return l.today;
      if (diff == 1) return l.yesterday;
      return shortDate(d, lang);
    }

    // Flat list of day headers (String) and transactions (Tx), built lazily by ListView.builder so
    // thousands of rows cost only what is on screen.
    final rows = <Object>[];
    String? last;
    for (final t in list) {
      final label = dayLabel(t.occurredAt);
      if (label != last) {
        rows.add(label);
        last = label;
      }
      rows.add(t);
    }
    final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);

    return Scaffold(
      appBar: AppBar(title: Text(l.activity)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => openAddTransaction(context),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l.transactions)),
                ButtonSegment(value: true, label: Text(l.people)),
              ],
              selected: {_people},
              onSelectionChanged: (v) => setState(() => _people = v.first),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: l.search,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _q = v.trim()),
          ),
        ),
        if (_people)
          Expanded(child: _PeopleList(query: _q))
        else ...[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(l.filters),
                selected: _extraFilters,
                showCheckmark: false,
                onSelected: (_) => _openFilters(context),
              ),
            ),
            for (final (f, label) in [
              (_Filter.all, l.filterAll),
              (_Filter.income, l.filterIn),
              (_Filter.expense, l.filterOut),
              (_Filter.uncategorised, l.filterUncategorised),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(label), selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
              ),
          ]),
        ),
        if (_narrowed && list.isNotEmpty) _Totals(list: list),
        Expanded(
          child: list.isEmpty
              ? ListView(children: [
                  _narrowed
                      ? EmptyState(icon: Icons.search_off, title: l.noMatches, body: l.noMatchesBody)
                      : EmptyState(title: l.noTransactions, body: l.noTransactionsBody),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: rows.length,
                  itemBuilder: (context, i) => switch (rows[i]) {
                    final Tx t =>
                      TxTile(tx: t, category: s.category(t.categoryId), lang: lang, onTap: () => openTx(context, t.id)),
                    final Object label => Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                        child: Text('$label', style: headerStyle),
                      ),
                  },
                ),
        ),
        ],
      ]),
    );
  }
}

typedef AppScopeLookup = String? Function(int? id);

/// What the search or filter found, added up: the local answer to "how much did I spend on…".
class _Totals extends StatelessWidget {
  const _Totals({required this.list});
  final List<Tx> list;
  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    var inSum = 0.0, outSum = 0.0;
    // A business's or someone else's account counts only when the list is that account's alone.
    final allApart = list.isNotEmpty && list.every((t) => t.apart);
    for (final t in list) {
      if (t.excluded || (t.apart && !allApart)) continue;
      if (t.direction == Direction.credit) {
        inSum += t.amount;
      } else {
        outSum += t.amount + t.fee + t.vat;
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(children: [
        Expanded(child: Text(l.txnCount(list.length), style: theme.textTheme.labelLarge)),
        if (inSum > 0)
          Text('+${money(inSum, lang)}', style: theme.textTheme.labelLarge?.copyWith(color: positiveOf(context))),
        if (inSum > 0 && outSum > 0) const SizedBox(width: 12),
        if (outSum > 0)
          Text('−${money(outSum, lang)}', style: theme.textTheme.labelLarge?.copyWith(color: negativeOf(context))),
      ]),
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({required this.query});
  final String query;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final q = query.toLowerCase();
    final list = s.peopleSummary.where((p) => q.isEmpty || p.name.toLowerCase().contains(q)).toList();
    if (list.isEmpty) {
      return ListView(children: [EmptyState(icon: Icons.people_outline, title: l.noPeople, body: l.noPeopleBody)]);
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: list.length,
      itemBuilder: (context, i) {
        final p = list[i];
        // Both directions: show the split, since the net alone hides it.
        final split = p.sent > 0 && p.received > 0 ? '↓${compact(p.received, lang)} ↑${compact(p.sent, lang)} · ' : '';
        return ListTile(
          minVerticalPadding: 10,
          leading: Avatar(text: initialsOf(p.name)),
          title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('$split${l.txnCount(p.count)} · ${shortDate(p.last, lang)}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(money(p.net, lang, signed: true),
              style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: p.net >= 0 ? positiveOf(context) : negativeOf(context))),
          onTap: () => openPage(context, PersonScreen(name: p.name)),
        );
      },
    );
  }
}

/// Every transaction with one person.
class PersonScreen extends StatelessWidget {
  const PersonScreen({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final k = name.toLowerCase();
    final list = s.txs.where((t) => (t.counterparty ?? '').trim().toLowerCase() == k).toList();
    final sum = people(list);
    final p = sum.isEmpty ? null : sum.first;
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        if (p != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              Expanded(child: _Fig(label: l.sent, value: money(p.sent, lang), color: negativeOf(context))),
              Expanded(child: _Fig(label: l.received, value: money(p.received, lang), color: positiveOf(context))),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Text(l.txnCount(list.length), style: theme.textTheme.titleSmall),
        ),
        for (final t in list)
          TxTile(tx: t, category: s.category(t.categoryId), lang: lang, showDate: true, onTap: () => openTx(context, t.id)),
      ]),
    );
  }
}

class _Fig extends StatelessWidget {
  const _Fig({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: theme.textTheme.labelMedium),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(value, style: theme.textTheme.titleLarge?.copyWith(color: color)),
      ),
    ]);
  }
}
