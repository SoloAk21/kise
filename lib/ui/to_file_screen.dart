import 'package:material_ui/material_ui.dart';

import '../core/analytics/unfiled.dart';
import '../core/model/models.dart';
import '../data/filing.dart';
import '../l10n/app_localizations.dart';
import '../core/sms/providers.dart';
import '../main.dart';
import 'theme.dart';
import 'tx_screens.dart';
import 'widgets.dart';

/// Files [t] and everything else from the same payee, and says so with a way back.
void fileAndTell(BuildContext context, Tx t, int? categoryId) {
  final s = AppScope.read(context);
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);
  FiledOthers others = const [];
  s.mutate((r) => others = r.fileTx(t, categoryId));
  final name = t.counterparty?.trim() ?? '';
  if (categoryId == null || name.isEmpty) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l.fileAlso(others.length, name)),
        persist: false,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: l.onlyThisOne, onPressed: () => s.mutate((r) => r.onlyThisOne(t.id, others))),
      ),
    );
}

/// Payments with no real category, one question per payee. Offered on Home once a week and always
/// under Categories.
class ToFileScreen extends StatefulWidget {
  const ToFileScreen({super.key});
  @override
  State<ToFileScreen> createState() => _ToFileScreenState();
}

class _ToFileScreenState extends State<ToFileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.read(context).toFileSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    if (!s.isOpen) return const Scaffold();
    final list = s.toFile;
    final usual = s.repo.usualCategories();
    return Scaffold(
      appBar: AppBar(title: Text(l.fileTitle)),
      body: list.isEmpty
          ? ListView(
              children: [EmptyState(title: l.fileDone, body: '', icon: Icons.check_circle_outline)],
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: list.length + 1,
              itemBuilder: (context, i) => i == 0
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                      child: Text(l.fileHelp, style: TextStyle(color: mutedOf(context))),
                    )
                  : _Question(
                      list[i - 1],
                      guessesFor(list[i - 1], categories: s.categories, usual: usual),
                      key: ValueKey(list[i - 1].txs.first.id),
                    ),
            ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.group, this.guesses, {super.key});
  final Unfiled group;
  final List<Category> guesses;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final name = group.name ?? '', newest = group.txs.first, monthly = group.monthly;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Group(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name.isEmpty ? l.fileNoName : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                FitLine(
                  Text(
                    money(-group.total, lang, signed: true),
                    maxLines: 1,
                    style: theme.textTheme.titleMedium?.copyWith(color: negativeOf(context)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  monthly != null
                      ? l.fileMonthly(money(monthly, lang))
                      : [
                          l.filePayments(group.txs.length),
                          providerName(newest.providerId, lang),
                          shortDate(newest.occurredAt, lang),
                        ].join(' · '),
                  style: TextStyle(color: monthly != null ? positiveOf(context) : mutedOf(context)),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in guesses)
                      ActionChip(
                        avatar: Icon(categoryIcon(c.icon), size: 18),
                        label: Text(c.label(lang)),
                        onPressed: () => fileAndTell(context, newest, c.id),
                      ),
                    ActionChip(
                      label: Text(l.fileOther),
                      onPressed: () async {
                        final c = await pickCategory(context, income: false, allowNone: false);
                        if (c != null && context.mounted) fileAndTell(context, newest, c);
                      },
                    ),
                    ActionChip(label: Text(l.fileLeave), onPressed: () => _leave(context)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Keeps the category it has ("Transfers out") for this payee, so it is not asked again.
  void _leave(BuildContext context) {
    final s = AppScope.read(context);
    final cat = group.txs.first.categoryId ?? s.categories.where((c) => c.name == 'Other spending').firstOrNull?.id;
    fileAndTell(context, group.txs.first, cat);
  }
}
