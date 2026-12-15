import 'package:material_ui/material_ui.dart';

import '../core/analytics/analytics.dart';
import '../core/model/models.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

enum _Filter { all, income, expense, uncategorised }

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String _q = '';
  _Filter _filter = _Filter.all;
  bool _people = false;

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
    if (_q.isEmpty) return true;
    final q = _q.toLowerCase();
    return (t.counterparty ?? '').toLowerCase().contains(q) ||
        (t.note ?? '').toLowerCase().contains(q) ||
        (cat(t.categoryId) ?? '').toLowerCase().contains(q) ||
        t.amount.toStringAsFixed(2).contains(q);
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
      final a = DateTime(d.year, d.month, d.day);
      final diff = DateTime(today.year, today.month, today.day).difference(a).inDays;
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
    final headerStyle = Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);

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
        Expanded(
          child: list.isEmpty
              ? ListView(children: [EmptyState(title: l.noTransactions, body: l.noTransactionsBody)])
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
          leading: Avatar(text: _initials(p.name)),
          title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('$split${l.txnCount(p.count)} · ${shortDate(p.last, lang)}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(money(p.net, lang, signed: true),
              style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: p.net >= 0 ? positiveOf(context) : null,
                  fontFeatures: const [FontFeature.tabularFigures()])),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(name: p.name))),
        );
      },
    );
  }

  static String _initials(String name) {
    final w = name.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    if (w.isEmpty) return '?';
    if (w.length == 1) return w.first.characters.first.toUpperCase();
    return (w[0].characters.first + w[1].characters.first).toUpperCase();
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
              Expanded(child: _Fig(label: l.sent, value: money(p.sent, lang))),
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
