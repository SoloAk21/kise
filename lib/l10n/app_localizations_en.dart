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
  String get welcomeTitle => 'A money tracker that keeps quiet';

  @override
  String get welcomeBody =>
      'Kise reads the transaction messages your bank and Telebirr already send you and turns them into balances, budgets and reports.';

  @override
  String get promiseNoInternet =>
      'No internet permission. Kise cannot send anything anywhere.';

  @override
  String get promiseNoAccount => 'No account, no sign-up, no tracking.';

  @override
  String get promiseEncrypted =>
      'Everything is stored encrypted on this phone.';

  @override
  String get promiseBackups => 'Backups are locked before they leave the app.';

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
      'Kise saves only messages from banks and wallets, like CBE, Telebirr, Awash or Dashen. One-time codes (OTP) are skipped, and messages from people are never saved.';

  @override
  String get allowSms => 'Allow access to messages';

  @override
  String get skipSms => 'Not now, I\'ll add transactions by hand';

  @override
  String get smsDenied =>
      'Message access was not given. You can allow it later in Settings.';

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
  String get balanceUnknown => 'No balance yet';

  @override
  String get moneyIn => 'In';

  @override
  String get moneyOut => 'Out';

  @override
  String get fees => 'Fees';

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
  String get lastSixMonths => 'Last 6 months';

  @override
  String get byCategory => 'Spending by category';

  @override
  String get feesByBank => 'Fees by bank';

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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0 to $folder';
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
  String get backupDamaged =>
      'This backup didn\'t open. It may be from a different Google account, or the file is damaged.';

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
      'When you file a payment under a category, its payee appears here and Kise files the rest the same way.';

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
  String get teachKise => 'Teach Kise';

  @override
  String get teachKiseHelp =>
      'Pick what this message says. Kise will read messages like it the same way from now on.';

  @override
  String get teachAmount => 'Which figure is the amount?';

  @override
  String get teachBalance => 'Which figure is the balance? (if shown)';

  @override
  String get noneShown => 'None';

  @override
  String get teachSaved => 'Saved. Kise will read messages like this one.';

  @override
  String get inOutChart => 'Chart of money in and out per month';

  @override
  String get taughtFormats => 'Formats you taught Kise';

  @override
  String taughtFormatsBody(int count) {
    return '$count message shapes. Tap to forget them; transactions already saved stay.';
  }

  @override
  String get forgetTaughtTitle => 'Forget formats you taught?';

  @override
  String get forgetTaughtBody =>
      'Kise will stop reading these message shapes on its own. Transactions already saved stay as they are.';

  @override
  String get forget => 'Forget';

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
  String get restoreAction => 'Restore';

  @override
  String get copy => 'Copy';

  @override
  String get writeItDown =>
      'Write this down and keep it somewhere safe. Kise cannot show it again.';

  @override
  String get appLockNeedsScreenLock =>
      'Set a screen lock in your phone\'s settings first.';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String achievedCount(int count) {
    return '$count achieved';
  }

  @override
  String get active => 'Active';

  @override
  String get addRecurring => 'Add a recurring payment';

  @override
  String get balanceOf => 'Balance of';

  @override
  String get calendar => 'Calendar';

  @override
  String get capExplain =>
      'A ceiling for everything you spend in a month. Home then shows what you can spend today.';

  @override
  String capSuggestionBody(String amount) {
    return 'You spend about $amount a month. Set a ceiling on it.';
  }

  @override
  String get capSuggestionNoData => 'Set a ceiling for a month of spending.';

  @override
  String get capSuggestionTitle => 'Cap monthly spending';

  @override
  String cashSaved(String amount) {
    return 'Cash balance set to $amount';
  }

  @override
  String get checkMessages => 'Check for new messages';

  @override
  String get coinsAndOther => 'Coins and other';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmDetected =>
      'Kise found payments that repeat. Confirm the real ones below.';

  @override
  String get countCash => 'Count cash';

  @override
  String get countCashBody =>
      'Count the notes in your pocket and Kise keeps the cash balance.';

  @override
  String get createGoal => 'Create goal';

  @override
  String get day => 'Day';

  @override
  String detectedForYou(int count) {
    return 'Detected for you ($count)';
  }

  @override
  String get dismissed => 'Dismissed';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String get editGoal => 'Edit goal';

  @override
  String get emergencyFund => 'Emergency fund';

  @override
  String emergencySuggestion(String amount) {
    return 'Three months of expenses, about $amount, kept across your wallets.';
  }

  @override
  String get ethiopian => 'Ethiopian';

  @override
  String get everyYear => 'Every year';

  @override
  String get exportAction => 'Export';

  @override
  String get exportJson => 'Export JSON';

  @override
  String get exportJsonBody => 'Everything as a readable file, for other apps';

  @override
  String get exportJsonWarning =>
      'This file is not encrypted. Anyone who gets it can read every transaction and message. Use an encrypted backup to keep a copy.';

  @override
  String get goalBalance => 'Wallet balance';

  @override
  String get goalBalanceBody =>
      'Progress follows the balance of the wallets you pick, for example an emergency fund.';

  @override
  String get goalManual => 'Saved by hand';

  @override
  String get goalManualBody => 'You add money to it yourself.';

  @override
  String get goalReached => 'Goal reached';

  @override
  String get gregorian => 'Gregorian';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get hideAmountsBody =>
      'Mask every amount until you tap the eye on Home';

  @override
  String leftThisMonth(String amount) {
    return '$amount left this month';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get monthLabel => 'Month';

  @override
  String get monthly => 'Monthly';

  @override
  String get monthlyCap => 'Monthly cap';

  @override
  String monthsOfExpenses(String months) {
    return 'About $months months of expenses';
  }

  @override
  String get mtd => 'this month';

  @override
  String nDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String nMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String nWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String nearLimitCount(int count) {
    return '$count near limit';
  }

  @override
  String get net => 'Net';

  @override
  String get netWorth => 'Net worth';

  @override
  String get nextPayment => 'Next payment';

  @override
  String get noPeople => 'No people yet';

  @override
  String get noPeopleBody =>
      'People you send money to or get money from show up here.';

  @override
  String get nothingRecurring => 'Nothing recurring yet';

  @override
  String get nothingRecurringBody =>
      'Rent, subscriptions and other regular payments appear here once they repeat, or add one yourself.';

  @override
  String onTrackCount(int count) {
    return '$count on track';
  }

  @override
  String otherAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Other ($count accounts)',
      one: 'Other (1 account)',
    );
    return '$_temp0';
  }

  @override
  String get people => 'People';

  @override
  String get perMonth => 'Recurring per month';

  @override
  String get recurringTab => 'Recurring';

  @override
  String resetsIn(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'resets $date · in $count days',
      one: 'resets $date · in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get restoreItem => 'Restore';

  @override
  String runway(String span, String perDay) {
    return 'Lasts $span at $perDay a day';
  }

  @override
  String get saveCashBalance => 'Save as cash balance';

  @override
  String get savingsWallets => 'Savings wallets';

  @override
  String seenTimes(int count) {
    return 'seen $count×';
  }

  @override
  String get sent => 'Sent';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String showMore(int count) {
    return 'Show all ($count more)';
  }

  @override
  String get spendingCap => 'Monthly spending cap';

  @override
  String get spentWithoutBudget => 'Spent without a budget this month';

  @override
  String get stopTracking => 'Stop tracking';

  @override
  String toGo(String amount) {
    return '$amount to go';
  }

  @override
  String get todayYouCanSpend => 'Today you can spend';

  @override
  String get total => 'Total';

  @override
  String get transactions => 'Transactions';

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get wallets => 'Wallets';

  @override
  String get week => 'Week';

  @override
  String get yearly => 'Yearly';

  @override
  String yourAverage(String amount) {
    return 'Your monthly average: $amount';
  }

  @override
  String get yourRecurring => 'Your recurring payments';

  @override
  String get googleBackup => 'Google backup';

  @override
  String get googleBackupBody =>
      'Encrypted, in your own Google account. Comes back on a new phone.';

  @override
  String get googleBackupHelp =>
      'Kise encrypts a copy with this passphrase. Android keeps it in your Google account with your phone backup and puts it back when you install Kise on a new or reset phone. Only this passphrase opens it.';

  @override
  String get backupFound => 'Backup found';

  @override
  String backupFoundBody(String date) {
    return 'Your Google backup from $date is on this phone. Bring back all your history?';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get chooseFile => 'Choose a file';

  @override
  String get alerts => 'Transaction alerts';

  @override
  String get alertsBody => 'Notify me when a bank message arrives';

  @override
  String get alertsDenied => 'Allow notifications for Kise in Android settings';

  @override
  String get alertPublic => 'New transaction';

  @override
  String get alertChannel => 'Transactions';

  @override
  String get equbIdir => 'Equb & Idir';

  @override
  String get addGroup => 'Add group';

  @override
  String get editGroup => 'Edit group';

  @override
  String get groupsEmpty => 'Track your Equb rounds and Idir fees here.';

  @override
  String get equb => 'Equb';

  @override
  String get idir => 'Idir';

  @override
  String get eachPayment => 'Each payment';

  @override
  String get members => 'Members';

  @override
  String get firstPayment => 'First payment';

  @override
  String get myTurnOptional => 'My turn to collect (optional)';

  @override
  String get roundsPaid => 'Rounds paid';

  @override
  String get paidThisRound => 'Paid this round';

  @override
  String get potReceivedLabel => 'I received the pot';

  @override
  String paidSoFar(String amount) {
    return '$amount paid so far';
  }

  @override
  String potOn(String amount, String date) {
    return 'Pot $amount on $date';
  }

  @override
  String nextPaymentOn(String date) {
    return 'Next payment $date';
  }

  @override
  String get loans => 'Loans';

  @override
  String get addLoan => 'Add loan';

  @override
  String get editLoan => 'Edit loan';

  @override
  String get loansEmpty => 'Money you lent or borrowed, with due dates.';

  @override
  String get iLent => 'I lent';

  @override
  String get iBorrowed => 'I borrowed';

  @override
  String get personName => 'Person';

  @override
  String owedToYou(String amount) {
    return 'Owed to you $amount';
  }

  @override
  String youOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String get repaidSoFar => 'Repaid so far';

  @override
  String get addRepayment => 'Add repayment';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get overdue => 'Overdue';

  @override
  String get settled => 'Settled';

  @override
  String get rollover => 'Carry unspent money to next month';

  @override
  String carriedOver(String amount) {
    return '+$amount from last month';
  }

  @override
  String savedOfIncome(String pct) {
    return 'Saved $pct%';
  }

  @override
  String spendingUp(String pct) {
    return '+$pct%';
  }

  @override
  String spendingDown(String pct) {
    return '−$pct%';
  }

  @override
  String get monthEnd => 'Month-end estimate';

  @override
  String get monthEndBody =>
      'Today\'s balance, less your usual spending, plus usual income still to come';

  @override
  String get feesThisYear => 'Fees this year';

  @override
  String feesYearBody(String count) {
    return '$count charges';
  }

  @override
  String get backupStale => 'No backup in the last 7 days';

  @override
  String get filters => 'Filters';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get minAmount => 'From amount';

  @override
  String get maxAmount => 'To amount';

  @override
  String get clearFilters => 'Clear';

  @override
  String get summary => 'Summary';

  @override
  String get copyRedacted => 'Copy without private details';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get backupWhere => 'Where should backups go?';

  @override
  String get backupToDrive => 'Google Drive';

  @override
  String get backupToDriveBody =>
      'Choose your Google account and a folder in Drive. Kise keeps one encrypted file there up to date, and the Drive app uploads it.';

  @override
  String get backupToFolder => 'A folder';

  @override
  String get backupToFolderBody =>
      'On this phone, a memory card, or another storage app. Keeps the last 5 copies.';

  @override
  String get chooseInDrive => 'Choose in Drive';

  @override
  String get driveHint =>
      'In the next screen, open the menu, choose Drive and your account, then Save.';

  @override
  String get alertBalance => 'Balance';

  @override
  String get budgetChannel => 'Budgets';

  @override
  String budgetNearTitle(String name, int pct) {
    return '$name · $pct% used';
  }

  @override
  String budgetOverTitle(String name) {
    return '$name · over budget';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String spentTodayShort(String amount) {
    return 'Today −$amount';
  }

  @override
  String get alertFrom => 'From';

  @override
  String get alertTo => 'To';

  @override
  String get alertAccount => 'Account';

  @override
  String get alertFee => 'Fee';

  @override
  String get add => 'Add';

  @override
  String get accountsShort => 'Accounts';

  @override
  String get scamTitle => 'Possible scam message';

  @override
  String get scamBody =>
      'Banks never ask for your PIN or code by SMS. Don\'t tap links or reply.';

  @override
  String get popupOpen => 'Open Kise';

  @override
  String get popupStop => 'Stop';

  @override
  String get popupCard => 'Pop-up card';

  @override
  String get popupCardBody => 'Kise card over the screen when money moves';

  @override
  String get general => 'General';

  @override
  String get privacySecurity => 'Privacy and security';

  @override
  String get alertsSection => 'Alerts and messages';

  @override
  String get accountsAndData => 'Accounts and categories';

  @override
  String get aboutKise => 'About Kise';

  @override
  String get aboutShort => 'Private, offline, open source';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get stateOn => 'On';

  @override
  String get stateOff => 'Off';

  @override
  String get exportSection => 'Export';

  @override
  String get vsLastMonth => 'Spending vs last month';

  @override
  String get savedLabel => 'Saved';

  @override
  String get alertsStepTitle => 'See money move at a glance';

  @override
  String get alertsStepBody =>
      'When a bank message arrives, Kise shows a notification and a card over the screen. Android will ask you to allow notifications and \"Display over other apps\" for Kise.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get popupAsk => 'Show a Kise card when money moves?';

  @override
  String get backupStepTitle => 'Keep a copy in your Google account';

  @override
  String get backupStepBody =>
      'If this phone is lost or reset, Kise brings everything back. The copy is locked before it leaves the app, and Android\'s own phone backup keeps it; Kise itself never goes online.';

  @override
  String get backupStepSamePass => 'Locked with the passphrase you just chose.';

  @override
  String get backupStepNewPass =>
      'Pick a backup passphrase and write it down. You\'ll need it on a new phone.';

  @override
  String get syncNow => 'Back up now to Google';

  @override
  String get syncQueued =>
      'Copy updated. Android uploads it with your next phone backup, usually overnight on Wi-Fi.';

  @override
  String get manageGoogleBackup => 'Google account and phone backup';

  @override
  String get manageGoogleBackupBody =>
      'Choose the account, or check that phone backup is on';

  @override
  String get profile => 'Profile';

  @override
  String get addYourName => 'Add your name';

  @override
  String get nameOnlyHere => 'Only shown on this phone';

  @override
  String usingSince(String date) {
    return 'Using Kise since $date';
  }

  @override
  String get preferences => 'Preferences';

  @override
  String get savedItems => 'Saved';

  @override
  String get backupStatus => 'Backup';

  @override
  String get backupOffAll => 'No backup yet';

  @override
  String googleBackupOnAt(String date) {
    return 'Google backup on · $date';
  }

  @override
  String get googleBackupWaiting => 'Google backup on · waiting for first copy';

  @override
  String folderBackupAt(String date) {
    return 'Folder backup · $date';
  }

  @override
  String get onThisPhoneOnly =>
      'Everything stays on this phone. Kise has no account and no server.';

  @override
  String get homePeriod => 'Home opens on';

  @override
  String get pairTransfers => 'Spot moves between my accounts';

  @override
  String get pairTransfersBody =>
      'Money sent from one of your accounts and received in another within 15 minutes is left out of spending and income';

  @override
  String get help => 'Help';

  @override
  String get helpBody => 'Answers to common questions';

  @override
  String get faq1Q => 'Why is my balance different from the bank\'s?';

  @override
  String get faq1A =>
      'Kise works out balances from the messages it has read. If a message was missed or deleted, the balance can drift. Most bank messages include the new balance, so Kise corrects itself with the next one.';

  @override
  String get faq2Q => 'A transaction has the wrong category';

  @override
  String get faq2A =>
      'Open it and pick the right category. Kise offers to use it for every transaction from the same name.';

  @override
  String get faq3Q => 'My bank\'s messages don\'t show up';

  @override
  String get faq3A =>
      'Kise reads the banks and wallets it knows, and any sender you mark as your bank. Go to Settings > Banks and wallets: senders on your phone that send amounts are listed there. Tap yours and pick the bank, or Another bank. Its old messages are read too.';

  @override
  String get faq4Q => 'Alerts arrive late or not at all';

  @override
  String get faq4A =>
      'Some phones (Tecno, Infinix, Itel, Xiaomi and others) stop apps in the background to save battery. Go to Settings > Alerts > Keep alerts working, and allow Kise.';

  @override
  String get faq5Q => 'How do I keep my data if I lose my phone?';

  @override
  String get faq5A =>
      'Keep Google backup on in Settings > Backup. It saves a locked copy by itself every few hours. For a second copy, turn on automatic backups to a folder. For a second way in, set a backup password in Settings > Backup.';

  @override
  String get faq6Q => 'How do I move to a new phone?';

  @override
  String get faq6A =>
      'Sign in to the same Google account on the new phone and, when it asks, enter your old phone\'s screen lock so Android restores your apps. Install Kise and it brings everything back by itself. Without that, use \"Back up now\" on the old phone and Settings > Backup > Restore from backup on the new one.';

  @override
  String get faq7Q => 'Can anyone else see my money?';

  @override
  String get faq7A =>
      'No. Kise has no internet permission and no account. Your data is encrypted on this phone. Your backups are locked with a key that only travels inside Google\'s end-to-end encrypted phone backup, which only your screen lock opens.';

  @override
  String get faq8Q => 'I forgot my passphrase';

  @override
  String get faq8A =>
      'Nobody can recover it, not even the developer. Backups don\'t use a passphrase, so they still come back on a new phone with your Google account and screen lock. If you chose a passphrase to open Kise and forget it, the data on this phone can\'t be opened, but a backup can restore it.';

  @override
  String get reportProblem => 'Report a problem or a missing bank';

  @override
  String get reportProblemBody =>
      'Opens Kise\'s page on GitHub in your browser. Never include account numbers.';

  @override
  String get shareToDeveloper => 'Send to the developer';

  @override
  String get shareSubject => 'Kise: a message it couldn\'t read';

  @override
  String get batteryTitle => 'Keep alerts working';

  @override
  String get batteryOff =>
      'Your phone may stop Kise in the background. Tap, then choose Allow or Don\'t optimise for Kise.';

  @override
  String get batteryOn => 'Kise can run in the background.';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get checkUpdatesBody => 'Opens the download page in your browser';

  @override
  String get autoBackupNote =>
      'Automatic: Google\'s phone backup locks it with your screen lock. Nothing to remember; on a new phone, sign in to the same Google account and enter your old screen lock.';

  @override
  String get bkAutoTitle => 'Backed up automatically';

  @override
  String get bkAutoBody =>
      'Nothing to remember. On a new phone, sign in to the same Google account and enter your old screen lock; Kise brings everything back.';

  @override
  String get bkPassTitle => 'Locked with your backup passphrase';

  @override
  String get bkPassBody =>
      'On a new phone, install Kise and type this passphrase. Keep it written down somewhere safe.';

  @override
  String get bkOffTitle => 'Not backed up';

  @override
  String get bkOffBody =>
      'Turn on Google backup so a lost phone doesn\'t mean lost money records.';

  @override
  String get nkReceived => 'Received';

  @override
  String get nkSent => 'Sent';

  @override
  String get nkPaid => 'Payment';

  @override
  String get nkAirtime => 'Airtime';

  @override
  String get nkCash => 'Cash withdrawal';

  @override
  String get nkRefund => 'Refund';

  @override
  String get nkReason => 'For';

  @override
  String get correctBalance => 'Correct balance';

  @override
  String get correctBalanceBody =>
      'Type the balance your bank or wallet app shows right now. New messages carry on from it.';

  @override
  String balanceSet(String amount) {
    return 'Balance set to $amount';
  }

  @override
  String get secBanks => 'Banks and wallets';

  @override
  String secBanksSub(int n) {
    return '$n supported · add yours';
  }

  @override
  String get secMessages => 'Messages';

  @override
  String get secAlerts => 'Alerts';

  @override
  String get secFiles => 'Files and export';

  @override
  String get banksBody =>
      'Kise reads only messages from these senders. If your bank is missing, pick it from the list below or add its sender.';

  @override
  String get foundOnPhone => 'Found on your phone';

  @override
  String get foundBody =>
      'These senders sent messages with amounts in birr. Tap the one that is your bank.';

  @override
  String get foundNone => 'No other senders with money messages on this phone.';

  @override
  String moneyMessages(int n) {
    return '$n messages with amounts';
  }

  @override
  String get whichBank => 'Which bank sends these?';

  @override
  String get otherBank => 'Another bank';

  @override
  String get bankName => 'Bank name';

  @override
  String get yourSenders => 'Added by you';

  @override
  String get addSender => 'Add a sender by name';

  @override
  String get senderHint => 'Sender name, as Messages shows it';

  @override
  String senderAdded(String name) {
    return 'Kise now reads $name';
  }

  @override
  String supportedBanks(int n) {
    return 'Supported banks and wallets ($n)';
  }

  @override
  String get removeSender => 'Remove';

  @override
  String get countInTotal => 'Count in net worth';

  @override
  String get countInTotalBody =>
      'Turn off for someone else\'s SIM or an account you don\'t use';

  @override
  String get notCounted => 'Not counted';

  @override
  String get findBank => 'Bank not read?';

  @override
  String get findBankBody =>
      'Mark the sender as your bank and Kise reads it from now on, old messages too.';

  @override
  String get feesTitle => 'Fees and VAT';

  @override
  String get feesWeek => 'Week';

  @override
  String get feesMonth => 'Month';

  @override
  String get feesYear => 'Year';

  @override
  String get feesPaid => 'Paid in charges';

  @override
  String feesCount(int n) {
    return 'On $n transactions';
  }

  @override
  String feesUp(String pct) {
    return '$pct% more than the period before';
  }

  @override
  String feesDown(String pct) {
    return '$pct% less than the period before';
  }

  @override
  String get feesService => 'Service charges and levies';

  @override
  String get feesVat => 'VAT';

  @override
  String get feesNone => 'No charges in this period.';

  @override
  String get feesBiggest => 'Biggest charges';

  @override
  String get previous => 'Previous';

  @override
  String get feesOpen => 'See what charges cost you by week, month and year';

  @override
  String get undo => 'Undo';

  @override
  String get movedToTrash => 'Moved to trash';

  @override
  String get trash => 'Trash';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String get emptyTrashBody => 'These transactions will be gone for good.';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get trashBody =>
      'Deleted transactions stay here for 30 days. Restore one and your balance comes back too.';

  @override
  String get restoreOne => 'Restore';

  @override
  String get txRestored => 'Transaction restored';

  @override
  String daysLeft(int n) {
    return '$n days left';
  }

  @override
  String trashRow(int n) {
    return '$n deleted, kept 30 days';
  }

  @override
  String get packagesTitle => 'Phone packages';

  @override
  String packageEndsTitle(String name) {
    return '$name ends soon';
  }

  @override
  String packageEndsAt(String time) {
    return 'Use it or renew before $time';
  }

  @override
  String packageUntil(String date) {
    return 'Until $date';
  }

  @override
  String packageUsed(int pct) {
    return '$pct% used';
  }

  @override
  String packageLeft(String left) {
    return '$left left';
  }

  @override
  String get packagesNote =>
      'From your operator\'s messages. Kise only reads them, nothing is sent.';

  @override
  String get readPackages => 'Show phone packages';

  @override
  String get readPackagesBody =>
      'Data, minutes and SMS left, from 994 and Safaricom messages';

  @override
  String get stopReadingBody =>
      'Turn one off and Kise stops reading its messages, alerts included. What\'s already saved stays.';

  @override
  String get notRead => 'Not read';

  @override
  String get loanChannel => 'Loan reminders';

  @override
  String loanDueLent(String person, String amount) {
    return '$person owes you $amount';
  }

  @override
  String loanDueBorrowed(String person, String amount) {
    return 'You owe $person $amount';
  }

  @override
  String loanDueIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Due in $n days',
      one: 'Due tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get loanDueToday => 'Due today';

  @override
  String get loanOverdue => 'The due date has passed';

  @override
  String get splitBill => 'Split with friends';

  @override
  String get splitBillBody =>
      'Each share is added to People as money owed to you';

  @override
  String get splitNames => 'Who shared it?';

  @override
  String get splitNamesHint => 'Names, separated by commas';

  @override
  String get splitIncludeMe => 'I paid a share too';

  @override
  String splitEach(String amount) {
    return '$amount each';
  }

  @override
  String splitDone(int n, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people owe you $amount each',
      one: '1 person owes you $amount',
    );
    return '$_temp0';
  }

  @override
  String get share => 'Share';

  @override
  String get lookBack => 'Look back';

  @override
  String get wrappedOpen => 'Your year with Kise';

  @override
  String get wrappedOpenBody => 'Where your money went, in a few cards';

  @override
  String wrappedTitle(String year) {
    return '$year with Kise';
  }

  @override
  String get wrappedEmpty => 'Nothing recorded this year';

  @override
  String wrappedActive(int days, int count) {
    return '$count transactions on $days days';
  }

  @override
  String wrappedKept(String amount) {
    return 'You kept $amount';
  }

  @override
  String wrappedOver(String amount) {
    return '$amount more out than in';
  }

  @override
  String get wrappedTopCategory => 'Most spent on';

  @override
  String get wrappedTopPerson => 'Paid most to';

  @override
  String get wrappedBusiestMonth => 'Biggest spending month';

  @override
  String get wrappedBiggest => 'Biggest single payment';

  @override
  String get currency => 'Birr';

  @override
  String get colDate => 'Date';

  @override
  String get colFees => 'Fees';

  @override
  String get colDetails => 'Details';

  @override
  String get statementWhich => 'Which month?';

  @override
  String get statementAll => 'Everything';

  @override
  String statementTitle(String period) {
    return 'Kise statement · $period';
  }

  @override
  String statementMade(String date) {
    return 'Made on this phone, $date';
  }

  @override
  String get statementNet => 'Net after fees';

  @override
  String get statementFooter =>
      'From your bank and wallet SMS. Not an official bank statement.';

  @override
  String get exportPdf => 'Statement (PDF)';

  @override
  String get exportPdfBody => 'One month, ready to print or send';

  @override
  String get exportXlsx => 'Excel (.xlsx)';

  @override
  String get exportXlsxBody =>
      'A month or everything, with real dates and numbers';

  @override
  String get splitCategories => 'Split across categories';

  @override
  String get splitCategoriesHint =>
      'For a payment that covered more than one thing';

  @override
  String get splitCategoriesBody =>
      'Move part of the amount to another category. The rest stays where it is.';

  @override
  String get splitRest => 'The rest, charges included';

  @override
  String get splitAddPart => 'Add a part';

  @override
  String splitUpTo(String amount) {
    return 'Up to $amount';
  }

  @override
  String get toCheck => 'To check';

  @override
  String get checkThese => 'Check these';

  @override
  String get checkTheseHelp =>
      'Kise wasn\'t fully sure about these. Open one to fix it, or tap Looks right.';

  @override
  String checkTheseBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions to check',
      one: '1 transaction to check',
    );
    return '$_temp0';
  }

  @override
  String get looksRight => 'Looks right';

  @override
  String get notSure => 'Kise wasn\'t sure about this one';

  @override
  String get notSureBody =>
      'Check the amount and whether money came in or went out.';

  @override
  String get fixAmount => 'Fix amount';

  @override
  String openReceipt(String site) {
    return 'Open receipt ($site)';
  }

  @override
  String get sharedTitle => 'Add from shared text';

  @override
  String get sharedBody =>
      'Kise read this from the text you shared. Check it, then add it.';

  @override
  String get addIt => 'Add';

  @override
  String get sharedAdded => 'Added';

  @override
  String get sharedDuplicate => 'Already in Kise, so it wasn\'t added twice';

  @override
  String get sharedNotRead =>
      'Kise couldn\'t read an amount in that text. Fill it in here.';

  @override
  String get spanThisWeek => 'This week';

  @override
  String get spanThisMonth => 'This month';

  @override
  String get spanLastMonth => 'Last month';

  @override
  String get spanThisYear => 'This year';

  @override
  String get statementImport => 'Import a statement';

  @override
  String get statementImportShort => 'Import';

  @override
  String get statementImportBody =>
      'PDF, Excel or CSV from your bank. Rows already in Kise are skipped.';

  @override
  String get statementNothing =>
      'Kise couldn\'t find transactions in that file';

  @override
  String get statementPdfUnsupported =>
      'This phone can\'t read text from PDFs. Ask your bank for Excel or CSV instead.';

  @override
  String get statementLocked => 'This statement is locked';

  @override
  String get statementLockedBody =>
      'Type the password your bank gave for it. Kise uses it only to read this file.';

  @override
  String get statementWrongPassword =>
      'That password didn\'t open it. Try again.';

  @override
  String get statementPassword => 'Statement password';

  @override
  String get statementOpen => 'Open';

  @override
  String statementFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions found',
      one: '1 transaction found',
    );
    return '$_temp0';
  }

  @override
  String get statementInto => 'Add to account';

  @override
  String statementNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
      one: '1 new',
      zero: 'Nothing new',
    );
    return '$_temp0';
  }

  @override
  String statementAlready(int count) {
    return '$count already in Kise from your SMS';
  }

  @override
  String get statementInKise => 'already in Kise';

  @override
  String statementImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count',
      one: 'Import 1',
      zero: 'Nothing to import',
    );
    return '$_temp0';
  }

  @override
  String statementAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions added',
      one: '1 transaction added',
    );
    return '$_temp0';
  }

  @override
  String get kindBank => 'Banks';

  @override
  String get kindMicrofinance => 'Microfinance';

  @override
  String get kindWallet => 'Mobile money';

  @override
  String get kindInsurance => 'Insurance';

  @override
  String get kindGovernment => 'Government and public';

  @override
  String get kindGateway => 'Payment services';

  @override
  String get knownPayees => 'Recognised when you pay them';

  @override
  String get knownPayeesBody =>
      'Insurers, public offices and payment services don\'t hold your money, so they never become accounts. A payment to one shows its logo and goes to the right category.';

  @override
  String get nameFromMessages => 'From your bank messages';

  @override
  String nameClearToUseBank(String name) {
    return 'Only shown on this phone. Leave it empty to use $name, the name your bank uses.';
  }

  @override
  String get backupNeedsLock =>
      'Google backup needs a screen lock (PIN, pattern or password) on this phone. Google then locks the backup with it, so there\'s no passphrase to remember.';

  @override
  String get setScreenLock => 'Set a screen lock';

  @override
  String get bkWhereTitle => 'Where your backup is';

  @override
  String get bkWhereLocal => 'On this phone, encrypted';

  @override
  String get bkWhereGoogle => 'In your Google account';

  @override
  String get bkWhereGoogleBody =>
      'With your phone backup (Settings › Google › Backup), about once a day on Wi-Fi. Only your screen lock opens it.';

  @override
  String get bkHowTitle => 'Back up now';

  @override
  String get bkHow1 =>
      'Tap Back up now to Google above. Kise saves a fresh encrypted copy on this phone.';

  @override
  String get bkHow2 =>
      'Tap Google account and phone backup, then Back up now. Android sends it to your Google account.';

  @override
  String get bkHow3 =>
      'Check the date under Google backup there: it shows when it last reached Google.';

  @override
  String get bkNewPhoneTitle => 'On a new or reset phone';

  @override
  String get bkNew1 =>
      'Sign in with the same Google account and restore your phone backup when the phone asks.';

  @override
  String get bkNew2 =>
      'Enter your old phone\'s screen lock when Google asks for it.';

  @override
  String get bkNew3 =>
      'Open Kise. It finds the backup and brings everything back, with nothing to type.';

  @override
  String get bkHelpTitle => 'How to';

  @override
  String get fullGuide => 'Full guide (PDF)';

  @override
  String get fullGuideBody => 'Every screen explained, with examples and steps';

  @override
  String nYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get noMatches => 'Nothing matches';

  @override
  String get noMatchesBody => 'Try fewer words, or clear the filters.';

  @override
  String get loanPayment => 'Loan';

  @override
  String get protectStepTitle => 'Your data stays locked on this phone';

  @override
  String get nkLoanIn => 'Loan received';

  @override
  String get nkLoanPaid => 'Loan repaid';

  @override
  String get nkDeposit => 'Deposit';

  @override
  String get cardNumber => 'Account number';

  @override
  String get cardHolder => 'Account holder';

  @override
  String get cardBalance => 'Balance';

  @override
  String cardUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get cardAddNumber => 'Add the full number';

  @override
  String get cardNumberBody =>
      'Bank messages show only the last digits. Type the whole number to keep it here; it never leaves this phone.';

  @override
  String get cardAddName => 'Add your name';

  @override
  String get cardBank => 'Bank account';

  @override
  String get cardWallet => 'Mobile wallet';

  @override
  String get cardCash => 'Cash in hand';

  @override
  String get cardSeeTx => 'All transactions';

  @override
  String get a11yClear => 'Clear';

  @override
  String get a11yPrevMonth => 'Previous month';

  @override
  String get a11yNextMonth => 'Next month';

  @override
  String a11yIcon(String n) {
    return 'Icon $n';
  }

  @override
  String a11yColour(String n) {
    return 'Colour $n';
  }

  @override
  String a11yCard(String bank, String kind, String number, String balance) {
    return '$bank, $kind, number $number, balance $balance. Opens its transactions.';
  }

  @override
  String get catMoneyIn => 'Money in';

  @override
  String afterLoans(String amount) {
    return '$amount after loans you gave and owe';
  }

  @override
  String get popupHowTo =>
      'Android opens a list of apps next. Tap Kise there, turn on \"Allow display over other apps\", then come back.';

  @override
  String get whoseAccount => 'Whose account';

  @override
  String get whoseMine => 'Mine';

  @override
  String get whoseMineBody => 'Your own money. Counts in everything.';

  @override
  String get whoseJoint => 'Joint';

  @override
  String get whoseJointBody =>
      'Shared with your spouse or family. Not counted unless you switch it on.';

  @override
  String get whoseBusiness => 'Business';

  @override
  String get whoseBusinessBody =>
      'A company or shop account. Kept out of your own totals.';

  @override
  String get whoseOther => 'Someone else\'s';

  @override
  String get whoseOtherBody =>
      'Money you look after for a parent, a group or an iddir. Kept out of your own totals.';

  @override
  String get apartBusiness =>
      'On a business account, so it\'s kept out of your own totals';

  @override
  String get apartOther =>
      'On someone else\'s account, so it\'s kept out of your own totals';

  @override
  String get whoseAuto => 'Set from the bank\'s messages';

  @override
  String get receiptTitle => 'Add receipt details';

  @override
  String get receiptBody =>
      'Kise found the transaction this receipt is for. It will add what the message didn\'t say.';

  @override
  String get receiptAdd => 'Add details';

  @override
  String get receiptYourAccount => 'Your account';

  @override
  String get receiptAdded => 'Receipt details added';

  @override
  String get receiptNothingNew =>
      'This transaction already has everything on the receipt';

  @override
  String get receiptNoMatch =>
      'No transaction matches this receipt yet, so it\'s opened as a new entry';

  @override
  String get receiptUnreadable => 'Kise couldn\'t read this receipt';

  @override
  String get done => 'Done';

  @override
  String get safetyTitle => 'Is Kise safe?';

  @override
  String get safetyBody => 'What Kise can and can\'t do on this phone';

  @override
  String get safeNet => 'Kise can\'t go online';

  @override
  String get safeNetBody =>
      'Checked with Android just now: this copy has no internet permission, so it can\'t send your data to anyone, the developer included.';

  @override
  String get safeNetBad => 'This copy can go online';

  @override
  String get safeNetBadBody =>
      'The real Kise never asks for internet. Uninstall this copy and get Kise from its GitHub page.';

  @override
  String get safeCodes => 'One-time codes are skipped';

  @override
  String get safeCodesBody =>
      'When a message brings an OTP, PIN or password, Kise doesn\'t save it, show it or back it up. A code inside a payment message is blanked out.';

  @override
  String get safePeople => 'Private messages stay private';

  @override
  String get safePeopleBody =>
      'Kise saves only bank and wallet messages. To warn you about scams, it checks each new message as it arrives and keeps nothing of it.';

  @override
  String get safePin => 'Kise never asks for your bank PIN';

  @override
  String get safePinBody =>
      'It can\'t log in to your bank or move money. If anyone asks for your PIN in Kise\'s name, it\'s a scam.';

  @override
  String get safeStore => 'Your records stay on this phone';

  @override
  String get safeStoreBody =>
      'They are encrypted here. A copy leaves only when you back up, export or share. Backups are encrypted too; exported PDF, Excel, CSV and JSON files are not.';

  @override
  String get safeNotBank => 'Kise is not a bank';

  @override
  String get safeNotBankBody =>
      'It is an independent record book, not part of any bank, Ethio telecom or the National Bank. It holds no money and needs no ID or Fayda number.';

  @override
  String get safeCheck => 'Check it yourself';

  @override
  String get safePerms => 'See Kise\'s permissions in Android';

  @override
  String get safePermsBody =>
      'Android\'s own page. Tap Permissions to see or take back what Kise may use.';

  @override
  String get safeSigner => 'This copy\'s signature';

  @override
  String get safeSignerBody =>
      'It should match the one on Kise\'s GitHub page. If it doesn\'t, someone changed the app. Tap to copy.';

  @override
  String get fakePayTitle => 'Possible fake payment message';

  @override
  String get fakePayBody =>
      'It looks like a bank message, but it came from a personal number. Check your bank or wallet app before you trust it.';

  @override
  String get payCheck => 'Is this payment real?';

  @override
  String get payCheckHint => 'See what your messages show';

  @override
  String get payOk => 'The balance adds up';

  @override
  String get payOkBody =>
      'It follows from the message before this one. That\'s a good sign, but not proof.';

  @override
  String get payOff => 'The balance doesn\'t add up';

  @override
  String get payOffBody =>
      'It doesn\'t follow from the message before this one. A message may be missing, or this one may be fake.';

  @override
  String get payUnknown => 'Kise can\'t tell';

  @override
  String get payUnknownBody =>
      'There\'s no balance to compare in this message or the ones before it.';

  @override
  String get payShared => 'This isn\'t from a bank\'s SMS';

  @override
  String get paySharedBody =>
      'It was added from text shared into Kise. Anyone can write text like this.';

  @override
  String get payAdvice =>
      'Before you hand over goods or money, open your own bank or wallet app and check that the money is there. A screenshot or a forwarded message is not proof.';

  @override
  String get linkUnknown => 'Kise doesn\'t know this site';

  @override
  String linkUnknownBody(String site) {
    return '$site isn\'t on Kise\'s list of bank sites. Never type your PIN or password there.';
  }

  @override
  String get linkOpen => 'Open anyway';

  @override
  String get recTitle => 'Kise couldn\'t open your records';

  @override
  String get recBody =>
      'The key that opens them is no longer on this phone. This can happen after a repair or a system reset. Kise can read your bank messages again, and a backup can bring back the rest.';

  @override
  String get recBodyRetry =>
      'Something went wrong while opening. Nothing was deleted. Try again, or restart the phone first.';

  @override
  String get recRetry => 'Try again';

  @override
  String get recFresh => 'Start again';

  @override
  String get recConfirm =>
      'This removes the records on this phone that can\'t be opened, then sets Kise up again. If a Google backup is here, Kise offers it after setup.';

  @override
  String get bkPw => 'Backup password';

  @override
  String get bkPwOff =>
      'Optional. A second way to open your backups on any phone';

  @override
  String get bkPwOn => 'On. Tap to change it';

  @override
  String get bkPwBody =>
      'Google backup keeps working by itself, with nothing to remember. This password also opens your backup files if Google\'s copy doesn\'t come back. Forgot it? Set a new one here any time.';

  @override
  String get bkPwAsk => 'Type the backup password or the recovery key.';

  @override
  String get bkPwWrong =>
      'That password or recovery key doesn\'t open this backup.';

  @override
  String get bkKeyTitle => 'Your recovery key';

  @override
  String get bkKeyBody =>
      'It opens your backups if you forget the password. Write it down and keep it away from the phone. Kise shows it only once.';

  @override
  String get bkKeySaved => 'I wrote it down';

  @override
  String get bkWho => 'Who can open my backup?';

  @override
  String get bkWho1 =>
      'The file is encrypted before it leaves Kise. Someone who finds it, Google included, sees only scrambled data.';

  @override
  String get bkWho2 =>
      'You can open it with the same Google account and your old screen lock, or with the backup password or recovery key if you set them.';

  @override
  String get bkWho3 =>
      'If all of those are lost, nobody can open it, not even the developer.';

  @override
  String get faqCodesQ => 'Does Kise read my OTP, PIN or private messages?';

  @override
  String get faqCodesA =>
      'Android\'s message permission covers the whole inbox, so Kise limits itself. It saves only bank and wallet messages, skips one-time codes, and never asks for your PIN. If scam warnings are on, it checks new messages as they arrive and keeps nothing. It has no internet permission, so nothing it sees can be sent out.';

  @override
  String get faqWhoQ =>
      'Is Kise from my bank, Ethio telecom or the National Bank?';

  @override
  String get faqWhoA =>
      'No. Kise is an independent, open-source app that keeps your records. It holds no money, makes no transfers and isn\'t licensed or endorsed by any of them. Their logos only show which bank a record is from.';

  @override
  String get faqFakeQ => 'Can Kise tell if a payment message is fake?';

  @override
  String get faqFakeA =>
      'It can warn you, not prove it. Kise warns when a personal number sends something that looks like a bank message, and \"Is this payment real?\" on a transaction checks whether the balance adds up. Only your own bank or wallet app can confirm that money arrived.';

  @override
  String get faqInstallQ => 'Why does Android warn me when I install Kise?';

  @override
  String get faqInstallA =>
      'Android shows that warning for every app that doesn\'t come from Play Store. Get Kise only from its GitHub page, never from a Telegram or forwarded file. To check your copy, compare its signature in Settings > Is Kise safe? with the one on GitHub.';

  @override
  String get faqCostQ => 'Does Kise cost money or use mobile data?';

  @override
  String get faqCostA =>
      'No. Kise is free, with no ads, fees or subscription, and it works fully offline. Android\'s Google backup may use some Wi-Fi or data, which you control in the phone\'s backup settings.';

  @override
  String get faqNoSmsQ => 'Can I use Kise without giving it my messages?';

  @override
  String get faqNoSmsA =>
      'Yes. Add cash and payments by hand, or import a bank statement file. You can also stop Kise from reading one bank in Settings > Banks and wallets, or take the permission back in Android at any time.';

  @override
  String get faqWipeQ => 'How do I delete everything?';

  @override
  String get faqWipeA =>
      'Settings > About Kise > Erase all data removes everything Kise keeps on this phone. Backup files you saved in Drive or a folder, and exported files, are yours to delete there. Your SMS messages stay in the phone\'s inbox.';

  @override
  String get exLockTitle => 'Lock this file?';

  @override
  String get exLockBody =>
      'Anyone who gets a file without a lock can read every payment in it. A locked file is encrypted and opens only with the password you choose.';

  @override
  String get exLockYes => 'Lock with a password';

  @override
  String get exLockNo => 'Save without a lock';

  @override
  String get exPw => 'File password';

  @override
  String get exPwBody =>
      'Kise doesn\'t keep this password, and without it nobody can open the file. If you send the file, give the password another way, such as a phone call.';

  @override
  String get exPwZip =>
      'It is saved as a locked zip. Open it with 7-Zip or WinRAR on a computer, or ZArchiver on a phone.';

  @override
  String get exSaved => 'File saved';

  @override
  String get exFailed =>
      'Kise couldn\'t lock the file, so nothing was saved. Try again.';

  @override
  String pwMinLength(int n) {
    return 'Use at least $n characters.';
  }

  @override
  String get pwTooEasy =>
      'Too easy to guess. Use four or five random words, or let Kise make one.';

  @override
  String get pwEnglishOnly =>
      'Use English letters, numbers and signs, so the file opens in every program.';

  @override
  String get bkNewKey => 'Make a new recovery key';

  @override
  String get bkNewKeyBody => 'For when someone may have seen the old one';

  @override
  String get bkNewKeyAsk =>
      'Type your backup password. Backups made from now on won\'t open with the old key. Copies someone already has still will, so delete old backup files you don\'t need.';

  @override
  String get faqLostQ => 'My phone was lost or stolen. What should I do?';

  @override
  String get faqLostA =>
      '1. On any phone or computer, open google.com/android/find and sign in to your Google account. You can lock the phone or erase it.\n2. Ask your mobile operator to block the SIM, and tell your bank and wallet.\n3. Kise\'s data stays encrypted on the lost phone, and with app lock on it asks for your fingerprint or screen lock.\n4. On your new phone, sign in with the same Google account, install Kise and restore your backup.';

  @override
  String get smsDisclosure =>
      'Kise reads the SMS on this phone to find your bank and wallet messages and turn them into balances, budgets and reports. It also checks new messages as they arrive, even when Kise is closed, to show money alerts and scam warnings. Nothing is sent off your phone.';

  @override
  String get checkUpdatesPlay => 'Opens Kise in Google Play';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicyBody =>
      'What Kise reads and where it stays. Opens in your browser';

  @override
  String get smsAgree => 'Agree and continue';

  @override
  String get countJointBody =>
      'On: its money and payments count as yours in net worth, budgets and reports.';

  @override
  String get apartJoint =>
      'On a joint account that isn\'t counted, so it\'s kept out of your own totals';

  @override
  String get unnamedBody =>
      'These messages don\'t say whose account it is. Tap if one isn\'t yours.';

  @override
  String get unnamedWhich => 'Which one isn\'t only yours?';

  @override
  String get myShare => 'My share';

  @override
  String get myShareBody => 'How much of this balance counts in your net worth';

  @override
  String get dropAccount => 'Remove and stop reading';

  @override
  String get dropAccountBody =>
      'For the other person\'s privacy: Kise forgets this account';

  @override
  String get dropAccountAsk =>
      'Kise deletes this account and all its payments, and skips its messages from now on. The messages stay in your phone\'s inbox. To read it again: Settings > Accounts.';

  @override
  String get droppedTitle => 'Accounts Kise doesn\'t read';

  @override
  String get readAgain => 'Read again';

  @override
  String get exOthers => 'Include accounts that aren\'t mine';

  @override
  String whoseGreets(String name) {
    return 'Its messages greet $name. Not counted in your totals.';
  }

  @override
  String get gapTitle => 'Balance differences';

  @override
  String get gapHelp =>
      'The bank\'s balance moved by more than the messages Kise read can explain. Your balance is still the bank\'s own figure; only the transaction is missing.';

  @override
  String gapBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count balance differences to look at',
      one: '1 balance difference to look at',
    );
    return '$_temp0';
  }

  @override
  String gapOut(String amount) {
    return '$amount went out without a message';
  }

  @override
  String gapIn(String amount) {
    return '$amount came in without a message';
  }

  @override
  String gapBetween(String from, String to) {
    return 'Between $from and $to';
  }

  @override
  String get gapWhyCash => 'Probably cash from an ATM, or a card payment.';

  @override
  String get gapWhyUnread =>
      'Kise couldn\'t read a message from these days. It may be this one.';

  @override
  String gapWhyOwn(String account) {
    return 'The same amount moved on your $account account.';
  }

  @override
  String gapWhyDoubled(String amount) {
    return 'Kise counted $amount that never moved the bank\'s balance. It may be counted twice.';
  }

  @override
  String gapWhyTurned(String amount) {
    return '$amount seems to be recorded the wrong way round: in instead of out, or out instead of in.';
  }

  @override
  String get gapWhyOther => 'A message may not have reached this phone.';

  @override
  String get gapCash => 'It was cash';

  @override
  String get gapFee => 'Bank charge';

  @override
  String get gapSpent => 'Something I paid';

  @override
  String get gapGot => 'Money I received';

  @override
  String get gapInterest => 'Interest or profit';

  @override
  String get gapOwn => 'Between my own accounts';

  @override
  String get gapRead => 'Read the message';

  @override
  String get gapSee => 'See it';

  @override
  String get gapRemove => 'Remove it';

  @override
  String get gapTurn => 'Turn it round';

  @override
  String get gapOther => 'Something else';

  @override
  String get gapLeave => 'Leave it';

  @override
  String get gapAdded =>
      'Added. If the real message arrives later, Kise replaces this entry with it.';

  @override
  String get gapFixed => 'Fixed';

  @override
  String gapCharges(String amount) {
    return 'Likely bank charges: $amount';
  }

  @override
  String gapInterests(String amount) {
    return 'Likely interest or profit: $amount';
  }

  @override
  String gapSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count small amounts no message explains',
      one: '1 small amount no message explains',
    );
    return '$_temp0';
  }

  @override
  String get gapAddAll => 'Add them';

  @override
  String get balMatches => 'Matches the bank';

  @override
  String balMatchesOn(String date) {
    return 'Last checked against its message of $date';
  }

  @override
  String balDiffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count differences with the bank',
      one: '1 difference with the bank',
    );
    return '$_temp0';
  }

  @override
  String get balDiffersBody =>
      'The balance is the bank\'s own. See what is missing.';

  @override
  String get balStated => 'The bank\'s own balance';

  @override
  String balStatedOn(String date) {
    return 'From its message of $date';
  }

  @override
  String get balWorkedOut => 'Worked out by Kise';

  @override
  String get balWorkedOutBody =>
      'These messages don\'t state a balance. Check your bank or wallet app now and then, and type what it shows.';

  @override
  String get balConfirm => 'Time to check this balance';

  @override
  String get payRefBody =>
      'Its transaction number is from another day than the message. It may be an old or a made-up message.';

  @override
  String get fileTitle => 'What were these for?';

  @override
  String get fileHelp =>
      'Answer once for a person or shop, and Kise files the rest by itself, before and after.';

  @override
  String fileBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments without a category',
      one: '1 payment without a category',
    );
    return '$_temp0';
  }

  @override
  String fileMonthly(String amount) {
    return '$amount every month. Is it rent?';
  }

  @override
  String filePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get fileOther => 'Something else';

  @override
  String get fileLeave => 'Leave it';

  @override
  String get fileDone => 'Everything has a category';

  @override
  String get fileNoName => 'Payment without a name';

  @override
  String fileAlso(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other payments with $name filed too',
      one: '1 other payment with $name filed too',
      zero: 'Kise will do the same for $name from now on',
    );
    return '$_temp0';
  }
}
