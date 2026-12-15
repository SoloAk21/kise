/// App-wide state: lock/unlock, the open database, cached lists, imports and backups.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'core/analytics/analytics.dart';
import 'core/backup/backup_codec.dart';
import 'core/calendar/calendar.dart';
import 'core/crypto/crypto.dart';
import 'core/model/models.dart';
import 'core/sms/providers.dart';
import 'data/database.dart';
import 'data/repository.dart';
import 'platform/native.dart';
import 'security/key_manager.dart';
import 'ui/theme.dart' show amountsHidden;

// Top-level so the isolate closures capture nothing but their arguments.
Future<Uint8List> _encodeInBackground(Map<String, dynamic> snap, String pass) =>
    Isolate.run(() => BackupCodec.encode(snap, pass));

Future<Map<String, dynamic>> _decodeInBackground(Uint8List bytes, String pass) =>
    Isolate.run(() => BackupCodec.decode(bytes, pass));

Future<Uint8List> _encodeWithKeyInBackground(
        Map<String, dynamic> snap, Uint8List key, Uint8List salt, KdfParams kdf) =>
    Isolate.run(() => BackupCodec.encodeWithKey(snap, key, salt, kdf));

enum Phase { starting, onboarding, locked, ready }

/// Lets [AppState] close every open page when it locks, so no screen with data stays above the lock.
final rootNavigator = GlobalKey<NavigatorState>();

class AndroidKeyWrapper implements KeyWrapper {
  @override
  Future<Uint8List> wrap(Uint8List data) => Native.keystoreWrap(data);
  @override
  Future<Uint8List> unwrap(Uint8List data) => Native.keystoreUnwrap(data);
  @override
  Future<void> reset() => Native.keystoreDelete();
}

class AppState extends ChangeNotifier with WidgetsBindingObserver {
  Phase phase = Phase.starting;
  late KeyManager keys;
  late String _dbPath;
  Repository? _repo;
  Uint8List? _dbKey;
  DateTime? _pausedAt;
  bool busy = false;

  List<Tx> txs = const [];
  List<Account> accounts = const [];
  List<Category> categories = const [];
  List<Budget> budgets = const [];
  List<Goal> goals = const [];
  List<Rule> rules = const [];
  List<RecurringItem> recurring = const [];
  int unparsedCount = 0;

  /// Overall monthly spending cap (all categories), or null.
  double? spendingCap;

  Repository get repo => _repo!;

  /// False while locked. Pages that read the database in build check this first: a page can still be
  /// animating closed for a frame after the lock.
  bool get isOpen => _repo != null;
  Locale? get locale {
    if (phase == Phase.onboarding || !keys.exists) return _onboardingLocale;
    final l = keys.load().lang;
    return l == null ? null : Locale(l);
  }

  Locale? _onboardingLocale;

  ProtectionMode get mode => keys.load().mode;
  bool get appLock => keys.load().appLock;
  bool get secureWindow => keys.load().secureWindow;

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    _dbPath = await Native.databasePath();
    keys = KeyManager(AndroidKeyWrapper(), File('${File(_dbPath).parent.path}/kise_keys.json'));
    if (!keys.exists) {
      await Native.deleteDatabaseFiles(); // A database without its key is unreadable anyway.
      await Native.setSecureWindow(true);
      phase = Phase.onboarding;
    } else {
      await Native.setSecureWindow(secureWindow);
      phase = Phase.locked;
      if (mode == ProtectionMode.device && !appLock) await unlockDevice(skipPrompt: true);
    }
    notifyListeners();
  }

  void setOnboardingLocale(Locale? l) {
    _onboardingLocale = l;
    notifyListeners();
  }

  // ---------------------------------------------------------------- lifecycle
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final s = state;
    if (s == AppLifecycleState.paused) _pausedAt = DateTime.now();
    if (s == AppLifecycleState.resumed && phase == Phase.ready) {
      final away = _pausedAt == null ? Duration.zero : DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
      final needsLock = appLock || mode == ProtectionMode.passphrase;
      if (needsLock && away > const Duration(seconds: 60)) {
        lock();
      } else {
        importNew().then((_) => runAutoBackupIfDue());
      }
    }
  }

  void lock() {
    rootNavigator.currentState?.popUntil((r) => r.isFirst);
    final repo = _repo, key = _dbKey;
    _repo = null;
    _dbKey = null;
    try {
      repo?.close();
    } finally {
      if (key != null) wipe(key);
    }
    txs = const [];
    accounts = const [];
    budgets = const [];
    goals = const [];
    rules = const [];
    recurring = const [];
    unparsedCount = 0;
    _categoryById = const {};
    _accountById = const {};
    _detected = null;
    _people = null;
    spendingCap = null;
    phase = Phase.locked;
    notifyListeners();
  }

  // ---------------------------------------------------------------- setup / unlock
  Future<void> finishOnboarding({String? passphrase, required bool appLock}) async {
    final key = await keys.create(passphrase: passphrase, appLock: appLock, lang: _onboardingLocale?.languageCode);
    _open(key);
  }

  /// Device mode: optional biometric prompt, then the Keystore unwraps K_db.
  Future<bool> unlockDevice({bool skipPrompt = false, String title = '', String subtitle = ''}) async {
    if (!skipPrompt && appLock && await Native.canAuthenticate()) {
      if (!await Native.authenticate(title, subtitle)) return false;
    }
    _open(await keys.unlock());
    return true;
  }

  Future<bool> unlockPassphrase(String passphrase) async {
    try {
      _open(await keys.unlock(passphrase: passphrase));
      return true;
    } on WrongPassphraseException {
      return false;
    }
  }

  void _open(Uint8List key) {
    final own = Uint8List.fromList(key); // Our own writable copy, so lock() can zero it.
    wipe(key);
    _dbKey = own;
    _repo = Repository(openDatabaseRecovering(_dbPath, own))..seedIfEmpty();
    phase = Phase.ready;
    reload();
    importNew().then((_) => runAutoBackupIfDue());
  }

  // ---------------------------------------------------------------- data
  void reload() {
    final r = _repo;
    if (r == null) return;
    txs = r.transactions();
    accounts = r.accounts();
    categories = r.categories();
    budgets = r.budgets();
    goals = r.goals();
    rules = r.rules();
    recurring = r.recurring();
    unparsedCount = r.unparsed().length;
    _categoryById = {for (final c in categories) c.id: c};
    _accountById = {for (final a in accounts) a.id: a};
    _detected = null;
    _people = null;
    spendingCap = double.tryParse(r.getSetting('spending_cap') ?? '');
    amountsHidden = r.getSetting('hide_amounts') == '1';
    activeCalendar = r.getSetting('calendar') == 'ethiopian' ? CalendarKind.ethiopian : CalendarKind.gregorian;
    notifyListeners();
  }

  Map<int, Category> _categoryById = const {};
  Map<int, Account> _accountById = const {};

  Category? category(int? id) => id == null ? null : _categoryById[id];

  // Derived figures that scan every transaction, computed once per data change instead of on every build.
  List<Recurring>? _detected;
  List<PersonSummary>? _people;
  List<Recurring> get detectedRecurring => _detected ??= detectRecurring(txs);
  List<PersonSummary> get peopleSummary => _people ??= people(txs);

  /// Accounts with a known balance, largest first.
  List<Account> get fundedAccounts =>
      accounts.where((a) => a.balance != null).toList()..sort((a, b) => b.balance!.compareTo(a.balance!));

  /// Sum of every known balance.
  double get netWorth => accounts.fold(0, (t, a) => t + (a.balance ?? 0));

  /// Latest known balance per visible account.
  Map<int, double> get balances => {for (final a in accounts) if (a.balance != null) a.id: a.balance!};

  bool get hideAmounts => amountsHidden;

  void toggleHideAmounts() {
    amountsHidden = !amountsHidden;
    _repo?.setSetting('hide_amounts', amountsHidden ? '1' : '0');
    notifyListeners();
  }

  CalendarKind get calendar => activeCalendar;

  void setCalendar(CalendarKind c) {
    activeCalendar = c;
    _repo?.setSetting('calendar', c.name);
    notifyListeners();
  }

  void setSpendingCap(double? cap) {
    final r = _repo;
    if (r == null) return;
    if (cap == null || cap <= 0) {
      r.deleteSetting('spending_cap');
    } else {
      r.setSetting('spending_cap', cap.toStringAsFixed(2));
    }
    reload();
  }

  /// Sets the cash account's balance after the person counted their notes.
  void setCashBalance(double amount) {
    final r = _repo;
    if (r == null) return;
    final id = r.accountFor('cash', null);
    r.updateAccount(id, balance: amount, hidden: false);
    reload();
  }

  Account? account(int? id) => id == null ? null : _accountById[id];

  /// Reads new bank SMS (if permitted) and stores them. Returns how many were added.
  Future<int> importNew() async {
    if (_repo == null || busy) return 0;
    if (!await Native.hasSmsPermission()) return 0;
    busy = true;
    notifyListeners();
    try {
      final msgs = await Native.readSms(sinceId: repo.lastSmsId, senders: allSenderAliases());
      final res = repo.importSms(msgs);
      reload();
      return res.added;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void mutate(void Function(Repository r) f) {
    f(repo);
    reload();
  }

  // ---------------------------------------------------------------- settings
  Future<void> setLanguage(String? code) async {
    keys.savePrefs(lang: code ?? '');
    notifyListeners();
  }

  Future<void> setAppLock(bool on) async {
    keys.savePrefs(appLock: on);
    notifyListeners();
  }

  Future<void> setSecureWindow(bool on) async {
    keys.savePrefs(secureWindow: on);
    await Native.setSecureWindow(on);
    notifyListeners();
  }

  Future<void> changeProtection({String? newPassphrase}) async {
    await keys.rewrap(_dbKey!, newPassphrase: newPassphrase);
    notifyListeners();
  }

  // ---------------------------------------------------------------- backups
  Future<bool> backupNow(String passphrase) async {
    final snap = repo.snapshot();
    final bytes = await _encodeInBackground(snap, passphrase);
    final name = 'kise-${_stamp(DateTime.now())}.kise';
    return Native.saveFile(name, 'application/octet-stream', bytes);
  }

  /// Returns the backup's header so the UI can show its date; null if cancelled.
  Future<(Uint8List, BackupInfo)?> pickBackup() async {
    final bytes = await Native.openFile();
    if (bytes == null) return null;
    return (bytes, BackupCodec.inspect(bytes));
  }

  Future<void> restore(Uint8List bytes, String passphrase) async {
    final snap = await _decodeInBackground(bytes, passphrase);
    repo.restore(snap);
    reload();
  }

  String? get autoBackupFolder => _repo?.getSetting('auto_backup_uri');
  int get autoBackupDays => int.tryParse(_repo?.getSetting('auto_backup_days') ?? '') ?? 7;
  DateTime? get lastAutoBackup => DateTime.tryParse(_repo?.getSetting('last_auto_backup') ?? '');

  Future<bool> enableAutoBackup(String passphrase, int days) async {
    final uri = await Native.pickFolder();
    if (uri == null) return false;
    final salt = randomBytes(16);
    const kdf = KdfParams.standard;
    final key = await deriveKeyBytes(passphrase, salt, kdf);
    repo
      ..setSetting('auto_backup_uri', uri)
      ..setSetting('auto_backup_days', '$days')
      ..setSetting('auto_backup_key', base64Encode(key))
      ..setSetting('auto_backup_salt', base64Encode(salt))
      ..setSetting('auto_backup_kdf', jsonEncode(kdf.toJson()))
      ..setSetting('last_auto_backup', '');
    wipe(key);
    await runAutoBackupIfDue(force: true);
    notifyListeners();
    return true;
  }

  void disableAutoBackup() {
    for (final k in ['auto_backup_uri', 'auto_backup_key', 'auto_backup_salt', 'auto_backup_kdf']) {
      repo.deleteSetting(k);
    }
    notifyListeners();
  }

  Future<void> runAutoBackupIfDue({bool force = false}) async {
    final r = _repo;
    if (r == null) return;
    final uri = r.getSetting('auto_backup_uri');
    final keyB64 = r.getSetting('auto_backup_key');
    if (uri == null || keyB64 == null) return;
    final last = DateTime.tryParse(r.getSetting('last_auto_backup') ?? '');
    if (!force && last != null && DateTime.now().difference(last).inDays < autoBackupDays) return;
    try {
      final bytes = await _encodeWithKeyInBackground(
        r.snapshot(),
        base64Decode(keyB64),
        base64Decode(r.getSetting('auto_backup_salt')!),
        KdfParams.fromJson(jsonDecode(r.getSetting('auto_backup_kdf')!) as Map<String, dynamic>),
      );
      await Native.writeToFolder(uri, 'kise-auto-${_stamp(DateTime.now())}.kise', bytes);
      r.setSetting('last_auto_backup', DateTime.now().toIso8601String());
      notifyListeners();
    } catch (_) {
      // Folder removed or permission revoked: the settings screen shows the stale date.
    }
  }

  /// Plain, unencrypted JSON of everything except security settings. The UI warns first.
  Future<bool> exportJson() {
    final json = const JsonEncoder.withIndent('  ').convert(repo.snapshot());
    return Native.saveFile('kise-export-${_stamp(DateTime.now())}.json', 'application/json',
        Uint8List.fromList(utf8.encode(json)));
  }

  Future<bool> exportCsv(String csv) =>
      Native.saveFile('kise-transactions-${_stamp(DateTime.now())}.csv', 'text/csv', Uint8List.fromList(utf8.encode(csv)));

  Future<void> eraseEverything() async {
    _repo?.close();
    _repo = null;
    await Native.deleteDatabaseFiles();
    await keys.destroy();
    if (_dbKey != null) wipe(_dbKey!);
    _dbKey = null;
    txs = const [];
    accounts = const [];
    _categoryById = const {};
    _accountById = const {};
    _detected = null;
    _people = null;
    phase = Phase.onboarding;
    notifyListeners();
  }

  static String _stamp(DateTime d) =>
      '${d.year}${_pad(d.month)}${_pad(d.day)}-${_pad(d.hour)}${_pad(d.minute)}';
  static String _pad(int v) => v.toString().padLeft(2, '0');
}
