import 'package:material_ui/material_ui.dart';

import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../data/filing.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'to_file_screen.dart';
import 'wallets_screen.dart';
import 'widgets.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    if (!s.isOpen) return const Scaffold();
    final all = s.repo.accounts(includeHidden: true);
    return Scaffold(
      appBar: AppBar(title: Text(l.manageAccounts)),
      body: ListView(
        children: [
          for (final a in all)
            ListTile(
              leading: ProviderBadge(a.providerId),
              title: Text(
                accountLabel(a, langOf(context)),
                style: a.hidden ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
              ),
              subtitle: Text(
                [
                  a.balance == null ? '—' : money(a.balance!, lang),
                  if (a.whose != Whose.mine) whoseLabel(a.whose, l),
                  if (!a.inTotal || a.apart) l.notCounted,
                ].join(' · '),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'balance') return correctBalance(context, a);
                  if (v == 'whose') return chooseWhose(context, a);
                  if (v == 'total') s.mutate((r) => r.updateAccount(a.id, inTotal: !a.inTotal));
                  if (v == 'hide') s.mutate((r) => r.updateAccount(a.id, hidden: !a.hidden));
                  if (v == 'rename') {
                    final c = TextEditingController(text: a.label);
                    final name = await showDialog<String>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l.rename),
                        content: TextField(
                          controller: c,
                          autofocus: true,
                          decoration: InputDecoration(labelText: l.name),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
                          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: Text(l.save)),
                        ],
                      ),
                    );
                    if (name != null && name.isNotEmpty) s.mutate((r) => r.updateAccount(a.id, label: name));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'rename', child: Text(l.rename)),
                  if (a.providerId != 'cash') PopupMenuItem(value: 'balance', child: Text(l.correctBalance)),
                  if (a.providerId != 'cash') PopupMenuItem(value: 'whose', child: Text(l.whoseAccount)),
                  if (a.whose == Whose.mine || a.whose == Whose.joint) CheckedPopupMenuItem(value: 'total', checked: a.inTotal, child: Text(l.countInTotal)),
                  PopupMenuItem(value: 'hide', child: Text(a.hidden ? l.show : l.hide)),
                ],
              ),
            ),
          if (s.repo.droppedAccounts.isNotEmpty) ...[
            SectionTitle(l.droppedTitle),
            for (final (provider, key) in s.repo.droppedAccounts)
              ListTile(
                leading: ProviderBadge(provider),
                title: Text(
                  '${providerName(provider, lang)} · '
                  '${key.startsWith('@') ? '${key[1].toUpperCase()}${key.substring(2)}' : '••$key'}',
                ),
                trailing: TextButton(
                  onPressed: () => s.readDroppedAgain(provider, key),
                  child: Text(l.readAgain),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final payees = s.isOpen ? s.repo.filedPayees() : const [];
    return Scaffold(
      appBar: AppBar(title: Text(l.categories)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l.newCategory),
        onPressed: () => _newCategory(context),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          if (s.toFile.isNotEmpty)
            ListTile(
              leading: Icon(Icons.sell_outlined, color: positiveOf(context)),
              title: Text(l.fileBanner(s.toFile.fold(0, (n, u) => n + u.txs.length))),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openPage(context, const ToFileScreen()),
            ),
          for (final c in s.categories)
            ListTile(
              leading: Icon(categoryIcon(c.icon)),
              title: Text(c.label(lang)),
              // "Money in", not "Income": a loan received or a refund is money in but is not earned.
              subtitle: c.isIncome ? Text(l.catMoneyIn) : null,
              trailing: c.builtin
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l.delete,
                      onPressed: () => s.mutate((r) => r.deleteCategory(c.id)),
                    ),
            ),
          SectionTitle(l.rules),
          if (s.rules.isEmpty && payees.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.rulesEmpty))
          else ...[
            for (final p in payees)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(p.name),
                subtitle: Text('→ ${s.category(p.categoryId)?.label(lang) ?? '?'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l.delete,
                  onPressed: () => s.mutate((r) => r.onlyThisOne(p.id, const [])),
                ),
              ),
            for (final r in s.rules)
              ListTile(
                leading: const Icon(Icons.rule),
                title: Text('"${r.pattern}"'),
                subtitle: Text('→ ${s.category(r.categoryId)?.label(lang) ?? '?'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l.delete,
                  onPressed: () => s.mutate((repo) => repo.deleteRule(r.id)),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _newCategory(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final name = TextEditingController();
    var income = false;
    var icon = 'label';
    const colors = [0xFF2F6B4F, 0xFF1F6FB2, 0xFFE2A832, 0xFFB3261E, 0xFF6D4C41, 0xFF5E35B1, 0xFFAD1457, 0xFF00897B];
    var color = colors.first;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.newCategory),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l.name),
                ),
                SwitchTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.catMoneyIn),
                  value: income,
                  onChanged: (v) => set(() => income = v),
                ),
                Wrap(
                  spacing: 4,
                  children: [
                    for (final (i, e) in categoryIcons.entries.indexed)
                      IconButton(
                        tooltip: l.a11yIcon('${i + 1}'),
                        isSelected: icon == e.key,
                        icon: Icon(e.value, color: icon == e.key ? Color(color) : null),
                        onPressed: () => set(() => icon = e.key),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (i, c) in colors.indexed)
                      Semantics(
                        button: true,
                        selected: color == c,
                        label: l.a11yColour('${i + 1}'),
                        child: InkResponse(
                          onTap: () => set(() => color = c),
                          radius: 24,
                          // 48 dp to tap, the 28 dp swatch inside.
                          child: SizedBox.square(
                            dimension: 48,
                            child: Center(
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(c),
                                child: color == c ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                s.mutate((r) => r.addCategory(name.text.trim(), icon: icon, color: color, income: income));
                Navigator.pop(ctx);
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
