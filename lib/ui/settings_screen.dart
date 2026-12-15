import 'package:material_ui/material_ui.dart';

import '../core/backup/backup_codec.dart';
import '../core/calendar/calendar.dart';
import '../core/csv/csv_export.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import '../security/key_manager.dart';
import 'manage_screens.dart';
import 'passphrase_field.dart';
import 'theme.dart';
import 'unrecognised_screen.dart';
import 'widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? _sms;
  bool _canLock = true;
  String? _folder;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    Native.hasSmsPermission().then((v) => mounted ? setState(() => _sms = v) : null);
    Native.canAuthenticate().then((v) => mounted ? setState(() => _canLock = v) : null);
    final uri = AppScope.read(context).autoBackupFolder;
    if (uri != null) Native.folderName(uri).then((n) => mounted ? setState(() => _folder = n) : null);
  }

  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run(Future<void> Function() job) async {
    final l = L.of(context);
    setState(() => _working = true);
    try {
      await job();
    } on BackupException catch (e) {
      if (!mounted) return;
      _snack(switch (e.error) {
        BackupError.notABackup => l.notABackup,
        BackupError.unsupportedVersion => l.backupNewer,
        _ => l.backupDamaged,
      });
    } on FormatException {
      if (mounted) _snack(l.backupNewer);
    } catch (e) {
      if (mounted) _snack(l.error(e.runtimeType.toString()));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    final passMode = s.mode == ProtectionMode.passphrase;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settings),
        // Always reserve the 2px so the page does not jump when work starts.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _working ? const LinearProgressIndicator(minHeight: 2) : const SizedBox(height: 2),
        ),
      ),
      body: AbsorbPointer(
        absorbing: _working,
        child: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(l.language),
            trailing: SegmentedButton<String>(
              segments: const [ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'am', label: Text('አማርኛ'))],
              selected: {lang == 'am' ? 'am' : 'en'},
              showSelectedIcon: false,
              onSelectionChanged: (v) => s.setLanguage(v.first),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(l.calendar),
            trailing: SegmentedButton<CalendarKind>(
              segments: [
                ButtonSegment(value: CalendarKind.gregorian, label: Text(l.gregorian)),
                ButtonSegment(value: CalendarKind.ethiopian, label: Text(l.ethiopian)),
              ],
              selected: {s.calendar},
              showSelectedIcon: false,
              onSelectionChanged: (v) => s.setCalendar(v.first),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.visibility_outlined),
            title: Text(l.hideAmounts),
            subtitle: Text(l.hideAmountsBody),
            value: s.hideAmounts,
            onChanged: (_) => s.toggleHideAmounts(),
          ),
          SectionTitle(l.security),
          if (!passMode)
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: Text(l.appLock),
              subtitle: Text(_canLock ? l.appLockBody : l.appLockNeedsScreenLock),
              value: s.appLock && _canLock,
              onChanged: _canLock ? s.setAppLock : null,
            ),
          SwitchListTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: Text(l.hideContent),
            value: s.secureWindow,
            onChanged: s.setSecureWindow,
          ),
          ListTile(
            leading: const Icon(Icons.key_outlined),
            title: Text(l.protection),
            subtitle: Text(passMode ? l.modePassphrase : l.modeDevice),
          ),
          if (passMode) ...[
            ListTile(
              leading: const SizedBox(),
              title: Text(l.changePassphrase),
              onTap: () async {
                final p = await askNewPassphrase(context, title: l.changePassphrase, body: l.modePassphraseBody, action: l.save);
                if (p != null) await _run(() => s.changeProtection(newPassphrase: p));
              },
            ),
            ListTile(
              leading: const SizedBox(),
              title: Text(l.switchToDevice),
              onTap: () => _run(() => s.changeProtection()),
            ),
          ] else
            ListTile(
              leading: const SizedBox(),
              title: Text(l.switchToPassphrase),
              onTap: () async {
                final p = await askNewPassphrase(context, title: l.modePassphrase, body: l.modePassphraseBody, action: l.save);
                if (p != null) await _run(() => s.changeProtection(newPassphrase: p));
              },
            ),
          ListTile(
            leading: const Icon(Icons.sms_outlined),
            title: Text(l.messageAccess),
            subtitle: Text(_sms == true ? l.allowed : l.notAllowed),
            trailing: _sms == true
                ? null
                : TextButton(
                    onPressed: () async {
                      final ok = await Native.requestSmsPermission();
                      setState(() => _sms = ok);
                      if (ok) await s.importNew();
                    },
                    child: Text(l.allowSms),
                  ),
          ),
          SectionTitle(l.backup),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l.backupNow),
            subtitle: Text(l.backupNowBody),
            onTap: () async {
              final p = await askNewPassphrase(context, title: l.backupPassphraseTitle, body: l.backupPassphraseBody,
                  action: l.backupNow);
              if (p == null) return;
              await _run(() async {
                if (await s.backupNow(p)) _snack(l.backupSaved);
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(l.autoBackup),
            subtitle: Text([
              s.autoBackupFolder == null ? l.autoBackupOff : l.autoBackupOn(s.autoBackupDays, _folder ?? '…'),
              if (s.lastAutoBackup != null) l.lastBackup(shortDate(s.lastAutoBackup!, lang)),
            ].join('\n')),
            isThreeLine: s.lastAutoBackup != null,
            trailing: s.autoBackupFolder == null
                ? null
                : TextButton(onPressed: () => setState(s.disableAutoBackup), child: Text(l.turnOff)),
            onTap: () => _setupAuto(context),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore),
            title: Text(l.restore),
            subtitle: Text(l.restoreBody),
            onTap: () => _restore(context),
          ),
          ListTile(
            leading: const Icon(Icons.table_view_outlined),
            title: Text(l.exportCsv),
            subtitle: Text(l.exportCsvBody),
            onTap: () => _run(() async {
              final csv = transactionsToCsv(
                s.txs,
                categoryName: (id) => s.category(id)?.label(lang) ?? '',
                providerName: (id) => providerById(id)?.name ?? id,
              );
              if (await s.exportCsv(csv)) _snack(l.backupSaved);
            }),
          ),
          ListTile(
            leading: const Icon(Icons.data_object),
            title: Text(l.exportJson),
            subtitle: Text(l.exportJsonBody),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.exportJson),
                  content: Text(l.exportJsonWarning),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.exportAction)),
                  ],
                ),
              );
              if (ok != true) return;
              await _run(() async {
                if (await s.exportJson()) _snack(l.backupSaved);
              });
            },
          ),
          SectionTitle(l.manageAccounts),
          ListTile(
            leading: const Icon(Icons.account_balance_outlined),
            title: Text(l.manageAccounts),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l.categories),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(l.unrecognised),
            trailing: s.unparsedCount > 0 ? Badge(label: Text('${s.unparsedCount}')) : null,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UnrecognisedScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: Text(l.rescan),
            onTap: () => _run(() async => _snack(l.rescanDone(await s.importNew()))),
          ),
          SectionTitle(l.about),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(l.aboutBody, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: Kc.negative),
            title: Text(l.eraseAll, style: const TextStyle(color: Kc.negative)),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.eraseAll),
                  content: Text(l.eraseConfirm),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Kc.negative),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l.erase),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                Navigator.popUntil(context, (r) => r.isFirst);
                await s.eraseEverything();
              }
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _setupAuto(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final days = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(title: Text(l.autoBackup), children: [
        SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 1), child: Text(l.daily)),
        SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 7), child: Text(l.weekly)),
      ]),
    );
    if (days == null || !context.mounted) return;
    final p = await askNewPassphrase(context, title: l.backupPassphraseTitle, body: l.backupPassphraseBody,
        action: l.chooseFolder);
    if (p == null) return;
    await _run(() async {
      if (await s.enableAutoBackup(p, days)) {
        final uri = s.autoBackupFolder;
        if (uri != null) _folder = await Native.folderName(uri);
        _snack(l.backupSaved);
      }
    });
  }

  Future<void> _restore(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final lang = langOf(context);
    await _run(() async {
      final picked = await s.pickBackup();
      if (picked == null || !context.mounted) return;
      final (bytes, info) = picked;
      final date = info.created == null ? '?' : longDate(info.created!.toLocal(), lang);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l.restoreConfirm(date)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.restoreAction)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      final p = await askPassphrase(context, title: l.backupPassphraseTitle, action: l.restoreAction,
          check: (p) async {
        try {
          await s.restore(bytes, p);
          return null;
        } on BackupException catch (e) {
          if (e.error == BackupError.wrongPassphraseOrDamaged) return l.backupDamaged;
          rethrow;
        }
      });
      if (p != null) _snack(l.restored);
    });
  }
}
