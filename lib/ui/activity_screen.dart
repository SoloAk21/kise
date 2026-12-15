import 'package:material_ui/material_ui.dart';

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

    final children = <Widget>[];
    String? last;
    for (final t in list) {
      final label = dayLabel(t.occurredAt);
      if (label != last) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text(label, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        ));
        last = label;
      }
      children.add(TxTile(tx: t, category: s.category(t.categoryId), lang: lang, onTap: () => openTx(context, t.id)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.activity)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTransaction,
        onPressed: () => openAddTransaction(context),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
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
              : ListView(padding: const EdgeInsets.only(bottom: 96), children: children),
        ),
      ]),
    );
  }
}

typedef AppScopeLookup = String? Function(int? id);
