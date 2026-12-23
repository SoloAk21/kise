/// App-wide state: lock/unlock, the open database, cached lists, imports and backups.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'core/languages.dart';
import 'core/analytics/analytics.dart';
import 'core/analytics/balance_check.dart';
import 'core/analytics/unfiled.dart';
import 'core/backup/backup_codec.dart';
import 'core/calendar/calendar.dart';
import 'core/crypto/crypto.dart';
import 'core/model/models.dart';
import 'core/owner_name.dart';
import 'core/sms/providers.dart';
import 'core/sms/telecom.dart';
import 'data/balance_repair.dart';
import 'data/filing.dart';
import 'data/database.dart';
import 'data/repository.dart';
import 'l10n/app_localizations.dart';
import 'platform/native.dart';
import 'security/key_manager.dart';
import 'ui/resume.dart';
import 'ui/theme.dart' show amountsHidden, money, timeOnly;

// Top-level so the isolate closures capture nothing but their arguments.
Future<Uint8List> _encodeInBackground(Map<String, dynamic> snap, String pass, List<BackupLock> locks) =>
    Isolate.run(() => BackupCodec.encode(snap, pass, locks: locks));

Future<String?> _secretInBackground(Uint8List bytes, String typed) =>
    Isolate.run(() => BackupCodec.secretFor(bytes, typed));

Future<List<BackupLock>> _makeLocks(String password, String recovery, String secret) => Isolate.run(
  () async => [
    await BackupLock.seal(BackupLock.password, password, secret),
    await BackupLock.seal(BackupLock.recovery, recovery, secret),
  ],
);

Future<Map<String, dynamic>> _decodeInBackground(Uint8List bytes, String pass) =>
    Isolate.run(() => BackupCodec.decode(bytes, pass));

Future<Uint8List> _encodeWithKeyInBackground(
  Map<String, dynamic> snap,
  Uint8List key,
  Uint8List salt,
  KdfParams kdf,
  List<BackupLock> locks,
) => Isolate.run(() => BackupCodec.encodeWithKey(snap, key, salt, kdf, locks: locks));

enum Phase { starting, onboarding, locked, ready, unreadable }

/// The key that opens the database is gone or damaged (see [AppState.unreadableForGood]).
class _KeyLost implements Exception {}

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

  /// Tests give the state a database without going through the lock screen and the Keystore.
  @visibleForTesting
  void useRepository(Repository repo) {
    _repo = repo;
    reload();
  }

  Uint8List? _dbKey;
  DateTime? _pausedAt;
  bool busy = false;

  List<Tx> txs = const [];
  List<Account> accounts = const [];
  List<Category> categories = const [];
  List<Budget> budgets = const [];
  List<Goal> goals = const [];
  List<Loan> loans = const [];
  List<Circle> circles = const [];
  List<Rule> rules = const [];
  List<RecurringItem> recurring = const [];
  int unparsedCount = 0;

  /// Transactions the parser was not sure about, waiting for a look.
  int reviewCount = 0;

  /// Overall monthly spending cap (all categories), or null.
  double? spendingCap;

  Repository get repo => _repo!;

  /// False while locked. Pages that read the database in build check this first: a page can still be
  /// animating closed for a frame after the lock.
  bool get isOpen => _repo != null;
  Locale? get locale {
    if (phase == Phase.onboarding || !keys.exists) return _onboardingLocale;
    final l = keys.tryLoad()?.lang;
    return l == null ? null : Locale(l);
  }

  Locale? _onboardingLocale;

  /// Light, dark or the phone's setting (the default).
  ThemeMode get themeMode {
    if (!keys.exists) return ThemeMode.system;
    return switch (keys.tryLoad()?.theme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void setThemeMode(ThemeMode m) {
    keys.savePrefs(theme: m == ThemeMode.system ? '' : m.name);
    notifyListeners();
  }

  ProtectionMode get mode => keys.load().mode;
  bool get appLock => keys.load().appLock;
  bool get secureWindow => keys.load().secureWindow;

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    // A bank SMS arrived while the app is open: show it at once.
    Native.onSmsChanged(() {
      if (phase == Phase.ready) importNew().then((_) => runAutoBackupIfDue());
    });
    _dbPath = await Native.databasePath();
    keys = KeyManager(AndroidKeyWrapper(), File('${File(_dbPath).parent.path}/kise_keys.json'));
    if (!keys.exists) {
      await Native.deleteDatabaseFiles(); // A database without its key is unreadable anyway.
      await Native.setSecureWindow(true);
      phase = Phase.onboarding;
    } else if (keys.tryLoad() == null) {
      await Native.setSecureWindow(true);
      _cannotOpen(forGood: true); // The key file itself is damaged.
    } else {
      await Native.setSecureWindow(secureWindow);
      phase = Phase.locked;
      if (mode == ProtectionMode.device && !appLock) await unlockDevice(skipPrompt: true);
    }
    notifyListeners();
  }

  /// On [Phase.unreadable]: true when the key is lost, so only starting again helps; false when
  /// opening failed for another reason and the data may be fine.
  bool unreadableForGood = false;

  void _cannotOpen({required bool forGood}) {
    _repo = null;
    if (_dbKey != null) wipe(_dbKey!);
    _dbKey = null;
    unreadableForGood = forGood;
    phase = Phase.unreadable;
    notifyListeners();
  }

  /// "Try again" on the page for data that would not open.
  Future<void> retryOpen() async {
    if (keys.tryLoad() == null) return _cannotOpen(forGood: true);
    phase = Phase.locked;
    notifyListeners();
    if (mode == ProtectionMode.device && !appLock) await unlockDevice(skipPrompt: true);
  }

  /// "Start again": removes the data that cannot be opened and goes back to setup. The Google
  /// backup file and its key stay, so setup offers to bring everything back from them.
  Future<void> startOver() async {
    await Native.deleteDatabaseFiles();
    await keys.destroy();
    phase = Phase.onboarding;
    notifyListeners();
  }

  /// Unwraps the key and opens the database; anything that fails leads to a page that says so
  /// instead of an endless spinner. A wrong passphrase is the caller's to handle.
  Future<bool> _unlockAndOpen({String? passphrase}) async {
    try {
      final Uint8List key;
      try {
        key = await keys.unlock(passphrase: passphrase);
      } on PlatformException {
        throw _KeyLost(); // The Keystore no longer has, or refuses, the key that wraps ours.
      }
      _open(key);
      return true;
    } on WrongPassphraseException {
      rethrow;
    } on _KeyLost {
      _cannotOpen(forGood: true);
    } on WrongKeyException {
      _cannotOpen(forGood: true);
    } catch (_) {
      _cannotOpen(forGood: false);
    }
    return false;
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
      // A negative time away means the phone's clock was turned back: lock then too.
      if (needsLock && (away > const Duration(seconds: 60) || away.isNegative)) {
        lock();
      } else {
        importNew().then((_) => runAutoBackupIfDue());
      }
    }
  }

  void lock() {
    Resume.save(); // Before the pages close, so unlocking can reopen them.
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
    loans = const [];
    circles = const [];
    rules = const [];
    recurring = const [];
    unparsedCount = 0;
    _categoryById = const {};
    _accountById = const {};
    _detected = null;
    _people = null;
    _health = null;
    _gaps = null;
    _unfiled = null;
    _owner = null;
    spendingCap = null;
    phase = Phase.locked;
    notifyListeners();
  }

  // ---------------------------------------------------------------- setup / unlock
  /// [autoBackup]: Google backup with a generated key that travels in the end-to-end encrypted
  /// phone backup, so there is nothing to remember. Otherwise [backupPassphrase] locks it.
  Future<void> finishOnboarding({
    String? passphrase,
    required bool appLock,
    bool? alerts,
    String? backupPassphrase,
    bool autoBackup = false,
  }) async {
    _setupAlerts = alerts;
    _pendingCloudPass = backupPassphrase;
    _pendingCloudAuto = autoBackup;
    final key = await keys.create(passphrase: passphrase, appLock: appLock, lang: _onboardingLocale?.languageCode);
    _justSetUp = true;
    _open(key);
  }

  /// Device mode: optional biometric prompt, then the Keystore unwraps K_db.
  Future<bool> unlockDevice({bool skipPrompt = false, String title = '', String subtitle = ''}) async {
    if (!skipPrompt && appLock && await Native.canAuthenticate()) {
      if (!await Native.authenticate(title, subtitle)) return false;
    }
    return _unlockAndOpen();
  }

  Future<bool> unlockPassphrase(String passphrase) async {
    try {
      await _unlockAndOpen(passphrase: passphrase);
      return true;
    } on WrongPassphraseException {
      return false;
    }
  }

  void _open(Uint8List key) {
    final own = Uint8List.fromList(key); // Our own writable copy, so lock() can zero it.
    wipe(key);
    _dbKey = own;
    _repo = Repository(openDatabaseRecovering(_dbPath, own))
      ..seedIfEmpty()
      ..reconcile();
    phase = Phase.ready;
    reload();
    importNew().then((_) => runAutoBackupIfDue());
    _firstRunAlerts().then((_) => syncAlerts());
  }

  /// Shows [r] without keys, files or a phone, for screen tests.
  @visibleForTesting
  void openForTest(Repository r) {
    _repo = r;
    phase = Phase.ready;
    reload();
  }

  // ---------------------------------------------------------------- data
  void reload() {
    final r = _repo;
    if (r == null) return;
    setCustomSenders(_customPairs(r));
    txs = r.transactions();
    accounts = r.accounts();
    categories = r.categories();
    budgets = r.budgets();
    goals = r.goals();
    loans = r.loans();
    circles = r.circles();
    rules = r.rules();
    recurring = r.recurring();
    unparsedCount = r.unparsed().length;
    reviewCount = txs.where((t) => t.needsReview && !t.excluded).length;
    _categoryById = {for (final c in categories) c.id: c};
    _accountById = {for (final a in accounts) a.id: a};
    _detected = null;
    _people = null;
    _health = null;
    _gaps = null;
    _unfiled = null;
    _owner = null;
    spendingCap = double.tryParse(r.getSetting('spending_cap') ?? '');
    amountsHidden = r.getSetting('hide_amounts') == '1';
    activeCalendar = r.getSetting('calendar') == 'ethiopian' ? CalendarKind.ethiopian : CalendarKind.gregorian;
    _syncWidget();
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

  List<Unfiled>? _unfiled;

  /// Payments with no real category yet, one entry per payee.
  List<Unfiled> get toFile => _unfiled ??= unfiled(
    txs,
    categories: categories,
    recurring: detectedRecurring,
    now: DateTime.now(),
    answered: repo.chosenCategories().keys.toSet(),
  );

  /// Whether to offer [toFile] on Home: once a week, never after each payment.
  bool get fileThisWeek {
    if (toFile.isEmpty) return false;
    final seen = int.tryParse(repo.getSetting(_filedSeen) ?? '');
    return seen == null || DateTime.now().millisecondsSinceEpoch - seen >= 7 * Duration.millisecondsPerDay;
  }

  static const _filedSeen = 'to_file_seen_at';
  void toFileSeen() => mutate((r) => r.setSetting(_filedSeen, '${DateTime.now().millisecondsSinceEpoch}'));

  Map<int, BalanceHealth>? _health;
  List<BalanceGap>? _gaps;

  /// How each of the person's bank and wallet balances follows from its messages.
  Map<int, BalanceHealth> get balanceHealth => _health ??= () {
    final events = <int, List<BalanceEvent>>{
      for (final a in accounts)
        if (!a.apart && a.providerId != 'cash') a.id: [],
    };
    for (final t in txs.reversed) {
      events[t.accountId]?.add(BalanceEvent.of(t)); // [txs] is newest first.
    }
    return {for (final e in events.entries) e.key: checkBalances(e.key, e.value)};
  }();

  /// Money that moved without a message, with its likely cause, newest first. Without the ones the
  /// person chose to leave.
  List<BalanceGap> get balanceGaps => _gaps ??= () {
    final r = _repo;
    if (r == null) return const <BalanceGap>[];
    final open = [
      for (final h in balanceHealth.values)
        for (final g in h.gaps)
          if (!r.gapLeft(g)) g,
    ]..sort((a, b) => b.to.compareTo(a.to));
    if (open.isEmpty) return open;
    final unread = r.unparsed();
    return [
      for (final g in open)
        explainGap(
          g,
          providerId: account(g.accountId)!.providerId,
          wallet: providerById(account(g.accountId)!.providerId)?.isWallet ?? false,
          unread: unread,
          all: txs,
        ),
    ];
  }();

  /// The ones worth a line on Home: recent, and not small charges or interest.
  int get gapCount {
    final since = DateTime.now().subtract(const Duration(days: 45));
    return balanceGaps.where((g) => !g.quiet && g.to.isAfter(since)).length;
  }

  /// When the person last typed the balance of [accountId] themselves.
  DateTime? balanceTypedAt(int accountId) {
    final at = int.tryParse(repo.getSetting('anchor_$accountId')?.split('|').last ?? '');
    return at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
  }

  /// Accounts with a known balance, largest first.
  List<Account> get fundedAccounts =>
      accounts.where((a) => a.balance != null && a.inTotal && !a.apart).toList()
        ..sort((a, b) => b.balance!.compareTo(a.balance!));

  /// Sum of every known balance on the person's own and joint accounts that count in net worth.
  /// Of a joint account, only the person's share.
  double get netWorth =>
      accounts.fold(0, (t, a) => t + (a.inTotal && !a.apart ? (a.balance ?? 0) * shareOf(a) / 100 : 0));

  /// How much of a joint account's balance is the person's, in percent.
  int shareOf(Account a) => a.whose != Whose.joint
      ? 100
      : (int.tryParse(_repo?.getSetting('acct_share_${a.id}') ?? '') ?? 100).clamp(1, 100);

  void setShare(int id, int percent) => mutate(
    (r) => percent == 100 ? r.deleteSetting('acct_share_$id') : r.setSetting('acct_share_$id', '$percent'),
  );

  /// What open loans change: money people still owe the person, less what they still owe others.
  /// Zero when there are none.
  double get loansBalance => loans.fold(0, (t, x) => t + (x.side == LoanSide.lent ? x.left : -x.left));

  /// Latest known balance per visible account.
  Map<int, double> get balances => {
    for (final a in accounts)
      if (a.balance != null) a.id: a.balance!,
  };

  bool get hideAmounts => amountsHidden;

  void toggleHideAmounts() {
    amountsHidden = !amountsHidden;
    _repo?.setSetting('hide_amounts', amountsHidden ? '1' : '0');
    syncAlerts();
    notifyListeners();
  }

  // ---------------------------------------------------------------- SMS alerts
  bool get alertsOn => _repo?.getSetting('alerts') == '1';

  /// Alerts are on from the start: ask for the notification permission once, after setup.
  Future<void> _firstRunAlerts() async {
    final r = _repo;
    if (r == null || r.getSetting('alerts') != null) return;
    // Setup already asked: keep the answer ("Not now" leaves alerts off).
    r.setSetting('alerts', _setupAlerts == false ? '0' : '1');
    r.setSetting('popup_asked', '1');
    r.setSetting('installed_at', '${DateTime.now().millisecondsSinceEpoch}');
    if (_setupAlerts != null) return;
    if (await Native.hasSmsPermission()) await Native.requestAlertPermissions();
  }

  bool? _setupAlerts;

  /// Which period the Home summary opens on: 0 day, 1 week, 2 month.
  int get homePeriod => int.tryParse(_repo?.getSetting('home_period') ?? '') ?? 2;
  void setHomePeriod(int p) {
    repo.setSetting('home_period', '$p');
    notifyListeners();
  }

  bool get pairTransfers => _repo?.getSetting('pair_transfers') != '0';
  void setPairTransfers(bool on) {
    repo.setSetting('pair_transfers', on ? '1' : '0');
    notifyListeners();
  }

  /// The name on the profile: the one the person typed, or else the name their banks greet them
  /// with (see core/owner_name.dart). Stays in the encrypted database on this phone.
  String? get profileName => typedName ?? detectedName;

  String? get typedName {
    final n = _repo?.getSetting('profile_name')?.trim();
    return n == null || n.isEmpty ? null : n;
  }

  /// The person's name as their bank and wallet messages give it, or null.
  String? get detectedName {
    // A business's or someone else's account greets them, not the person.
    final n = _owner ??= ownerName(txs.where((t) => !t.apart)) ?? '';
    return n.isEmpty ? null : n;
  }

  String? _owner;

  /// The whole account number the person typed for account [id]; bank messages only show the last
  /// digits. Kept in the encrypted database like everything else.
  String? accountNumber(int id) => _repo?.getSetting('acct_number_$id');

  /// The fullest form of the number the bank's messages showed, "100012**4669" (digits, * hidden).
  String accountSeen(int id) => _repo?.getSetting('acct_seen_$id') ?? '';

  void setAccountNumber(int id, String number) {
    final n = number.replaceAll(RegExp(r'\s'), '');
    n.isEmpty ? repo.deleteSetting('acct_number_$id') : repo.setSetting('acct_number_$id', n);
    notifyListeners();
  }

  /// The name to print on account [a]'s card: one typed for it; else, for the person's own or a
  /// joint account, the profile name; for a business's or someone else's, the name its messages greet.
  String? holderName(Account a) {
    final typed = _repo?.getSetting('acct_holder_${a.id}')?.trim();
    if (typed != null && typed.isNotEmpty) return typed;
    if (a.whose == Whose.mine || a.whose == Whose.joint) return profileName;
    for (final t in txs) {
      if (t.accountId != a.id || t.raw == null) continue;
      final g = greetingName(t.raw!);
      if (g != null) return g.join(' ');
    }
    return null;
  }

  /// Saves the name on account [a]'s card. For the person's own account it is their profile name.
  void setHolderName(Account a, String name) {
    if (a.whose == Whose.mine) return setProfileName(name);
    final n = name.trim();
    n.isEmpty ? repo.deleteSetting('acct_holder_${a.id}') : repo.setSetting('acct_holder_${a.id}', n);
    notifyListeners();
  }

  /// The person's own choice: kept, and never guessed over again.
  void setWhose(int id, Whose whose) {
    repo.setSetting('whose_by_user_$id', '1');
    repo.deleteSetting('whose_auto_$id');
    repo.deleteSetting('whose_ask_$id');
    whoseQuestions = [for (final q in whoseQuestions) if (q.$1.id != id) q];
    mutate((r) => r.updateAccount(id, whose: whose));
  }

  /// The person's accounts whose messages never say a name ("Dear Customer"): one opened by someone
  /// else with this phone's number looks exactly like the person's own, so Kise counts it but marks
  /// it once to be confirmed.
  List<Account> get unnamedAccounts => _unnamed;
  List<Account> _unnamed = const [];

  /// Kise filed the account right: keep it so, and don't mark it again.
  void confirmWhose(int id) {
    repo.setSetting('whose_by_user_$id', '1');
    repo.deleteSetting('whose_auto_$id');
    repo.deleteSetting('whose_ask_$id');
    whoseQuestions = [for (final q in whoseQuestions) if (q.$1.id != id) q];
    notifyListeners();
  }

  /// Confirmed as the person's own: not marked again.
  void confirmMine(Iterable<Account> list) {
    for (final a in list) {
      repo.setSetting('whose_ok_${a.id}', '1');
    }
    _unnamed = const [];
    notifyListeners();
  }

  /// Removes someone else's account and stops reading its messages (see [Repository.dropAccount]).
  Future<void> dropAccount(int id) async {
    whoseQuestions = [for (final q in whoseQuestions) if (q.$1.id != id) q];
    mutate((r) => r.dropAccount(id));
    await syncAlerts();
    await runAutoBackupIfDue(force: true); // The newest backup must not keep what was just removed.
  }

  Future<void> readDroppedAgain(String provider, String key) async {
    repo.readDroppedAgain(provider, key);
    await syncAlerts();
    notifyListeners();
    await importNew();
  }

  /// Kise set this account's "whose" from its messages; the person hasn't chosen.
  bool whoseAuto(int id) =>
      _repo?.getSetting('whose_auto_$id') == '1' || _repo?.getSetting('whose_ask_$id') == '1';

  /// Accounts Kise filed as someone else's or joint without being sure, with the name they greet.
  /// They are already filed; Wallets only marks them until the person confirms or changes it.
  List<(Account, String)> whoseQuestions = const [];

  /// Reads each account's greetings and sets what they make plain: a company greeted
  /// ("Dear ABC TRADING PLC") is a business account, two people greeted is a joint one, and
  /// another person greeted is someone else's. Accounts the person set are left alone.
  void autoWhose() {
    final r = _repo;
    if (r == null) return;
    final raws = <int, List<String>>{};
    for (final t in txs) {
      final id = t.accountId, raw = t.raw;
      if (id == null || raw == null || t.manual || !raw.contains('Dear')) continue;
      final list = raws.putIfAbsent(id, () => []);
      if (list.length < 40) list.add(raw);
    }
    // Banks write names in Latin letters: a name typed in Ge'ez can't be compared with them.
    final typed = typedName?.split(' ').first;
    final latinTyped = typed != null && RegExp(r'^[A-Za-z]').hasMatch(typed);
    final owner = latinTyped
        ? typed
        : (typed == null ? null : greetedLike(typed, raws.values.expand((e) => e))) ?? detectedName?.split(' ').first;
    final full = (latinTyped ? typedName : detectedName)?.split(' ') ?? const [];
    final father = full.length > 1 && owner != null && sameFirstName(full.first, owner) ? full[1] : null;
    // Messages that greet someone else (a friend's SIM in this phone) leave the person's accounts first.
    if (owner != null && r.splitForeign(owner)) {
      _owner = null;
      reload();
      return autoWhose();
    }
    final asks = <(Account, String)>[];
    var changed = false;
    for (final a in accounts) {
      if (a.providerId == 'cash' || r.getSetting('whose_by_user_${a.id}') == '1') continue;
      final mine = raws[a.id];
      if (mine == null) continue;
      final guess = guessWhose(mine, owner, father);
      final set = switch (guess) {
        WhoseGuess.business => Whose.business,
        WhoseGuess.joint => Whose.joint,
        _ => null,
      };
      final asked = r.getSetting('whose_ask_${a.id}') == '1';
      if (set != null && (a.whose == Whose.mine || asked)) {
        r.updateAccount(a.id, whose: set);
        r.setSetting('whose_auto_${a.id}', '1');
        r.deleteSetting('whose_ask_${a.id}');
        changed = true;
      } else if (guess == WhoseGuess.someoneElse && (a.whose == Whose.mine || asked)) {
        final name = greetedName(mine);
        if (name != null) asks.add((a, name));
      }
    }
    // If every account that greets anyone greets someone else, it is the name Kise has that is wrong.
    final greeting = accounts.where((a) => raws.containsKey(a.id) && greetedName(raws[a.id]!) != null).length;
    final filed = asks.length >= greeting ? const <(Account, String)>[] : asks;
    // An account that greets someone else is filed as theirs, out of the person's figures. It comes
    // back by itself if the messages no longer say so (Kise had the person's name wrong).
    final open = {for (final q in filed) q.$1.id};
    for (final a in accounts) {
      final asked = r.getSetting('whose_ask_${a.id}') == '1';
      if (asked == open.contains(a.id) || r.getSetting('whose_by_user_${a.id}') == '1') continue;
      if (asked) {
        r.deleteSetting('whose_ask_${a.id}');
        // Turned into a joint or business account above: that stands.
        if (a.whose == Whose.other) r.updateAccount(a.id, whose: Whose.mine);
      } else {
        r.setSetting('whose_ask_${a.id}', '1');
        r.updateAccount(a.id, whose: Whose.other);
      }
      changed = true;
    }
    final banks = accounts.where((a) => a.providerId != 'cash').toList();
    final heard = {for (final t in txs) if (!t.manual && t.raw != null) t.accountId};
    _unnamed = banks.length < 2
        ? const []
        : [
            for (final a in banks)
              if (a.whose == Whose.mine &&
                  heard.contains(a.id) &&
                  greetedName(raws[a.id] ?? const []) == null &&
                  r.getSetting('whose_by_user_${a.id}') != '1' &&
                  r.getSetting('whose_ok_${a.id}') != '1')
                a,
          ];
    if (changed) reload();
    whoseQuestions = [
      for (final a in accounts)
        if (whoseAuto(a.id) && r.getSetting('whose_by_user_${a.id}') != '1')
          if (_doubt(a, raws[a.id] ?? const [], owner) case final name?) (a, name),
    ];
    if (!changed || whoseQuestions.isNotEmpty) notifyListeners();
  }

  /// The name behind a filing Kise isn't sure of, or null when the messages leave no doubt: two
  /// names on one greeting, or at least three greetings that all name someone else.
  String? _doubt(Account a, List<String> raws, String? owner) {
    if (a.whose != Whose.other && a.whose != Whose.joint) return null;
    if (a.whose == Whose.joint && guessWhose(raws, owner) == WhoseGuess.joint) return null;
    final people = [
      for (final raw in raws) ?greetedPerson(raw),
    ];
    final others = owner == null ? people : people.where((g) => !sameFirstName(g.first, owner)).toList();
    if (a.whose == Whose.other && others.length >= 3 && others.length == people.length) return null;
    return (others.firstOrNull ?? people.firstOrNull)?.full;
  }

  void setProfileName(String name) {
    final n = name.trim();
    n.isEmpty ? repo.deleteSetting('profile_name') : repo.setSetting('profile_name', n);
    notifyListeners();
  }

  /// Set up on this phone, or the oldest transaction if that is older (a restored history).
  DateTime? get usingSince {
    final at = int.tryParse(_repo?.getSetting('installed_at') ?? '');
    final setUp = at == null ? null : DateTime.fromMillisecondsSinceEpoch(at);
    final oldest = txs.isEmpty ? null : txs.map((t) => t.occurredAt).reduce((a, b) => a.isBefore(b) ? a : b);
    if (setUp == null) return oldest;
    if (oldest == null) return setUp;
    return oldest.isBefore(setUp) ? oldest : setUp;
  }

  /// True until the person has answered the one-time "show a Kise card?" question on Home.
  bool get popupNotAsked => _repo?.getSetting('popup_asked') == null;

  void markPopupAsked() {
    _repo?.setSetting('popup_asked', '1');
    notifyListeners();
  }

  /// False when Android refused the permissions.
  Future<bool> setAlerts(bool on) async {
    if (on && !await Native.requestAlertPermissions()) return false;
    _repo?.setSetting('alerts', on ? '1' : '0');
    await syncAlerts();
    notifyListeners();
    return true;
  }

  /// Hands the SMS receiver what it needs while the app is closed: bank sender names in the
  /// app language and the on/off and hide-amounts flags. Never balances or transactions.
  Future<void> syncAlerts() async {
    final lang = _lang;
    final muted = mutedProviders;
    final l = lookupL(Locale(lang));
    await Native.configureAlerts(
      on: alertsOn,
      hide: amountsHidden,
      senders: {
        for (final p in providers)
          for (final alias in p.senders)
            alias: '${muted.contains(p.id) ? 'muted' : p.id}\u0001${providerName(p.id, lang)}',
        for (final e in customSenders.entries) e.key: '${e.value}\u0001${providerName(e.value, lang)}',
      },
      dropped: [for (final (p, k) in _repo?.droppedAccounts ?? const <(String, String)>[]) '$p|$k'],
      publicText: l.alertPublic,
      channel: l.alertChannel,
      balanceLabel: l.alertBalance,
      labels: [
        l.alertFrom, l.alertTo, l.alertAccount, l.alertFee, l.moneyIn, l.moneyOut, l.scamTitle, l.scamBody,
        l.popupOpen, l.activity, l.add, l.plan, l.popupStop,
        // 13+: kind of movement and the reason line (SmsAlerts.kt K_* constants).
        l.nkReceived, l.nkSent, l.nkPaid, l.nkAirtime, l.nkCash, l.nkRefund, l.nkReason,
        // 20+: loans and deposits.
        l.nkLoanIn, l.nkLoanPaid, l.nkDeposit,
        // 23+: a person's number sending what looks like a bank's payment message.
        l.fakePayTitle, l.fakePayBody,
      ],
    );
  }

  String get _lang => appLang((locale ?? WidgetsBinding.instance.platformDispatcher.locale).languageCode);

  String _lastWidget = '';

  /// Keeps the home-screen widget in step with the data (cheap: skipped when nothing changed).
  void _syncWidget() {
    final lang = _lang;
    final l = lookupL(Locale(lang));
    final now = DateTime.now();
    final cap = spendingCap;
    final String label, value;
    if (cap != null) {
      final v = safeToSpendToday(txs, cap, now);
      label = l.todayYouCanSpend;
      value = money(v < 0 ? 0 : v, lang);
    } else {
      label = l.netWorth;
      value = accounts.any((a) => a.balance != null) ? money(netWorth, lang) : '—';
    }
    final spent = today(txs, now).expense;
    final sub = spent > 0 ? l.spentTodayShort(money(spent, lang)) : '';
    final key = '$label|$value|$sub';
    if (key == _lastWidget) return;
    _lastWidget = key;
    Native.updateWidget(label, value, sub).catchError((_) {});
  }

  /// After an import, warns once per month when a budget passes 90% and again when it is exceeded.
  void _checkBudgets() {
    final r = _repo;
    if (r == null || !alertsOn || budgets.isEmpty) return;
    final lang = _lang;
    final l = lookupL(Locale(lang));
    final now = DateTime.now();
    final month = '${monthStartIn(now).year}-${monthStartIn(now).month}';
    final sent = (r.getSetting('budget_alerts') ?? '').split(',').where((e) => e.startsWith('$month:')).toSet();
    var changed = false;
    for (final st in budgetStatus(txs, budgets, now)) {
      final level = st.over
          ? 100
          : st.ratio >= 0.8
          ? 80
          : 0;
      if (level == 0) continue;
      final tag = '$month:${st.budget.categoryId}:$level';
      if (sent.contains(tag)) continue;
      sent.add(tag);
      changed = true;
      final c = category(st.budget.categoryId);
      final name = c == null ? '' : (lang == 'am' && c.nameAm.isNotEmpty ? c.nameAm : c.name);
      Native.budgetAlert(
        st.budget.categoryId,
        l.budgetChannel,
        st.over ? l.budgetOverTitle(name) : l.budgetNearTitle(name, (st.ratio * 100).round()),
        l.budgetSpentOf(money(st.spent, lang), money(st.limit, lang)),
      ).catchError((_) {});
    }
    if (changed) r.setSetting('budget_alerts', sent.join(','));
  }

  /// Reminds about a loan 7, 3 and 1 days before it is due, on the day, and once when overdue.
  void _checkLoans() {
    final r = _repo;
    if (r == null || !alertsOn) return;
    final lang = _lang;
    final l = lookupL(Locale(lang));
    final today = dayStart(DateTime.now());
    final sent = (r.getSetting('loan_alerts') ?? '').split(',').where((e) => e.isNotEmpty).toSet();
    var changed = false;
    for (final loan in loans) {
      if (loan.settled || loan.due == null) continue;
      final days = daysBetween(today, dayStart(loan.due!));
      final step = days < 0 ? -1 : const [0, 1, 3, 7].firstWhere((d) => days == d, orElse: () => 99);
      if (step == 99) continue;
      final tag = '${loan.id}:${loan.due!.millisecondsSinceEpoch ~/ 86400000}:$step';
      if (!sent.add(tag)) continue;
      changed = true;
      final amount = money(loan.left, lang);
      final title = loan.side == LoanSide.lent
          ? l.loanDueLent(loan.person, amount)
          : l.loanDueBorrowed(loan.person, amount);
      final when = step < 0
          ? l.loanOverdue
          : step == 0
          ? l.loanDueToday
          : l.loanDueIn(step);
      Native.budgetAlert(800000 + loan.id, l.loanChannel, title, when).catchError((_) {});
    }
    if (changed) r.setSetting('loan_alerts', sent.skip(sent.length > 80 ? sent.length - 80 : 0).join(','));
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

  static List<(String, String)> _customPairs(Repository r) => [
    for (final line in (r.getSetting('custom_senders') ?? '').split('\n'))
      if (line.contains('\t')) (line.split('\t')[0], line.split('\t')[1]),
  ];

  /// "This is my bank": messages from [sender] are read as [providerId] (a known bank's id, or
  /// "custom:" and a name the person typed). Reads the inbox again from the start, which can't
  /// double anything: stored messages are matched by text and time.
  Future<void> addCustomSender(String sender, String providerId) async {
    final r = _repo;
    if (r == null) return;
    final pairs = [
      ..._customPairs(r).where((p) => normalizeSender(p.$1) != normalizeSender(sender)),
      (sender, providerId),
    ];
    r.setSetting('custom_senders', pairs.map((p) => '${p.$1}\t${p.$2}').join('\n'));
    setCustomSenders(pairs);
    r.lastSmsId = 0;
    await syncAlerts();
    await importNew();
  }

  void removeCustomSender(String sender) {
    final r = _repo;
    if (r == null) return;
    final pairs = _customPairs(r).where((p) => normalizeSender(p.$1) != normalizeSender(sender)).toList();
    r.setSetting('custom_senders', pairs.map((p) => '${p.$1}\t${p.$2}').join('\n'));
    setCustomSenders(pairs);
    syncAlerts();
    reload();
  }

  /// Banks and wallets whose messages Kise has been told not to read.
  Set<String> get mutedProviders => {...?_repo?.getSetting('muted_providers')?.split(',').where((e) => e.isNotEmpty)};

  /// Stops or restarts reading one bank's messages. Restarting reads its old messages too.
  Future<void> setProviderMuted(String id, bool muted) async {
    final r = _repo;
    if (r == null) return;
    final set = mutedProviders..remove(id);
    if (muted) set.add(id);
    r.setSetting('muted_providers', set.join(','));
    if (!muted) r.lastSmsId = 0;
    await syncAlerts();
    if (muted) {
      reload();
    } else {
      await importNew();
    }
  }

  List<(String, String)> get customSenderList => _repo == null ? const [] : _customPairs(_repo!);

  /// The person corrects an account's balance; later messages carry on from it.
  void setAccountBalance(int id, double amount) {
    _repo?.updateAccount(id, balance: amount);
    reload();
  }

  Account? account(int? id) => id == null ? null : _accountById[id];

  /// Reads new bank SMS (if permitted) and stores them. Returns how many were added.
  Future<int> importNew() async {
    if (_repo == null) return 0;
    if (busy) {
      // A message came in during a scan: read again when it ends, so nothing waits for a manual refresh.
      _again = true;
      return 0;
    }
    if (!await Native.hasSmsPermission()) return 0;
    busy = true;
    notifyListeners();
    var added = 0;
    try {
      do {
        _again = false;
        if (_repo == null) break;
        final msgs = await Native.readSms(sinceId: repo.lastSmsId, senders: allSenderAliases());
        final res = repo.importSms(msgs);
        added += res.added;
        reload();
      } while (_again);
      if (added > 0) _checkBudgets();
      autoWhose();
      _checkLoans();
      await loadPackages();
      return added;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  bool _again = false;

  /// Phone packages (data, minutes, SMS) still running, from the last 35 days of operator messages.
  List<PhonePackage> packages = const [];

  Future<void> loadPackages() async {
    if (_repo == null || repo.getSetting('read_packages') == '0') {
      packages = const [];
      return;
    }
    try {
      final now = DateTime.now();
      final msgs = await Native.readRecentSms(since: now.subtract(const Duration(days: 35)), senders: telecomSenders);
      packages = activePackages([for (final m in msgs) (m.body, m.date)], now);
      _checkPackages(now);
      notifyListeners();
    } catch (_) {}
  }

  /// One reminder a few hours before a package runs out, so it can be used up or renewed.
  void _checkPackages(DateTime now) {
    final r = _repo;
    if (r == null || !alertsOn) return;
    final sent = (r.getSetting('package_alerts') ?? '').split(',').where((e) => e.isNotEmpty).toSet();
    final l = lookupL(Locale(_lang));
    var changed = false;
    for (final p in packages) {
      final exp = p.expires;
      if (exp == null || exp.difference(now) > const Duration(hours: 3) || exp.difference(p.seen).inHours < 20) {
        continue;
      }
      final tag = '${p.name.hashCode}:${exp.millisecondsSinceEpoch ~/ 60000}';
      if (!sent.add(tag)) continue;
      changed = true;
      Native.budgetAlert(
        900000 + p.name.hashCode % 9999,
        l.packagesTitle,
        l.packageEndsTitle(p.name),
        l.packageEndsAt(timeOnly(exp, _lang)),
      ).catchError((_) {});
    }
    if (changed) r.setSetting('package_alerts', sent.skip(sent.length > 40 ? sent.length - 40 : 0).join(','));
  }

  void mutate(void Function(Repository r) f) {
    f(repo);
    reload();
  }

  // ---------------------------------------------------------------- settings
  Future<void> setLanguage(String? code) async {
    keys.savePrefs(lang: code ?? '');
    notifyListeners();
    // The widget and alerts are drawn outside the app: give them the new language at once.
    _lastWidget = '';
    _syncWidget();
    if (_repo != null) await syncAlerts();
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
  /// Saves a backup file anywhere the person picks. It is locked with the phone's backup key
  /// (see [_backupKey]), so there is no passphrase to type, remember or lose.
  Future<bool> backupNow() async {
    final snap = repo.snapshot();
    final bytes = await _encodeInBackground(snap, await _backupKey(), backupLocks);
    final name = 'kise-${_stamp(DateTime.now())}.kise';
    return Native.saveFile(name, 'application/octet-stream', bytes);
  }

  /// Returns the backup's header so the UI can show its date; null if cancelled.
  Future<(Uint8List, BackupInfo)?> pickBackup() async {
    final bytes = await Native.openFile();
    if (bytes == null) return null;
    return (bytes, BackupCodec.inspect(bytes));
  }

  /// The password and recovery-key locks written into every backup; empty when no backup password
  /// is set. They seal this phone's backup secret, so they are never copied to another phone's data.
  List<BackupLock> get backupLocks {
    try {
      return BackupLock.listFrom(jsonDecode(_repo?.getSetting('backup_locks') ?? '[]'));
    } on FormatException {
      return const [];
    }
  }

  bool get hasBackupPassword => backupLocks.isNotEmpty;

  /// Sets or replaces the backup password. Returns the recovery key to show once: it opens the
  /// backups too, for when the password is forgotten. Kise keeps neither.
  ///
  /// Replacing them also replaces the secret they seal. Otherwise someone holding an old file and
  /// its old password or recovery key could work out the secret and open every later backup too.
  Future<String> setBackupPassword(String password) async {
    final recovery = generateRecoveryKey();
    final hadLegacy = cloudBackupOn && !await cloudBackupAutomatic;
    final replacing = hasBackupPassword;
    final secret = replacing ? _newSecret() : await _backupKey();
    final locks = await _makeLocks(password, recovery, secret);
    if (replacing) await _replaceBackupKey(secret);
    if (hadLegacy) await enableCloudBackup(); // Every copy must use the one secret the locks seal.
    _saveLocks(locks);
    await runAutoBackupIfDue(force: true);
    notifyListeners();
    return recovery;
  }

  /// "Make a new recovery key": the same password, a new recovery key. Null when [password] is wrong.
  Future<String?> renewRecoveryKey(String password) async {
    final lock = backupLocks.where((l) => l.kind == BackupLock.password).firstOrNull;
    if (lock == null || await Isolate.run(() => lock.open(password)) == null) return null;
    return setBackupPassword(password);
  }

  /// New backups open only with the phone's own key again. Files made before keep their password.
  Future<void> removeBackupPassword() async {
    await _replaceBackupKey(_newSecret());
    repo.deleteSetting('backup_locks');
    await runAutoBackupIfDue(force: true);
    notifyListeners();
  }

  void _saveLocks(List<BackupLock> locks) => locks.isEmpty
      ? repo.deleteSetting('backup_locks')
      : repo.setSetting('backup_locks', jsonEncode([for (final l in locks) l.toJson()]));

  /// Restores [bytes] with its backup password or recovery key. This phone takes over the backup's
  /// secret and locks, so older files and new ones all open with the same password. False when
  /// [typed] is wrong.
  Future<bool> restoreWithPassword(Uint8List bytes, String typed) async {
    final secret = await _secretInBackground(bytes, typed);
    if (secret == null) return false;
    final snap = await _decodeInBackground(bytes, secret);
    repo.restore(snap);
    await _writeBackupKey(secret);
    _saveLocks(BackupCodec.inspect(bytes).locks);
    if (repo.getSetting('auto_backup_key') != null) await _setBackupKey(secret);
    reload();
    // Automatic Google backup starts or carries on with the taken-over secret.
    if (cloudBackupOn || await Native.autoBackupOk()) await enableCloudBackup();
    await importNew();
    return true;
  }

  /// Restores [bytes]. A backup from Google keeps going to Google with the same passphrase.
  Future<void> restore(Uint8List bytes, String passphrase, {bool fromCloud = false}) async {
    final snap = await _decodeInBackground(bytes, passphrase);
    repo.restore(snap);
    reload();
    if (fromCloud) await enableCloudBackup(await Native.autoBackupOk() ? null : passphrase);
    await importNew(); // Messages newer than the backup, or on this phone's inbox.
  }

  /// The random key that locks every backup Kise makes (Google, folder, Drive file, Back up
  /// now). It lives in files/cloud/kise-key, which travels only inside Google's end-to-end
  /// encrypted phone backup, so on a new phone the same Google account and screen lock bring it
  /// back and every old backup file opens with nothing to type. Made once, then kept.
  Future<String> _backupKey() async {
    final f = File(await Native.cloudKeyPath());
    if (f.existsSync()) {
      final k = (await f.readAsString()).trim();
      if (k.isNotEmpty) return k;
    }
    final k = _newSecret();
    await _writeBackupKey(k);
    await Native.cloudBackupChanged();
    return k;
  }

  String _newSecret() => base64UrlEncode(randomBytes(32));

  Future<void> _writeBackupKey(String secret) async {
    final f = File(await Native.cloudKeyPath());
    f.parent.createSync(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(secret, flush: true);
    await tmp.rename(f.path);
  }

  /// Switches every new backup to [secret]. The old one is kept in the encrypted database, and so
  /// inside later backups, because files made without a password open with nothing else.
  Future<void> _replaceBackupKey(String secret) async {
    final old = {..._oldSecrets, await _backupKey()}.toList();
    repo.setSetting('old_backup_secrets', jsonEncode(old.skip(old.length > 20 ? old.length - 20 : 0).toList()));
    await _writeBackupKey(secret);
    if (repo.getSetting('auto_backup_key') != null) await _setBackupKey(secret);
  }

  List<String> get _oldSecrets {
    try {
      return (jsonDecode(_repo?.getSetting('old_backup_secrets') ?? '[]') as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }

  /// Opens a backup with this phone's backup key, with nothing to type. False when the key is
  /// missing or did not make this backup (an older passphrase backup: then the UI asks for it).
  Future<bool> restoreWithKey(Uint8List bytes, {bool fromCloud = false}) async {
    final keyFile = File(await Native.cloudKeyPath());
    final current = keyFile.existsSync() ? (await keyFile.readAsString()).trim() : null;
    final old = _oldSecrets.reversed.toList();
    for (final pass in [?current, ...old]) {
      final Map<String, dynamic> snap;
      try {
        snap = await _decodeInBackground(bytes, pass);
      } on BackupException {
        continue;
      }
      repo.restore(snap);
      if (pass == current) {
        final locks = BackupCodec.inspect(bytes).locks;
        if (locks.isNotEmpty) _saveLocks(locks); // Same secret, so the same password keeps working.
      }
      // The restored settings don't know the secrets replaced after that backup was made.
      if (old.isNotEmpty) {
        repo.setSetting('old_backup_secrets', jsonEncode({..._oldSecrets, ...old.reversed}.toList()));
      }
      reload();
      if (fromCloud || cloudBackupOn) await enableCloudBackup();
      await importNew();
      return true;
    }
    return false;
  }

  // ---------------------------------------------------------------- Google backup
  // Android's own backup service copies files/cloud/kise-latest.kise to the user's Google
  // account (see res/xml/data_extraction_rules.xml) and puts it back when the app is installed
  // on a new or reset phone. Kise never talks to Google itself and has no INTERNET permission.
  bool get cloudBackupOn => _repo?.getSetting('cloud_backup') == '1';
  DateTime? get lastCloudBackup => DateTime.tryParse(_repo?.getSetting('last_cloud_backup') ?? '');

  /// Null [passphrase]: automatic mode. Kise makes a random key and keeps it in
  /// files/cloud/kise-key, which the backup rules send only inside Google's end-to-end
  /// encrypted phone backup (locked by the screen lock), never otherwise.
  Future<void> enableCloudBackup([String? passphrase]) async {
    final keyFile = File(await Native.cloudKeyPath());
    if (passphrase == null) {
      passphrase = await _backupKey(); // Reused, so backup files made earlier still open.
    } else {
      if (keyFile.existsSync()) keyFile.deleteSync();
      _saveLocks(const []); // They sealed the secret that was just dropped.
    }
    await _setBackupKey(passphrase);
    repo
      ..setSetting('cloud_backup_mode', keyFile.existsSync() ? 'auto' : 'pass')
      ..setSetting('cloud_backup', '1')
      ..setSetting('last_cloud_backup', '');
    await runAutoBackupIfDue(force: true);
    notifyListeners();
  }

  /// Google backups made with a passphrase switch to automatic (nothing to remember) once the
  /// phone has a screen lock that Google's end-to-end encrypted backup can use.
  Future<void> upgradeCloudBackup() async {
    if (!cloudBackupOn || await cloudBackupAutomatic || !await Native.autoBackupOk()) return;
    await enableCloudBackup();
  }

  Future<void> disableCloudBackup() async {
    repo.deleteSetting('cloud_backup');
    // The key stays: backup files already saved elsewhere are locked with it.
    final f = File(await Native.cloudBackupPath());
    if (f.existsSync()) f.deleteSync();
    await Native.cloudBackupChanged();
    if (autoBackupFolder == null) _dropBackupKey();
    notifyListeners();
  }

  /// A Google backup put back by Android on this phone, if any.
  Future<(Uint8List, BackupInfo)?> findCloudBackup() async {
    final f = File(await Native.cloudBackupPath());
    if (!f.existsSync()) return null;
    try {
      final bytes = await f.readAsBytes();
      return (bytes, BackupCodec.inspect(bytes));
    } catch (_) {
      return null;
    }
  }

  /// True when the Google backup needs no passphrase (automatic mode).
  /// Builds up to 37 kept the key file only in automatic mode; later ones keep it always, so the
  /// mode is stored.
  Future<bool> get cloudBackupAutomatic async => switch (_repo?.getSetting('cloud_backup_mode')) {
    'auto' => true,
    'pass' => false,
    _ => File(await Native.cloudKeyPath()).existsSync(),
  };

  /// Restores a Google backup with the key Android put back next to it. False when there is
  /// no such key or it does not open this backup (then the person types the passphrase).
  Future<bool> restoreCloudAutomatically(Uint8List bytes) => restoreWithKey(bytes, fromCloud: true);

  bool _justSetUp = false;
  String? _pendingCloudPass;
  bool _pendingCloudAuto = false;

  /// Setup turned Google backup on. It starts only after the restore offer, so the first backup
  /// never overwrites an older one Android just put back.
  Future<void> startPendingCloudBackup() async {
    final p = _pendingCloudPass;
    final auto = _pendingCloudAuto;
    _pendingCloudPass = null;
    _pendingCloudAuto = false;
    if ((p != null || auto) && _repo != null && !cloudBackupOn) await enableCloudBackup(auto ? null : p);
  }

  /// Right after setup on a new or reset phone: the Google backup to offer, once. The inbox
  /// may already have filled the new database, but the backup holds everything older too.
  Future<(Uint8List, BackupInfo)?> cloudBackupToOffer() async {
    if (!_justSetUp || _repo == null || cloudBackupOn) return null;
    _justSetUp = false;
    return findCloudBackup();
  }

  Future<void> _setBackupKey(String passphrase) async {
    final salt = randomBytes(16);
    const kdf = KdfParams.standard;
    final key = await deriveKeyBytes(passphrase, salt, kdf);
    repo
      ..setSetting('auto_backup_key', base64Encode(key))
      ..setSetting('auto_backup_salt', base64Encode(salt))
      ..setSetting('auto_backup_kdf', jsonEncode(kdf.toJson()));
    wipe(key);
  }

  void _dropBackupKey() {
    for (final k in ['auto_backup_key', 'auto_backup_salt', 'auto_backup_kdf']) {
      repo.deleteSetting(k);
    }
  }

  /// True when no backup is turned on, or the newest one is over a week old (shown on Home once
  /// there is something worth keeping).
  bool get backupStale {
    if (_repo == null || txs.length < 5) return false;
    final dates = [
      if (cloudBackupOn) lastCloudBackup,
      if (autoBackupFolder != null) lastAutoBackup,
    ].whereType<DateTime>();
    if (dates.isEmpty) {
      // A new install gets a week before the reminder, not a warning on its first screen.
      final since = int.tryParse(_repo!.getSetting('installed_at') ?? '');
      return since == null || DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(since)).inDays >= 7;
    }
    final newest = dates.reduce((a, b) => a.isAfter(b) ? a : b);
    return DateTime.now().difference(newest).inDays >= 7;
  }

  String? get autoBackupFolder => _repo?.getSetting('auto_backup_uri');
  int get autoBackupDays => int.tryParse(_repo?.getSetting('auto_backup_days') ?? '') ?? 7;
  DateTime? get lastAutoBackup => DateTime.tryParse(_repo?.getSetting('last_auto_backup') ?? '');

  /// True when automatic backups overwrite one linked file (for example in Google Drive)
  /// instead of adding dated files to a folder.
  bool get autoBackupToFile => _repo?.getSetting('auto_backup_mode') == 'file';

  /// [toFile]: the user creates one file in any storage app (Google Drive offers files, not
  /// folders) and Kise keeps it up to date; otherwise they pick a folder.
  Future<bool> enableAutoBackup(int days, {bool toFile = false}) async {
    final hadKey = repo.getSetting('auto_backup_key') != null;
    // The same key as the Google backup, so a new phone opens these files with nothing to type.
    await _setBackupKey(await _backupKey());
    if (cloudBackupOn) repo.setSetting('cloud_backup_mode', 'auto'); // It shares the key.
    String? uri;
    if (toFile) {
      final r = repo;
      final bytes = await _encodeWithKeyInBackground(
        r.snapshot(),
        base64Decode(r.getSetting('auto_backup_key')!),
        base64Decode(r.getSetting('auto_backup_salt')!),
        KdfParams.fromJson(jsonDecode(r.getSetting('auto_backup_kdf')!) as Map<String, dynamic>),
        backupLocks,
      );
      uri = await Native.linkFile('kise-backup.kise', bytes);
    } else {
      uri = await Native.pickFolder();
    }
    if (uri == null) {
      if (!hadKey) _dropBackupKey();
      return false;
    }
    repo
      ..setSetting('auto_backup_uri', uri)
      ..setSetting('auto_backup_mode', toFile ? 'file' : 'folder')
      ..setSetting('auto_backup_days', '$days')
      ..setSetting('last_auto_backup', toFile ? DateTime.now().toIso8601String() : '');
    if (toFile) {
      notifyListeners();
      return true;
    }
    await runAutoBackupIfDue(force: true);
    notifyListeners();
    return true;
  }

  void disableAutoBackup() {
    repo
      ..deleteSetting('auto_backup_uri')
      ..deleteSetting('auto_backup_mode');
    if (!cloudBackupOn) _dropBackupKey();
    notifyListeners();
  }

  Future<void> runAutoBackupIfDue({bool force = false}) async {
    final r = _repo;
    if (r == null) return;
    final keyB64 = r.getSetting('auto_backup_key');
    if (keyB64 == null) return;
    final now = DateTime.now();
    final uri = r.getSetting('auto_backup_uri');
    final last = DateTime.tryParse(r.getSetting('last_auto_backup') ?? '');
    final folderDue = uri != null && (force || last == null || now.difference(last).inDays >= autoBackupDays);
    // Android uploads at most once a day, so a fresh copy every few hours is always ready.
    final lastCloud = lastCloudBackup;
    final cloudDue = cloudBackupOn && (force || lastCloud == null || now.difference(lastCloud).inHours >= 6);
    if (!folderDue && !cloudDue) return;
    try {
      final bytes = await _encodeWithKeyInBackground(
        r.snapshot(),
        base64Decode(keyB64),
        base64Decode(r.getSetting('auto_backup_salt')!),
        KdfParams.fromJson(jsonDecode(r.getSetting('auto_backup_kdf')!) as Map<String, dynamic>),
        backupLocks,
      );
      if (cloudDue) {
        final path = await Native.cloudBackupPath();
        final tmp = File('$path.tmp');
        await tmp.writeAsBytes(bytes, flush: true);
        await tmp.rename(path); // Never leave a half-written backup for Android to copy.
        await Native.cloudBackupChanged();
        r.setSetting('last_cloud_backup', now.toIso8601String());
      }
      if (folderDue) {
        if (r.getSetting('auto_backup_mode') == 'file') {
          await Native.writeFile(uri, bytes);
        } else {
          await Native.writeToFolder(uri, 'kise-auto-${_stamp(now)}.kise', bytes);
        }
        r.setSetting('last_auto_backup', now.toIso8601String());
      }
      notifyListeners();
    } catch (_) {
      // Folder removed or permission revoked: the settings screen shows the stale date.
    }
  }

  /// Everything except security settings, as readable JSON.
  Uint8List jsonExport() {
    final snap = repo.snapshot();
    ((snap['tables'] as Map)['settings'] as List).removeWhere((r) => (r as Map)['key'] == 'old_backup_secrets');
    return utf8.encode(const JsonEncoder.withIndent('  ').convert(snap));
  }

  Future<void> eraseEverything() async {
    for (final p in [await Native.cloudBackupPath(), await Native.cloudKeyPath()]) {
      final f = File(p);
      if (f.existsSync()) f.deleteSync();
    }
    await Native.cloudBackupChanged();
    await Native.configureAlerts(
      on: false,
      hide: true,
      senders: const {},
      publicText: '',
      channel: '',
      balanceLabel: '',
    );
    await Native.updateWidget('Kise', '—', '');
    _lastWidget = '';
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
    _health = null;
    _gaps = null;
    _unfiled = null;
    _owner = null;
    phase = Phase.onboarding;
    notifyListeners();
  }

  static String _stamp(DateTime d) => '${d.year}${_pad(d.month)}${_pad(d.day)}-${_pad(d.hour)}${_pad(d.minute)}';
  static String _pad(int v) => v.toString().padLeft(2, '0');
}
