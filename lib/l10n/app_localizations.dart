import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Kise'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your money, only on your phone'**
  String get tagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A money tracker that keeps quiet'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Kise reads the transaction messages your bank and telebirr already send you and turns them into balances, budgets and reports.'**
  String get welcomeBody;

  /// No description provided for @promiseNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet permission. Kise cannot send anything anywhere.'**
  String get promiseNoInternet;

  /// No description provided for @promiseNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account, no sign-up, no tracking.'**
  String get promiseNoAccount;

  /// No description provided for @promiseEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Everything is stored encrypted on this phone.'**
  String get promiseEncrypted;

  /// No description provided for @promiseBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups are locked with your passphrase before they leave the app.'**
  String get promiseBackups;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @protectTitle.
  ///
  /// In en, this message translates to:
  /// **'How should Kise protect your data?'**
  String get protectTitle;

  /// No description provided for @modeDevice.
  ///
  /// In en, this message translates to:
  /// **'Phone security'**
  String get modeDevice;

  /// No description provided for @modeDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'The key is held by your phone\'s secure hardware. Opens with your fingerprint or screen lock.'**
  String get modeDeviceBody;

  /// No description provided for @modePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get modePassphrase;

  /// No description provided for @modePassphraseBody.
  ///
  /// In en, this message translates to:
  /// **'The data can only be opened with a passphrase you type. Strongest, but if you forget it the data on this phone is lost.'**
  String get modePassphraseBody;

  /// No description provided for @passphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// No description provided for @confirmPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get confirmPassphrase;

  /// No description provided for @passphraseTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters.'**
  String get passphraseTooShort;

  /// No description provided for @passphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passphrases don\'t match.'**
  String get passphraseMismatch;

  /// No description provided for @strengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get strengthWeak;

  /// No description provided for @strengthOk.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get strengthOk;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// No description provided for @useAppLock.
  ///
  /// In en, this message translates to:
  /// **'Ask for fingerprint or screen lock when opening'**
  String get useAppLock;

  /// No description provided for @smsTitle.
  ///
  /// In en, this message translates to:
  /// **'Read bank messages'**
  String get smsTitle;

  /// No description provided for @smsBody.
  ///
  /// In en, this message translates to:
  /// **'Kise only looks at messages from banks and wallets it knows, like CBE, telebirr, Awash or Dashen. Messages from people are never read.'**
  String get smsBody;

  /// No description provided for @allowSms.
  ///
  /// In en, this message translates to:
  /// **'Allow access to messages'**
  String get allowSms;

  /// No description provided for @skipSms.
  ///
  /// In en, this message translates to:
  /// **'Not now, I\'ll add transactions by hand'**
  String get skipSms;

  /// No description provided for @smsDenied.
  ///
  /// In en, this message translates to:
  /// **'Message access was not given. You can allow it later in Settings.'**
  String get smsDenied;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Reading your bank messages…'**
  String get importing;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions found'**
  String importDone(int count);

  /// No description provided for @settingUp.
  ///
  /// In en, this message translates to:
  /// **'Setting up encryption…'**
  String get settingUp;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Kise is locked'**
  String get unlockTitle;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to see your money'**
  String get unlockReason;

  /// No description provided for @wrongPassphrase.
  ///
  /// In en, this message translates to:
  /// **'That passphrase is not right.'**
  String get wrongPassphrase;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @balanceUnknown.
  ///
  /// In en, this message translates to:
  /// **'No balance yet'**
  String get balanceUnknown;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get moneyOut;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noTransactionsBody.
  ///
  /// In en, this message translates to:
  /// **'When your bank sends a message, it shows up here. You can also add cash spending with the + button.'**
  String get noTransactionsBody;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get upcoming;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @unrecognisedBanner.
  ///
  /// In en, this message translates to:
  /// **'{count} bank messages could not be read'**
  String unrecognisedBanner(int count);

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search name, note or amount'**
  String get search;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get filterIn;

  /// No description provided for @filterOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get filterOut;

  /// No description provided for @filterUncategorised.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get filterUncategorised;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @payee.
  ///
  /// In en, this message translates to:
  /// **'Paid to / received from'**
  String get payee;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get deleteConfirm;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @serviceCharge.
  ///
  /// In en, this message translates to:
  /// **'Service charge'**
  String get serviceCharge;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'Balance after'**
  String get balanceAfter;

  /// No description provided for @originalMessage.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get originalMessage;

  /// No description provided for @excludeFromTotals.
  ///
  /// In en, this message translates to:
  /// **'Leave out of totals and budgets'**
  String get excludeFromTotals;

  /// No description provided for @excludeHint.
  ///
  /// In en, this message translates to:
  /// **'For moves between your own accounts'**
  String get excludeHint;

  /// No description provided for @alwaysUseCategory.
  ///
  /// In en, this message translates to:
  /// **'Use this category for everything with \"{name}\"?'**
  String alwaysUseCategory(String name);

  /// No description provided for @updatedSimilar.
  ///
  /// In en, this message translates to:
  /// **'Updated {count} similar transactions'**
  String updatedSimilar(int count);

  /// No description provided for @budgets.
  ///
  /// In en, this message translates to:
  /// **'Monthly budgets'**
  String get budgets;

  /// No description provided for @budgetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit for a category to see how much is left.'**
  String get budgetsEmpty;

  /// No description provided for @addBudget.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get addBudget;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get limit;

  /// No description provided for @leftOf.
  ///
  /// In en, this message translates to:
  /// **'{left} left of {limit}'**
  String leftOf(String left, String limit);

  /// No description provided for @overBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String overBy(String amount);

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Saving goals'**
  String get goals;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Saving for something? Add a goal and track it here.'**
  String get goalsEmpty;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get goalName;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get target;

  /// No description provided for @savedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get savedSoFar;

  /// No description provided for @addMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get addMoney;

  /// No description provided for @deadlineOptional.
  ///
  /// In en, this message translates to:
  /// **'By date (optional)'**
  String get deadlineOptional;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @lastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get lastSixMonths;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get byCategory;

  /// No description provided for @feesByBank.
  ///
  /// In en, this message translates to:
  /// **'Fees and VAT paid'**
  String get feesByBank;

  /// No description provided for @feesExplain.
  ///
  /// In en, this message translates to:
  /// **'Service charges, levies and VAT taken by banks and wallets.'**
  String get feesExplain;

  /// No description provided for @recurring.
  ///
  /// In en, this message translates to:
  /// **'Repeating payments'**
  String get recurring;

  /// No description provided for @recurringEmpty.
  ///
  /// In en, this message translates to:
  /// **'Payments that repeat every week or month will appear here.'**
  String get recurringEmpty;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'every week'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'every month'**
  String get everyMonth;

  /// No description provided for @nothingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent this month'**
  String get nothingThisMonth;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for fingerprint or screen lock when opening'**
  String get appLockBody;

  /// No description provided for @hideContent.
  ///
  /// In en, this message translates to:
  /// **'Hide in recent apps and block screenshots'**
  String get hideContent;

  /// No description provided for @protection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get protection;

  /// No description provided for @changePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Change passphrase'**
  String get changePassphrase;

  /// No description provided for @switchToPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Switch to passphrase'**
  String get switchToPassphrase;

  /// No description provided for @switchToDevice.
  ///
  /// In en, this message translates to:
  /// **'Switch to phone security'**
  String get switchToDevice;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupNowBody.
  ///
  /// In en, this message translates to:
  /// **'Save an encrypted backup to your phone, Google Drive, Nextcloud or any storage app'**
  String get backupNowBody;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restore;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything in Kise with the backup'**
  String get restoreBody;

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore the backup from {date}? Everything currently in Kise will be replaced.'**
  String restoreConfirm(String date);

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restored;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase'**
  String get backupPassphraseTitle;

  /// No description provided for @backupPassphraseBody.
  ///
  /// In en, this message translates to:
  /// **'The backup is encrypted with this passphrase. Without it nobody, including you, can open the backup. Write it down.'**
  String get backupPassphraseBody;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate one for me'**
  String get generate;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get autoBackup;

  /// No description provided for @autoBackupOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get autoBackupOff;

  /// No description provided for @autoBackupOn.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days to {folder}'**
  String autoBackupOn(int days, String folder);

  /// No description provided for @chooseFolder.
  ///
  /// In en, this message translates to:
  /// **'Choose folder'**
  String get chooseFolder;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String lastBackup(String date);

  /// No description provided for @notABackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Kise backup.'**
  String get notABackup;

  /// No description provided for @backupDamaged.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase, or the file is damaged.'**
  String get backupDamaged;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Kise.'**
  String get backupNewer;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as spreadsheet (CSV)'**
  String get exportCsv;

  /// No description provided for @exportCsvBody.
  ///
  /// In en, this message translates to:
  /// **'Not encrypted. Anyone with the file can read it.'**
  String get exportCsvBody;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories and rules'**
  String get categories;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rules;

  /// No description provided for @rulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'When you pick a category and tick \"always use\", a rule appears here.'**
  String get rulesEmpty;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @manageAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get manageAccounts;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @unrecognised.
  ///
  /// In en, this message translates to:
  /// **'Unrecognised messages'**
  String get unrecognised;

  /// No description provided for @unrecognisedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every bank message was understood.'**
  String get unrecognisedEmpty;

  /// No description provided for @unrecognisedHelp.
  ///
  /// In en, this message translates to:
  /// **'These messages look like bank alerts but Kise could not read them. You can add them by hand.'**
  String get unrecognisedHelp;

  /// No description provided for @addByHand.
  ///
  /// In en, this message translates to:
  /// **'Add by hand'**
  String get addByHand;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Check for new messages'**
  String get rescan;

  /// No description provided for @rescanDone.
  ///
  /// In en, this message translates to:
  /// **'{count} new transactions'**
  String rescanDone(int count);

  /// No description provided for @eraseAll.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get eraseAll;

  /// No description provided for @eraseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Erase every transaction, budget and goal on this phone? This cannot be undone. Make a backup first if you may need it.'**
  String get eraseConfirm;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About and privacy'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Kise is free, open-source software (GPL-3.0). It has no internet permission, no analytics and no ads. Your data never leaves your phone unless you export or back it up yourself.'**
  String get aboutBody;

  /// No description provided for @messageAccess.
  ///
  /// In en, this message translates to:
  /// **'Message access'**
  String get messageAccess;

  /// No description provided for @allowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get allowed;

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get notAllowed;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {what}'**
  String error(String what);

  /// No description provided for @onlyThisOne.
  ///
  /// In en, this message translates to:
  /// **'Only this one'**
  String get onlyThisOne;

  /// No description provided for @always.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get always;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @writeItDown.
  ///
  /// In en, this message translates to:
  /// **'Write this down and keep it somewhere safe. Kise cannot show it again.'**
  String get writeItDown;

  /// No description provided for @appLockNeedsScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock in your phone\'s settings first.'**
  String get appLockNeedsScreenLock;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return LAm();
    case 'en':
      return LEn();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
