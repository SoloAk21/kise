import 'dart:typed_data';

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
  bool _popup = false;
  // Back from Android's "display over other apps" screen: show whether it was granted.
  late final _life = AppLifecycleListener(onResume: _refreshPopup);

  void _refreshPopup() => Native.popupState().then((v) => mounted ? setState(() => _popup = v) : null);

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _life;
    _refreshPopup();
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
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 40),
          children: [
            Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(l.language),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'am', label: Text('አማርኛ')),
                    ],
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
                  value: s.hideAmounts,
                  onChanged: (_) => s.toggleHideAmounts(),
                ),
              ],
            ),
            SectionTitle(l.security),
            Group(
              children: [
                if (!passMode)
                  SwitchListTile(
                    secondary: const Icon(Icons.fingerprint),
                    title: Text(l.appLock),
                    subtitle: _canLock ? null : Text(l.appLockNeedsScreenLock),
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
                      final p = await askNewPassphrase(
                        context,
                        title: l.changePassphrase,
                        body: l.modePassphraseBody,
                        action: l.save,
                      );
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
                      final p = await askNewPassphrase(
                        context,
                        title: l.modePassphrase,
                        body: l.modePassphraseBody,
                        action: l.save,
                      );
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
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: Text(l.alerts),
                  value: s.alertsOn,
                  onChanged: (on) async {
                    if (!await s.setAlerts(on)) _snack(l.alertsDenied);
                  },
                ),
                if (s.alertsOn)
                  SwitchListTile(
                    secondary: const Icon(Icons.picture_in_picture_alt_outlined),
                    title: Text(l.popupCard),
                    subtitle: Text(l.popupCardBody),
                    value: _popup,
                    onChanged: (on) async {
                      await Native.setPopup(on);
                      setState(() => _popup = on);
                    },
                  ),
              ],
            ),
            SectionTitle(l.backup),
            Group(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.cloud_done_outlined),
                  title: Text(l.googleBackup),
                  subtitle: s.cloudBackupOn && s.lastCloudBackup != null
                      ? Text(l.lastBackup(shortDate(s.lastCloudBackup!, lang)))
                      : null,
                  value: s.cloudBackupOn,
                  onChanged: (on) async {
                    if (!on) return _run(s.disableCloudBackup);
                    final p = await askNewPassphrase(
                      context,
                      title: l.googleBackup,
                      body: l.googleBackupHelp,
                      action: l.save,
                    );
                    if (p != null) await _run(() => s.enableCloudBackup(p));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(l.backupNow),
                  onTap: () async {
                    final p = await askNewPassphrase(
                      context,
                      title: l.backupPassphraseTitle,
                      body: l.backupPassphraseBody,
                      action: l.backupNow,
                    );
                    if (p == null) return;
                    await _run(() async {
                      if (await s.backupNow(p)) _snack(l.backupSaved);
                    });
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(l.autoBackup),
                  subtitle: Text(
                    [
                      s.autoBackupFolder == null ? l.autoBackupOff : l.autoBackupOn(s.autoBackupDays, _folder ?? '…'),
                      if (s.lastAutoBackup != null) l.lastBackup(shortDate(s.lastAutoBackup!, lang)),
                    ].join('\n'),
                  ),
                  isThreeLine: s.lastAutoBackup != null,
                  trailing: s.autoBackupFolder == null
                      ? null
                      : TextButton(onPressed: () => setState(s.disableAutoBackup), child: Text(l.turnOff)),
                  onTap: () => _setupAuto(context),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_backup_restore),
                  title: Text(l.restore),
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
                      providerName: providerName,
                    );
                    if (await s.exportCsv(csv)) _snack(l.backupSaved);
                  }),
                ),
                ListTile(
                  leading: const Icon(Icons.data_object),
                  title: Text(l.exportJson),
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
              ],
            ),
            SectionTitle(l.manageAccounts),
            Group(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_outlined),
                  title: Text(l.manageAccounts),
                  onTap: () => openPage(context, const AccountsScreen()),
                ),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l.categories),
                  onTap: () => openPage(context, const CategoriesScreen()),
                ),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(l.unrecognised),
                  trailing: s.unparsedCount > 0 ? Badge(label: Text('${s.unparsedCount}')) : null,
                  onTap: () => openPage(context, const UnrecognisedScreen()),
                ),
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title: Text(l.rescan),
                  onTap: () => _run(() async => _snack(l.rescanDone(await s.importNew()))),
                ),
              ],
            ),
            SectionTitle(l.about),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(l.aboutBody, style: theme.textTheme.bodySmall),
            ),
            const SizedBox(height: 16),
            Group(
              children: [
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
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setupAuto(BuildContext context) async {
    final s = AppScope.read(context);
    final l = L.of(context);
    final days = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.autoBackup),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 1), child: Text(l.daily)),
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, 7), child: Text(l.weekly)),
        ],
      ),
    );
    if (days == null || !context.mounted) return;
    final toFile = await showDialog<bool>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.backupWhere),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, true),
            child: ListTile(
              leading: const Icon(Icons.add_to_drive),
              title: Text(l.backupToDrive),
              subtitle: Text(l.backupToDriveBody),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, false),
            child: ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(l.backupToFolder),
              subtitle: Text(l.backupToFolderBody),
            ),
          ),
        ],
      ),
    );
    if (toFile == null || !context.mounted) return;
    final p = await askNewPassphrase(
      context,
      title: l.backupPassphraseTitle,
      body: toFile ? '${l.backupPassphraseBody}\n\n${l.driveHint}' : l.backupPassphraseBody,
      action: toFile ? l.chooseInDrive : l.chooseFolder,
    );
    if (p == null) return;
    await _run(() async {
      if (await s.enableAutoBackup(p, days, toFile: toFile)) {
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
      final cloud = await s.findCloudBackup();
      if (!context.mounted) return;
      var fromCloud = false;
      if (cloud != null) {
        final choice = await showDialog<bool>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(l.restore),
            children: [
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, true),
                child: ListTile(
                  leading: const Icon(Icons.cloud_done_outlined),
                  title: Text(l.googleBackup),
                  subtitle: Text(_backupDate(cloud.$2, lang)),
                ),
              ),
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, false),
                child: ListTile(leading: const Icon(Icons.folder_open_outlined), title: Text(l.chooseFile)),
              ),
            ],
          ),
        );
        if (choice == null || !context.mounted) return;
        fromCloud = choice;
      }
      final picked = fromCloud ? cloud : await s.pickBackup();
      if (picked == null || !context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(l.restoreConfirm(_backupDate(picked.$2, lang))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.restoreAction)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      if (await restoreWithPassphrase(context, picked.$1, fromCloud: fromCloud)) _snack(l.restored);
    });
  }
}

String _backupDate(BackupInfo info, String lang) =>
    info.created == null ? '?' : longDate(info.created!.toLocal(), lang);

/// Asks for the backup passphrase until it opens [bytes], then restores. False if cancelled.
Future<bool> restoreWithPassphrase(BuildContext context, Uint8List bytes, {bool fromCloud = false}) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final p = await askPassphrase(
    context,
    title: l.backupPassphraseTitle,
    action: l.restoreAction,
    check: (p) async {
      try {
        await s.restore(bytes, p, fromCloud: fromCloud);
        return null;
      } on BackupException catch (e) {
        if (e.error == BackupError.wrongPassphraseOrDamaged) return l.backupDamaged;
        rethrow;
      }
    },
  );
  return p != null;
}

/// After setup on a new or reset phone: offers the Google backup Android put back, once.
Future<void> offerCloudRestore(BuildContext context) async {
  final s = AppScope.read(context);
  final found = await s.cloudBackupToOffer();
  if (found == null || !context.mounted) return;
  final l = L.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.cloud_download_outlined),
      title: Text(l.backupFound),
      content: Text(l.backupFoundBody(_backupDate(found.$2, langOf(ctx)))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.notNow)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.restoreAction)),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    if (await restoreWithPassphrase(context, found.$1, fromCloud: true) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.restored)));
    }
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.backupDamaged)));
  }
}
