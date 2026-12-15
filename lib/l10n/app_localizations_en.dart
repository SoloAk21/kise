// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Kise';

  @override
  String get tagline => 'Your money, only on your phone';

  @override
  String get welcomeTitle => 'A money tracker that keeps quiet';

  @override
  String get welcomeBody =>
      'Kise reads the transaction messages your bank and telebirr already send you and turns them into balances, budgets and reports.';

  @override
  String get promiseNoInternet =>
      'No internet permission. Kise cannot send anything anywhere.';

  @override
  String get promiseNoAccount => 'No account, no sign-up, no tracking.';

  @override
  String get promiseEncrypted =>
      'Everything is stored encrypted on this phone.';

  @override
  String get promiseBackups =>
      'Backups are locked with your passphrase before they leave the app.';

  @override
  String get getStarted => 'Get started';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get protectTitle => 'How should Kise protect your data?';

  @override
  String get modeDevice => 'Phone security';

  @override
  String get modeDeviceBody =>
      'The key is held by your phone\'s secure hardware. Opens with your fingerprint or screen lock.';

  @override
  String get modePassphrase => 'Passphrase';

  @override
  String get modePassphraseBody =>
      'The data can only be opened with a passphrase you type. Strongest, but if you forget it the data on this phone is lost.';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get confirmPassphrase => 'Repeat passphrase';

  @override
  String get passphraseTooShort => 'Use at least 10 characters.';

  @override
  String get passphraseMismatch => 'The passphrases don\'t match.';

  @override
  String get strengthWeak => 'Weak';

  @override
  String get strengthOk => 'Fair';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get useAppLock => 'Ask for fingerprint or screen lock when opening';

  @override
  String get smsTitle => 'Read bank messages';

  @override
  String get smsBody =>
      'Kise only looks at messages from banks and wallets it knows, like CBE, telebirr, Awash or Dashen. Messages from people are never read.';

  @override
  String get allowSms => 'Allow access to messages';

  @override
  String get skipSms => 'Not now, I\'ll add transactions by hand';

  @override
  String get smsDenied =>
      'Message access was not given. You can allow it later in Settings.';

  @override
  String get importing => 'Reading your bank messages…';

  @override
  String importDone(int count) {
    return '$count transactions found';
  }

  @override
  String get settingUp => 'Setting up encryption…';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockTitle => 'Kise is locked';

  @override
  String get unlockReason => 'Unlock to see your money';

  @override
  String get wrongPassphrase => 'That passphrase is not right.';

  @override
  String get home => 'Home';

  @override
  String get activity => 'Activity';

  @override
  String get plan => 'Plan';

  @override
  String get reports => 'Reports';

  @override
  String get settings => 'Settings';

  @override
  String get totalBalance => 'Total balance';

  @override
  String get balanceUnknown => 'No balance yet';

  @override
  String get moneyIn => 'In';

  @override
  String get moneyOut => 'Out';

  @override
  String get fees => 'Fees';

  @override
  String get thisMonth => 'This month';

  @override
  String get accounts => 'Accounts';

  @override
  String get recent => 'Recent';

  @override
  String get seeAll => 'See all';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noTransactionsBody =>
      'When your bank sends a message, it shows up here. You can also add cash spending with the + button.';

  @override
  String get upcoming => 'Coming up';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String unrecognisedBanner(int count) {
    return '$count bank messages could not be read';
  }

  @override
  String get review => 'Review';

  @override
  String get search => 'Search name, note or amount';

  @override
  String get filterAll => 'All';

  @override
  String get filterIn => 'Money in';

  @override
  String get filterOut => 'Money out';

  @override
  String get filterUncategorised => 'No category';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get amount => 'Amount';

  @override
  String get spent => 'Spent';

  @override
  String get received => 'Received';

  @override
  String get payee => 'Paid to / received from';

  @override
  String get note => 'Note';

  @override
  String get date => 'Date';

  @override
  String get category => 'Category';

  @override
  String get noCategory => 'No category';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteConfirm => 'Delete this transaction?';

  @override
  String get account => 'Account';

  @override
  String get reference => 'Reference';

  @override
  String get serviceCharge => 'Service charge';

  @override
  String get vat => 'VAT';

  @override
  String get balanceAfter => 'Balance after';

  @override
  String get originalMessage => 'Original message';

  @override
  String get excludeFromTotals => 'Leave out of totals and budgets';

  @override
  String get excludeHint => 'For moves between your own accounts';

  @override
  String alwaysUseCategory(String name) {
    return 'Use this category for everything with \"$name\"?';
  }

  @override
  String updatedSimilar(int count) {
    return 'Updated $count similar transactions';
  }

  @override
  String get budgets => 'Monthly budgets';

  @override
  String get budgetsEmpty =>
      'Set a monthly limit for a category to see how much is left.';

  @override
  String get addBudget => 'Add budget';

  @override
  String get limit => 'Monthly limit';

  @override
  String leftOf(String left, String limit) {
    return '$left left of $limit';
  }

  @override
  String overBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String get goals => 'Saving goals';

  @override
  String get goalsEmpty =>
      'Saving for something? Add a goal and track it here.';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalName => 'What are you saving for?';

  @override
  String get target => 'Target amount';

  @override
  String get savedSoFar => 'Saved so far';

  @override
  String get addMoney => 'Add money';

  @override
  String get deadlineOptional => 'By date (optional)';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get lastSixMonths => 'Last 6 months';

  @override
  String get byCategory => 'Spending by category';

  @override
  String get feesByBank => 'Fees and VAT paid';

  @override
  String get feesExplain =>
      'Service charges, levies and VAT taken by banks and wallets.';

  @override
  String get recurring => 'Repeating payments';

  @override
  String get recurringEmpty =>
      'Payments that repeat every week or month will appear here.';

  @override
  String get everyWeek => 'every week';

  @override
  String get everyMonth => 'every month';

  @override
  String get nothingThisMonth => 'Nothing spent this month';

  @override
  String get language => 'Language';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockBody => 'Ask for fingerprint or screen lock when opening';

  @override
  String get hideContent => 'Hide in recent apps and block screenshots';

  @override
  String get protection => 'Protection';

  @override
  String get changePassphrase => 'Change passphrase';

  @override
  String get switchToPassphrase => 'Switch to passphrase';

  @override
  String get switchToDevice => 'Switch to phone security';

  @override
  String get backup => 'Backup';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupNowBody =>
      'Save an encrypted backup to your phone, Google Drive, Nextcloud or any storage app';

  @override
  String get restore => 'Restore from backup';

  @override
  String get restoreBody => 'Replaces everything in Kise with the backup';

  @override
  String restoreConfirm(String date) {
    return 'Restore the backup from $date? Everything currently in Kise will be replaced.';
  }

  @override
  String get restored => 'Backup restored';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupPassphraseTitle => 'Backup passphrase';

  @override
  String get backupPassphraseBody =>
      'The backup is encrypted with this passphrase. Without it nobody, including you, can open the backup. Write it down.';

  @override
  String get generate => 'Generate one for me';

  @override
  String get copied => 'Copied';

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String get autoBackupOff => 'Off';

  @override
  String autoBackupOn(int days, String folder) {
    return 'Every $days days to $folder';
  }

  @override
  String get chooseFolder => 'Choose folder';

  @override
  String get turnOff => 'Turn off';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String lastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get notABackup => 'This file is not a Kise backup.';

  @override
  String get backupDamaged => 'Wrong passphrase, or the file is damaged.';

  @override
  String get backupNewer => 'This backup was made by a newer version of Kise.';

  @override
  String get exportCsv => 'Export as spreadsheet (CSV)';

  @override
  String get exportCsvBody =>
      'Not encrypted. Anyone with the file can read it.';

  @override
  String get categories => 'Categories and rules';

  @override
  String get rules => 'Rules';

  @override
  String get rulesEmpty =>
      'When you pick a category and tick \"always use\", a rule appears here.';

  @override
  String get newCategory => 'New category';

  @override
  String get name => 'Name';

  @override
  String get income => 'Income';

  @override
  String get manageAccounts => 'Accounts';

  @override
  String get rename => 'Rename';

  @override
  String get hide => 'Hide';

  @override
  String get show => 'Show';

  @override
  String get unrecognised => 'Unrecognised messages';

  @override
  String get unrecognisedEmpty => 'Every bank message was understood.';

  @override
  String get unrecognisedHelp =>
      'These messages look like bank alerts but Kise could not read them. You can add them by hand.';

  @override
  String get addByHand => 'Add by hand';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get rescan => 'Check for new messages';

  @override
  String rescanDone(int count) {
    return '$count new transactions';
  }

  @override
  String get eraseAll => 'Erase all data';

  @override
  String get eraseConfirm =>
      'Erase every transaction, budget and goal on this phone? This cannot be undone. Make a backup first if you may need it.';

  @override
  String get erase => 'Erase';

  @override
  String get about => 'About and privacy';

  @override
  String get aboutBody =>
      'Kise is free, open-source software (GPL-3.0). It has no internet permission, no analytics and no ads. Your data never leaves your phone unless you export or back it up yourself.';

  @override
  String get messageAccess => 'Message access';

  @override
  String get allowed => 'Allowed';

  @override
  String get notAllowed => 'Not allowed';

  @override
  String error(String what) {
    return 'Something went wrong: $what';
  }

  @override
  String get onlyThisOne => 'Only this one';

  @override
  String get always => 'Always';

  @override
  String get restoreAction => 'Restore';

  @override
  String get copy => 'Copy';

  @override
  String get writeItDown =>
      'Write this down and keep it somewhere safe. Kise cannot show it again.';

  @override
  String get appLockNeedsScreenLock =>
      'Set a screen lock in your phone\'s settings first.';
}
