import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

/// Deleted transactions, kept 30 days so a mistake can be undone.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final items = s.isOpen ? s.repo.trash() : const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.trash), actions: [
        if (items.isNotEmpty)
          TextButton(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.emptyTrash),
                  content: Text(l.emptyTrashBody),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.emptyTrash)),
                  ],
                ),
              );
              if (ok == true) s.mutate((r) => r.emptyTrash());
            },
            child: Text(l.emptyTrash),
          ),
      ]),
      body: items.isEmpty
          ? ListView(children: [EmptyState(title: l.trashEmpty, body: l.trashBody)])
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 40),
              itemCount: items.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Text(l.trashBody, style: TextStyle(color: mutedOf(context))),
                  );
                }
                final (t, at) = items[i - 1];
                final left = 30 - DateTime.now().difference(at).inDays;
                return Row(children: [
                  Expanded(child: TxTile(tx: t, category: s.category(t.categoryId), lang: lang, showDate: true)),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton(
                      onPressed: () {
                        s.mutate((r) => r.restoreTx(t.id));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.txRestored)));
                      },
                      child: Text(l.restoreOne, semanticsLabel: '${l.restoreOne}, ${l.daysLeft(left)}'),
                    ),
                  ),
                ]);
              },
            ),
    );
  }
}
