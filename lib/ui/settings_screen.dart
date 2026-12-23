import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../core/backup/backup_codec.dart';
import '../core/calendar/calendar.dart';
import '../core/csv/csv_export.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import '../security/key_manager.dart';
import 'banks_screen.dart';
import 'export_lock.dart';
import 'help_screen.dart';
import 'manage_screens.dart';
import 'passphrase_field.dart';
import 'safety_screen.dart';
import 'statement_export.dart';
import 'statement_import.dart';
import 'theme.dart';
import 'trash_screen.dart';
import 'unrecognised_screen.dart';
import 'widgets.dart';

/// The areas of Settings. [SettingsPage.home] lists them; each opens as its own page.
enum SettingsPage { home, general, privacy, alerts, messages, backup, files, data, about }

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.page = SettingsPage.home});
  final SettingsPage page;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Asked once, not on every rebuild.
  late final Future<String> _cloudPath = Native.cloudBackupPath();

  bool? _sms;
  bool _fromPlay = false;
  bool _canLock = true;
  String? _folder;
  bool _working = false;
  bool _popup = false;
  bool _battery = true;
  bool _autoBackup = false;
  String? _version;
  // Back from Android's "display over other apps" screen: show whether it was granted.
  late final _life = AppLifecycleListener(onResume: _refreshPopup);

  void _refreshPopup() {
    Native.popupState().then((v) => mounted ? setState(() => _popup = v) : null);
    Native.batteryOk().then((v) => mounted ? setState(() => _battery = v) : null);
    AppScope.read(context).cloudBackupAutomatic.then((v) => mounted ? setState(() => _autoBackup = v) : null);
  }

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
    Native.appVersion().then((v) => mounted && v.isNotEmpty ? setState(() => _version = v) : null);
    Native.hasSmsPermission().then((v) => mounted ? setState(() => _sms = v) : null);
    Native.fromPlay().then((v) => mounted ? setState(() => _fromPlay = v) : null);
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
    } on LockFailed {
      if (mounted) _snack(l.exFailed);
    } catch (e) {
      if (mounted) _snack(l.error(e.runtimeType.toString()));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final title = switch (widget.page) {
      SettingsPage.home => l.settings,
      SettingsPage.general => l.general,
      SettingsPage.privacy => l.privacySecurity,
      SettingsPage.alerts => l.secAlerts,
      SettingsPage.messages => l.secMessages,
      SettingsPage.backup => l.backup,
      SettingsPage.files => l.secFiles,
      SettingsPage.data => l.accountsAndData,
      SettingsPage.about => l.aboutKise,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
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
          children: switch (widget.page) {
            SettingsPage.home => _home(context),
            SettingsPage.general => _general(context),
            SettingsPage.privacy => _privacy(context),
            SettingsPage.alerts => _alerts(context),
            SettingsPage.messages => _messages(context),
            SettingsPage.backup => _backup(context),
            SettingsPage.files => _files(context),
            SettingsPage.data => _data(context),
            SettingsPage.about => _about(context),
          },
        ),
      ),
    );
  }

  String _themeName(L l, ThemeMode m) => switch (m) {
    ThemeMode.light => l.themeLight,
    ThemeMode.dark => l.themeDark,
    _ => l.themeSystem,
  };

  /// The first page: one row per area, like a phone's own settings. Each row says how it is set now.
  List<Widget> _home(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final on = l.stateOn, off = l.stateOff;
    void go(SettingsPage p) => openPage(context, SettingsScreen(page: p));
    return [
      // Grouped like a phone's own settings: money first, then how Kise reads and tells, then the
      // app itself, then keeping data safe. Each row opens a short page with one topic.
      Group(
        children: [
          _AreaTile(
            icon: Icons.account_balance_outlined,
            title: l.secBanks,
            subtitle: l.secBanksSub(providers.length),
            onTap: () => openPage(context, const BanksScreen()),
          ),
          _AreaTile(
            icon: Icons.account_balance_wallet_outlined,
            title: l.manageAccounts,
            subtitle: l.accountsCount(s.accounts.length),
            onTap: () => openPage(context, const AccountsScreen()),
          ),
          _AreaTile(
            icon: Icons.category_outlined,
            title: l.categories,
            subtitle: '${s.categories.length}',
            onTap: () => openPage(context, const CategoriesScreen()),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          _AreaTile(
            icon: Icons.sms_outlined,
            title: l.secMessages,
            subtitle: _sms == true ? l.allowed : l.notAllowed,
            badge: s.unparsedCount + s.reviewCount + s.gapCount,
            onTap: () => go(SettingsPage.messages),
          ),
          _AreaTile(
            icon: Icons.notifications_none,
            title: l.secAlerts,
            subtitle: s.alertsOn ? on : off,
            onTap: () => go(SettingsPage.alerts),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          _AreaTile(
            icon: Icons.tune,
            title: l.general,
            subtitle: [
              languageName(lang),
              s.calendar == CalendarKind.ethiopian ? l.ethiopian : l.gregorian,
              _themeName(l, s.themeMode),
            ].join(' · '),
            onTap: () => go(SettingsPage.general),
          ),
          _AreaTile(
            icon: Icons.shield_outlined,
            title: l.privacySecurity,
            subtitle: [
              s.mode == ProtectionMode.passphrase ? l.modePassphrase : l.modeDevice,
              if (s.appLock) l.appLock,
            ].join(' · '),
            onTap: () => go(SettingsPage.privacy),
          ),
          _AreaTile(
            icon: Icons.verified_user_outlined,
            title: l.safetyTitle,
            subtitle: l.safetyBody,
            onTap: () => openPage(context, const SafetyScreen()),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          _AreaTile(
            icon: Icons.cloud_outlined,
            title: l.backup,
            subtitle: s.cloudBackupOn && s.lastCloudBackup != null
                ? l.lastBackup(shortDate(s.lastCloudBackup!, lang))
                : '${l.googleBackup}: ${s.cloudBackupOn ? on : off}',
            onTap: () => go(SettingsPage.backup),
          ),
          _AreaTile(
            icon: Icons.folder_outlined,
            title: l.secFiles,
            subtitle: '${l.exportPdf} · ${l.exportXlsx} · ${l.statementImportShort}',
            onTap: () => go(SettingsPage.files),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          _AreaTile(
            icon: Icons.help_outline,
            title: l.help,
            subtitle: l.helpBody,
            onTap: () => openPage(context, const HelpScreen()),
          ),
          _AreaTile(
            icon: Icons.info_outline,
            title: l.aboutKise,
            subtitle: _version == null ? l.aboutShort : l.versionLabel(_version!),
            onTap: () => go(SettingsPage.about),
          ),
        ],
      ),
    ];
  }

  List<Widget> _general(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    return [
      Group(
        children: [
          _ChoiceTile<String>(
            icon: Icons.translate,
            title: l.language,
            value: lang,
            options: kLanguages,
            onChanged: s.setLanguage,
          ),
          _ChoiceTile<CalendarKind>(
            icon: Icons.calendar_month_outlined,
            title: l.calendar,
            value: s.calendar,
            options: [(CalendarKind.gregorian, l.gregorian), (CalendarKind.ethiopian, l.ethiopian)],
            onChanged: s.setCalendar,
          ),
          _ChoiceTile<ThemeMode>(
            icon: Icons.contrast,
            title: l.appearance,
            value: s.themeMode,
            options: [
              (ThemeMode.system, l.themeSystem),
              (ThemeMode.light, l.themeLight),
              (ThemeMode.dark, l.themeDark),
            ],
            onChanged: s.setThemeMode,
          ),
          _ChoiceTile<int>(
            icon: Icons.today_outlined,
            title: l.homePeriod,
            value: s.homePeriod,
            options: [(0, l.day), (1, l.week), (2, l.monthLabel)],
            onChanged: s.setHomePeriod,
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          SwitchTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: Text(l.hideAmounts),
            value: s.hideAmounts,
            onChanged: (_) => s.toggleHideAmounts(),
          ),
          SwitchTile(
            secondary: const Icon(Icons.swap_horiz),
            title: Text(l.pairTransfers),
            subtitle: Text(l.pairTransfersBody),
            value: s.pairTransfers,
            onChanged: s.setPairTransfers,
          ),
        ],
      ),
    ];
  }

  List<Widget> _privacy(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final passMode = s.mode == ProtectionMode.passphrase;
    Future<void> newPass(String title) async {
      final p = await askNewPassphrase(context, title: title, body: l.modePassphraseBody, action: l.save);
      if (p != null) await _run(() => s.changeProtection(newPassphrase: p));
    }

    return [
      Group(
        children: [
          if (!passMode)
            SwitchTile(
              secondary: const Icon(Icons.fingerprint),
              title: Text(l.appLock),
              subtitle: _canLock ? null : Text(l.appLockNeedsScreenLock),
              value: s.appLock && _canLock,
              onChanged: _canLock ? s.setAppLock : null,
            ),
          SwitchTile(
            secondary: const Icon(Icons.screenshot_monitor_outlined),
            title: Text(l.hideContent),
            value: s.secureWindow,
            onChanged: s.setSecureWindow,
          ),
        ],
      ),
      // A passphrase is no longer offered (nothing to forget); people who set one before can change it
      // or switch back to phone security here.
      if (passMode) ...[
        SectionTitle(l.protection),
        Group(
          children: [
            _ChoiceTile<bool>(
              icon: Icons.key_outlined,
              title: l.protection,
              value: passMode,
              options: [(false, l.modeDevice), (true, l.modePassphrase)],
              onChanged: (v) {
                if (v == passMode) return;
                v ? newPass(l.modePassphrase) : _run(() => s.changeProtection());
              },
            ),
            if (passMode)
              ListTile(
                leading: const Icon(Icons.password),
                title: Text(l.changePassphrase),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => newPass(l.changePassphrase),
              ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _alerts(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    return [
      Group(
        children: [
          SwitchTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l.alerts),
            value: s.alertsOn,
            onChanged: (on) async {
              if (on && !await askSmsAccess(context)) return _snack(l.alertsDenied);
              if (!await s.setAlerts(on)) _snack(l.alertsDenied);
            },
          ),
          if (s.alertsOn)
            SwitchTile(
              secondary: const Icon(Icons.picture_in_picture_alt_outlined),
              title: Text(l.popupCard),
              subtitle: Text(l.popupCardBody),
              value: _popup,
              onChanged: (on) async {
                var now = false;
                if (on) {
                  now = await turnOnPopup(context);
                } else {
                  await Native.setPopup(false);
                }
                if (mounted) setState(() => _popup = now);
              },
            ),
          ListTile(
            leading: Icon(
              _battery ? Icons.battery_full_outlined : Icons.battery_alert_outlined,
              color: _battery ? null : negativeOf(context),
            ),
            title: Text(l.batteryTitle),
            subtitle: Text(_battery ? l.batteryOn : l.batteryOff),
            trailing: _battery ? null : const Icon(Icons.open_in_new),
            onTap: Native.openBatterySettings,
          ),
        ],
      ),
    ];
  }

  List<Widget> _messages(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    return [
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.sms_outlined),
            title: Text(l.messageAccess),
            subtitle: Text(_sms == true ? l.allowed : l.notAllowed),
            trailing: _sms == true
                ? null
                : TextButton(
                    onPressed: () async {
                      final ok = await askSmsAccess(context);
                      if (!mounted) return;
                      setState(() => _sms = ok);
                      if (ok) await s.importNew();
                    },
                    child: Text(l.allowSms),
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: Text(l.rescan),
            onTap: () => _run(() async => _snack(l.rescanDone(await s.importNew()))),
          ),
          SwitchTile(
            secondary: const Icon(Icons.signal_cellular_alt),
            title: Text(l.readPackages),
            subtitle: Text(l.readPackagesBody),
            value: s.isOpen && s.repo.getSetting('read_packages') != '0',
            onChanged: (v) async {
              s.repo.setSetting('read_packages', v ? '1' : '0');
              await s.loadPackages();
              setState(() {});
            },
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.add_business_outlined),
            title: Text(l.findBank),
            subtitle: Text(l.findBankBody),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(context, const BanksScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(l.toCheck),
            trailing: s.unparsedCount + s.reviewCount + s.gapCount > 0
                ? Badge(label: Text('${s.unparsedCount + s.reviewCount + s.gapCount}'))
                : const Icon(Icons.chevron_right),
            onTap: () => openPage(context, const UnrecognisedScreen()),
          ),
          if (s.isOpen && s.repo.taughtFormats.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.school_outlined),
              title: Text(l.taughtFormats),
              subtitle: Text(l.taughtFormatsBody(s.repo.taughtFormats.length)),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l.forgetTaughtTitle),
                    content: Text(l.forgetTaughtBody),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.forget)),
                    ],
                  ),
                );
                if (ok == true) s.mutate((r) => r.forgetTaughtFormats());
              },
            ),
        ],
      ),
    ];
  }

  List<Widget> _backup(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final on = s.cloudBackupOn;
    final (icon, title, body) = !on
        ? (Icons.cloud_off_outlined, l.bkOffTitle, l.bkOffBody)
        : _autoBackup
        ? (Icons.verified_user_outlined, l.bkAutoTitle, l.bkAutoBody)
        : (Icons.key_outlined, l.bkPassTitle, l.bkPassBody);
    final tint = on ? Theme.of(context).colorScheme.primary : negativeOf(context);
    return [
      // One glance: is my data safe, and what do I do on a new phone?
      StatusCard(icon: icon, title: title, body: body, color: tint),
      const SizedBox(height: 12),
      Group(
        children: [
          SwitchTile(
            secondary: const Icon(Icons.cloud_done_outlined),
            title: Text(l.googleBackup),
            subtitle: s.cloudBackupOn && s.lastCloudBackup != null
                ? Text(l.lastBackup(shortDate(s.lastCloudBackup!, lang)))
                : null,
            value: s.cloudBackupOn,
            onChanged: (on) async {
              if (!on) return _run(s.disableCloudBackup);
              if (!await backupLockReady(context)) return;
              await _run(() => s.enableCloudBackup());
              if (mounted) setState(() => _autoBackup = true);
            },
          ),
          if (s.cloudBackupOn)
            ListTile(
              leading: const Icon(Icons.sync),
              title: Text(l.syncNow),
              onTap: () => _run(() async {
                await s.runAutoBackupIfDue(force: true);
                _snack(l.syncQueued);
              }),
            ),
          ListTile(
            leading: const Icon(Icons.manage_accounts_outlined),
            title: Text(l.manageGoogleBackup),
            subtitle: Text(l.manageGoogleBackupBody),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: Native.openBackupSettings,
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.password_outlined),
            title: Text(l.bkPw),
            subtitle: Text(s.hasBackupPassword ? l.bkPwOn : l.bkPwOff),
            trailing: s.hasBackupPassword
                ? TextButton(onPressed: () => _run(s.removeBackupPassword), child: Text(l.turnOff))
                : const Icon(Icons.chevron_right),
            onTap: () => setUpBackupPassword(context),
          ),
          if (s.hasBackupPassword)
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(l.bkNewKey),
              subtitle: Text(l.bkNewKeyBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => renewRecoveryKey(context),
            ),
          StepsTile(icon: Icons.shield_outlined, title: l.bkWho, steps: [l.bkWho1, l.bkWho2, l.bkWho3]),
        ],
      ),
      if (on) ...[
        SectionTitle(l.bkWhereTitle),
        Group(
          children: [
            FutureBuilder<String>(
              future: _cloudPath,
              builder: (context, snap) {
                final f = snap.data == null ? null : File(snap.data!);
                final size = f != null && f.existsSync() ? f.lengthSync() : null;
                return ListTile(
                  leading: const Icon(Icons.phone_android_outlined),
                  title: Text(l.bkWhereLocal),
                  subtitle: Text(
                    [
                      'files/cloud/kise-latest.kise',
                      if (size != null) '${(size / 1024).toStringAsFixed(0)} KB',
                      if (s.lastCloudBackup != null) l.lastBackup(shortDate(s.lastCloudBackup!, lang)),
                    ].join(' · '),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: Text(l.bkWhereGoogle),
              subtitle: Text(l.bkWhereGoogleBody),
            ),
          ],
        ),
        SectionTitle(l.bkHelpTitle),
        // Steps fold away: the page stays short, and they're one tap away when needed.
        Group(
          children: [
            StepsTile(icon: Icons.backup_outlined, title: l.bkHowTitle, steps: [l.bkHow1, l.bkHow2, l.bkHow3]),
            StepsTile(icon: Icons.phonelink_setup, title: l.bkNewPhoneTitle, steps: [l.bkNew1, l.bkNew2, l.bkNew3]),
          ],
        ),
      ],
    ];
  }

  /// Backups to a file or folder, restore, and exports: things done now and then, by hand.
  List<Widget> _files(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    return [
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l.trash),
            subtitle: Text(l.trashRow(s.isOpen ? s.repo.trash().length : 0)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(context, const TrashScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: Text(l.statementImport),
            subtitle: Text(l.statementImportBody),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => importStatementFile(context),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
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
                ? const Icon(Icons.chevron_right)
                : TextButton(onPressed: () => setState(s.disableAutoBackup), child: Text(l.turnOff)),
            onTap: () => _setupAuto(context),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: Text(l.backupNow),
            subtitle: Text(l.backupNowBody),
            onTap: () async {
              if (!await backupLockReady(context, file: true)) return;
              await _run(() async {
                if (await s.backupNow()) _snack(l.backupSaved);
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore),
            title: Text(l.restore),
            subtitle: Text(l.restoreBody),
            onTap: () => _restore(context),
          ),
        ],
      ),
      SectionTitle(l.exportSection),
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l.exportPdf),
            subtitle: Text(l.exportPdfBody),
            onTap: () => _run(() async {
              if (await exportStatement(context, StatementFormat.pdf)) _snack(l.exSaved);
            }),
          ),
          ListTile(
            leading: const Icon(Icons.grid_on_outlined),
            title: Text(l.exportXlsx),
            subtitle: Text(l.exportXlsxBody),
            onTap: () => _run(() async {
              if (await exportStatement(context, StatementFormat.xlsx)) _snack(l.exSaved);
            }),
          ),
          ListTile(
            leading: const Icon(Icons.table_view_outlined),
            title: Text(l.exportCsv),
            onTap: () => _run(() async {
              final lock = await askExportLock(context, zip: true, others: s.txs.any((t) => t.apart));
              if (lock == null) return;
              final csv = transactionsToCsv(
                [for (final t in s.txs) if (lock.others || !t.apart) t],
                categoryName: (id) => s.category(id)?.label(lang) ?? '',
                providerName: providerName,
              );
              final name = 'kise-transactions-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.csv';
              if (await saveExport(name, 'text/csv', utf8.encode(csv), lock)) _snack(l.exSaved);
            }),
          ),
          ListTile(
            leading: const Icon(Icons.data_object),
            title: Text(l.exportJson),
            subtitle: Text(l.exportJsonBody),
            onTap: () => _run(() async {
              final lock = await askExportLock(context, zip: true);
              if (lock == null) return;
              final name = 'kise-export-${DateFormat('yyyyMMdd-HHmm').format(DateTime.now())}.json';
              if (await saveExport(name, 'application/json', s.jsonExport(), lock)) _snack(l.exSaved);
            }),
          ),
        ],
      ),
    ];
  }

  List<Widget> _data(BuildContext context) {
    final l = L.of(context);
    return [
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_outlined),
            title: Text(l.manageAccounts),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(context, const AccountsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l.categories),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openPage(context, const CategoriesScreen()),
          ),
        ],
      ),
    ];
  }

  List<Widget> _about(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
        child: Column(
          children: [
            const KiseLogo(size: 72),
            const SizedBox(height: 12),
            Text(l.appName, style: theme.textTheme.headlineSmall),
            if (_version != null) Text(l.versionLabel(_version!), style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Text(l.aboutBody, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
      Group(
        children: [
          ListTile(
            leading: const Icon(Icons.system_update_outlined),
            title: Text(l.checkUpdates),
            subtitle: Text(_fromPlay ? l.checkUpdatesPlay : l.checkUpdatesBody),
            trailing: const Icon(Icons.open_in_new),
            onTap: Native.openUpdate,
          ),
          ListTile(
            leading: const Icon(Icons.policy_outlined),
            title: Text(l.privacyPolicy),
            subtitle: Text(l.privacyPolicyBody),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => Native.openUrl('https://github.com/SoloAk21/kise/blob/main/PRIVACY.md'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Group(
        children: [
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: negativeOf(context)),
            title: Text(l.eraseAll, style: TextStyle(color: negativeOf(context))),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.eraseAll),
                  content: Text(l.eraseConfirm),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: negativeOf(ctx), foregroundColor: Colors.white),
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
    ];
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
    if (!await backupLockReady(context, file: true) || !context.mounted) return;
    if (toFile) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.backupToDrive),
          content: Text(l.driveHint),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.chooseInDrive)),
          ],
        ),
      );
      if (go != true) return;
    }
    await _run(() async {
      if (await s.enableAutoBackup(days, toFile: toFile)) {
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

/// Every backup is locked with the phone's backup key, which a new phone gets back from Google's
/// end-to-end encrypted phone backup. Without a screen lock that key can't travel, so Kise asks
/// for one (no passphrase). True when backups can go ahead.
/// [file]: a backup file saved by hand or to a folder; a backup password opens that on any phone,
/// so it needs no screen lock.
Future<bool> backupLockReady(BuildContext context, {bool file = false}) async {
  if (file && AppScope.read(context).hasBackupPassword) return true;
  if (await Native.autoBackupOk()) return true;
  if (!context.mounted) return false;
  final l = L.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.backup),
      content: Text(l.backupNeedsLock),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.setScreenLock)),
      ],
    ),
  );
  if (go == true) await Native.openLockSettings();
  return false;
}

/// Restores [bytes] with the phone's backup key, with nothing to type. Only a backup made with a
/// passphrase by an older version asks for that passphrase. False if cancelled.
Future<bool> restoreWithPassphrase(BuildContext context, Uint8List bytes, {bool fromCloud = false}) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  if (await s.restoreWithKey(bytes, fromCloud: fromCloud)) return true;
  if (!context.mounted) return false;
  final locked = BackupCodec.inspect(bytes).locks.isNotEmpty;
  final p = await askPassphrase(
    context,
    title: locked ? l.bkPw : l.backupPassphraseTitle,
    body: locked ? l.bkPwAsk : null,
    action: l.restoreAction,
    check: (p) async {
      try {
        if (locked) return await s.restoreWithPassword(bytes, p) ? null : l.bkPwWrong;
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
  try {
    await _offerCloudRestore(context, s);
  } finally {
    await s.startPendingCloudBackup();
  }
}

Future<void> _offerCloudRestore(BuildContext context, AppState s) async {
  final found = await s.cloudBackupToOffer();
  if (found == null || !context.mounted) return;
  final l = L.of(context);
  // Automatic mode: the key came back with the phone backup, so bring everything back at once.
  if (await s.cloudBackupAutomatic) {
    try {
      if (await s.restoreCloudAutomatically(found.$1) && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.restored)));
        return;
      }
    } catch (_) {}
  }
  if (!context.mounted) return;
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

/// A row on the first Settings page: a round tinted icon, the area's name and how it is set now.
class _AreaTile extends StatelessWidget {
  const _AreaTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });
  final int badge;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    return ListTile(
      minVerticalPadding: 12,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: green.withValues(alpha: 0.14), shape: BoxShape.circle),
        child: Icon(icon, color: green, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: badge > 0
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Badge(label: Text('$badge')),
                const Icon(Icons.chevron_right),
              ],
            )
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// A setting with a few fixed values: shows the current one and opens a sheet to pick another.
class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(current),
      trailing: const Icon(Icons.unfold_more),
      onTap: () async {
        final picked = await showModalBottomSheet<T>(
          context: context,
          showDragHandle: true,
          builder: (ctx) {
            final theme = Theme.of(ctx);
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                    child: Text(title, style: theme.textTheme.titleLarge),
                  ),
                  for (final (v, label) in options)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      title: Text(label, style: TextStyle(fontWeight: v == value ? FontWeight.w600 : FontWeight.w400)),
                      trailing: v == value ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
                      onTap: () => Navigator.pop(ctx, v),
                    ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
        if (picked != null && picked != value) onChanged(picked);
      },
    );
  }
}
