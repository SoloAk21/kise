import 'package:material_ui/material_ui.dart';

import '../core/calendar/calendar.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'recurring_screen.dart';
import 'settings_screen.dart';
import 'shell.dart';
import 'theme.dart';
import 'wallets_screen.dart';
import 'widgets.dart';

/// The person's own page: their name (kept on this phone only), how Kise is set up for them,
/// what they have saved, and whether their data is backed up. Opened from the avatar on Home.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.shell});
  final ShellState? shell;

  Future<void> _editName(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final c = TextEditingController(text: s.profileName ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.name),
        content: TextField(
          controller: c,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 40,
          decoration: InputDecoration(
            helperText: s.detectedName == null ? l.nameOnlyHere : l.nameClearToUseBank(s.detectedName!),
            helperMaxLines: 3,
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.save)),
        ],
      ),
    );
    if (name != null) s.setProfileName(name);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;
    final name = s.profileName;
    final since = s.usingSince;

    void settings(SettingsPage p) => openPage(context, SettingsScreen(page: p));
    void tab(int i) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      shell?.go(i);
    }

    Widget count(int n) => Text('$n', style: theme.textTheme.titleMedium?.copyWith(color: mutedOf(context)));

    final backupLines = [
      if (s.cloudBackupOn)
        s.lastCloudBackup == null ? l.googleBackupWaiting : l.googleBackupOnAt(shortDate(s.lastCloudBackup!, lang)),
      if (s.autoBackupFolder != null && s.lastAutoBackup != null) l.folderBackupAt(shortDate(s.lastAutoBackup!, lang)),
    ];
    final backedUp = backupLines.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => openPage(context, const SettingsScreen()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 40),
        children: [
          // Who: a small identity card with the Kise rings in its corner.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Material(
              color: fillOf(context),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _editName(context),
                child: CustomPaint(
                  painter: RingLines(green, center: const Alignment(1.1, -1.2), alpha: 0.10),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: green, width: 2),
                          ),
                          child: ProfileAvatar(name: name, size: 66),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name ?? l.addYourName,
                                style: theme.textTheme.headlineSmall?.copyWith(color: name == null ? green : null),
                              ),
                              if (name != null && s.typedName == null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  l.nameFromMessages,
                                  style: theme.textTheme.bodySmall?.copyWith(color: mutedOf(context)),
                                ),
                              ],
                              if (since != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  l.usingSince(shortDate(since, lang)),
                                  style: theme.textTheme.bodyMedium?.copyWith(color: mutedOf(context)),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(Icons.edit_outlined, color: mutedOf(context), size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Backup status first: it is the one thing here that can need action.
          SectionTitle(l.backupStatus),
          Group(
            children: [
              ListTile(
                leading: Icon(
                  backedUp ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                  color: backedUp ? positiveOf(context) : warningOf(context),
                ),
                title: Text(backedUp ? backupLines.first : l.backupOffAll),
                subtitle: backupLines.length > 1 ? Text(backupLines.skip(1).join('\n')) : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => settings(SettingsPage.backup),
              ),
            ],
          ),
          SectionTitle(l.preferences),
          Group(
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l.language),
                trailing: Text(languageName(lang), style: theme.textTheme.bodyMedium),
                onTap: () => settings(SettingsPage.general),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(l.calendar),
                trailing: Text(
                  s.calendar == CalendarKind.ethiopian ? l.ethiopian : l.gregorian,
                  style: theme.textTheme.bodyMedium,
                ),
                onTap: () => settings(SettingsPage.general),
              ),
              ListTile(
                leading: const Icon(Icons.contrast),
                title: Text(l.appearance),
                trailing: Text(switch (s.themeMode) {
                  ThemeMode.light => l.themeLight,
                  ThemeMode.dark => l.themeDark,
                  _ => l.themeSystem,
                }, style: theme.textTheme.bodyMedium),
                onTap: () => settings(SettingsPage.general),
              ),
            ],
          ),
          SectionTitle(l.savedItems),
          Group(
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: Text(l.accounts),
                trailing: count(s.accounts.length),
                onTap: () => openPage(context, const WalletsScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.pie_chart_outline),
                title: Text(l.budgets),
                trailing: count(s.budgets.length),
                onTap: () => tab(2),
              ),
              ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: Text(l.goals),
                trailing: count(s.goals.length),
                onTap: () => tab(2),
              ),
              ListTile(
                leading: const Icon(Icons.event_repeat_outlined),
                title: Text(l.recurring),
                trailing: count(s.recurring.length),
                onTap: () => openPage(context, const RecurringScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: Text(l.people),
                trailing: count(s.peopleSummary.length),
                onTap: () => tab(1),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline, size: 18, color: mutedOf(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(l.onThisPhoneOnly, style: theme.textTheme.bodySmall?.copyWith(color: mutedOf(context))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The person's initials in a green-tinted circle, or a person icon before they add a name.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.size = 36});
  final String? name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: green.withValues(alpha: 0.16), shape: BoxShape.circle),
      child: name == null
          ? Icon(Icons.person_outline, color: green, size: size * 0.55)
          : Text(
              initialsOf(name!),
              style: TextStyle(color: green, fontWeight: FontWeight.w700, fontSize: size * 0.36),
            ),
    );
  }
}
