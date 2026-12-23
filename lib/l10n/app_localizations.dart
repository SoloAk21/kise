import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';
import 'app_localizations_so.dart';
import 'app_localizations_ti.dart';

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
    Locale('om'),
    Locale('so'),
    Locale('ti'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Kise'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'A money tracker that keeps quiet'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Kise reads the transaction messages your bank and Telebirr already send you and turns them into balances, budgets and reports.'**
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
  /// **'Backups are locked before they leave the app.'**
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
  /// **'Kise saves only messages from banks and wallets, like CBE, Telebirr, Awash or Dashen. One-time codes (OTP) are skipped, and messages from people are never saved.'**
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
  /// **'Fees by bank'**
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
  /// **'{days, plural, =1{Every day} other{Every {days} days}} to {folder}'**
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
  /// **'This backup didn\'t open. It may be from a different Google account, or the file is damaged.'**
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
  /// **'When you file a payment under a category, its payee appears here and Kise files the rest the same way.'**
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

  /// No description provided for @teachKise.
  ///
  /// In en, this message translates to:
  /// **'Teach Kise'**
  String get teachKise;

  /// No description provided for @teachKiseHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick what this message says. Kise will read messages like it the same way from now on.'**
  String get teachKiseHelp;

  /// No description provided for @teachAmount.
  ///
  /// In en, this message translates to:
  /// **'Which figure is the amount?'**
  String get teachAmount;

  /// No description provided for @teachBalance.
  ///
  /// In en, this message translates to:
  /// **'Which figure is the balance? (if shown)'**
  String get teachBalance;

  /// No description provided for @noneShown.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneShown;

  /// No description provided for @teachSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Kise will read messages like this one.'**
  String get teachSaved;

  /// No description provided for @inOutChart.
  ///
  /// In en, this message translates to:
  /// **'Chart of money in and out per month'**
  String get inOutChart;

  /// No description provided for @taughtFormats.
  ///
  /// In en, this message translates to:
  /// **'Formats you taught Kise'**
  String get taughtFormats;

  /// No description provided for @taughtFormatsBody.
  ///
  /// In en, this message translates to:
  /// **'{count} message shapes. Tap to forget them; transactions already saved stay.'**
  String taughtFormatsBody(int count);

  /// No description provided for @forgetTaughtTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget formats you taught?'**
  String get forgetTaughtTitle;

  /// No description provided for @forgetTaughtBody.
  ///
  /// In en, this message translates to:
  /// **'Kise will stop reading these message shapes on its own. Transactions already saved stay as they are.'**
  String get forgetTaughtBody;

  /// No description provided for @forget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get forget;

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

  /// No description provided for @accountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 account} other{{count} accounts}}'**
  String accountsCount(int count);

  /// No description provided for @achievedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} achieved'**
  String achievedCount(int count);

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add a recurring payment'**
  String get addRecurring;

  /// No description provided for @balanceOf.
  ///
  /// In en, this message translates to:
  /// **'Balance of'**
  String get balanceOf;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @capExplain.
  ///
  /// In en, this message translates to:
  /// **'A ceiling for everything you spend in a month. Home then shows what you can spend today.'**
  String get capExplain;

  /// No description provided for @capSuggestionBody.
  ///
  /// In en, this message translates to:
  /// **'You spend about {amount} a month. Set a ceiling on it.'**
  String capSuggestionBody(String amount);

  /// No description provided for @capSuggestionNoData.
  ///
  /// In en, this message translates to:
  /// **'Set a ceiling for a month of spending.'**
  String get capSuggestionNoData;

  /// No description provided for @capSuggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cap monthly spending'**
  String get capSuggestionTitle;

  /// No description provided for @cashSaved.
  ///
  /// In en, this message translates to:
  /// **'Cash balance set to {amount}'**
  String cashSaved(String amount);

  /// No description provided for @checkMessages.
  ///
  /// In en, this message translates to:
  /// **'Check for new messages'**
  String get checkMessages;

  /// No description provided for @coinsAndOther.
  ///
  /// In en, this message translates to:
  /// **'Coins and other'**
  String get coinsAndOther;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmDetected.
  ///
  /// In en, this message translates to:
  /// **'Kise found payments that repeat. Confirm the real ones below.'**
  String get confirmDetected;

  /// No description provided for @countCash.
  ///
  /// In en, this message translates to:
  /// **'Count cash'**
  String get countCash;

  /// No description provided for @countCashBody.
  ///
  /// In en, this message translates to:
  /// **'Count the notes in your pocket and Kise keeps the cash balance.'**
  String get countCashBody;

  /// No description provided for @createGoal.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get createGoal;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @detectedForYou.
  ///
  /// In en, this message translates to:
  /// **'Detected for you ({count})'**
  String detectedForYou(int count);

  /// No description provided for @dismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get dismissed;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get editGoal;

  /// No description provided for @emergencyFund.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get emergencyFund;

  /// No description provided for @emergencySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Three months of expenses, about {amount}, kept across your wallets.'**
  String emergencySuggestion(String amount);

  /// No description provided for @ethiopian.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian'**
  String get ethiopian;

  /// No description provided for @everyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get everyYear;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportJson;

  /// No description provided for @exportJsonBody.
  ///
  /// In en, this message translates to:
  /// **'Everything as a readable file, for other apps'**
  String get exportJsonBody;

  /// No description provided for @exportJsonWarning.
  ///
  /// In en, this message translates to:
  /// **'This file is not encrypted. Anyone who gets it can read every transaction and message. Use an encrypted backup to keep a copy.'**
  String get exportJsonWarning;

  /// No description provided for @goalBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get goalBalance;

  /// No description provided for @goalBalanceBody.
  ///
  /// In en, this message translates to:
  /// **'Progress follows the balance of the wallets you pick, for example an emergency fund.'**
  String get goalBalanceBody;

  /// No description provided for @goalManual.
  ///
  /// In en, this message translates to:
  /// **'Saved by hand'**
  String get goalManual;

  /// No description provided for @goalManualBody.
  ///
  /// In en, this message translates to:
  /// **'You add money to it yourself.'**
  String get goalManualBody;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @gregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorian;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @hideAmountsBody.
  ///
  /// In en, this message translates to:
  /// **'Mask every amount until you tap the eye on Home'**
  String get hideAmountsBody;

  /// No description provided for @leftThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} left this month'**
  String leftThisMonth(String amount);

  /// No description provided for @matchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String matchPercent(int percent);

  /// No description provided for @monthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthLabel;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @monthlyCap.
  ///
  /// In en, this message translates to:
  /// **'Monthly cap'**
  String get monthlyCap;

  /// No description provided for @monthsOfExpenses.
  ///
  /// In en, this message translates to:
  /// **'About {months} months of expenses'**
  String monthsOfExpenses(String months);

  /// No description provided for @mtd.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get mtd;

  /// No description provided for @nDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String nDays(int count);

  /// No description provided for @nMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String nMonths(int count);

  /// No description provided for @nWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String nWeeks(int count);

  /// No description provided for @nearLimitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} near limit'**
  String nearLimitCount(int count);

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get nextPayment;

  /// No description provided for @noPeople.
  ///
  /// In en, this message translates to:
  /// **'No people yet'**
  String get noPeople;

  /// No description provided for @noPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'People you send money to or get money from show up here.'**
  String get noPeopleBody;

  /// No description provided for @nothingRecurring.
  ///
  /// In en, this message translates to:
  /// **'Nothing recurring yet'**
  String get nothingRecurring;

  /// No description provided for @nothingRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'Rent, subscriptions and other regular payments appear here once they repeat, or add one yourself.'**
  String get nothingRecurringBody;

  /// No description provided for @onTrackCount.
  ///
  /// In en, this message translates to:
  /// **'{count} on track'**
  String onTrackCount(int count);

  /// No description provided for @otherAccounts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Other (1 account)} other{Other ({count} accounts)}}'**
  String otherAccounts(int count);

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'Recurring per month'**
  String get perMonth;

  /// No description provided for @recurringTab.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringTab;

  /// No description provided for @resetsIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{resets {date} · in 1 day} other{resets {date} · in {count} days}}'**
  String resetsIn(String date, int count);

  /// No description provided for @restoreItem.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreItem;

  /// No description provided for @runway.
  ///
  /// In en, this message translates to:
  /// **'Lasts {span} at {perDay} a day'**
  String runway(String span, String perDay);

  /// No description provided for @saveCashBalance.
  ///
  /// In en, this message translates to:
  /// **'Save as cash balance'**
  String get saveCashBalance;

  /// No description provided for @savingsWallets.
  ///
  /// In en, this message translates to:
  /// **'Savings wallets'**
  String get savingsWallets;

  /// No description provided for @seenTimes.
  ///
  /// In en, this message translates to:
  /// **'seen {count}×'**
  String seenTimes(int count);

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count} more)'**
  String showMore(int count);

  /// No description provided for @spendingCap.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending cap'**
  String get spendingCap;

  /// No description provided for @spentWithoutBudget.
  ///
  /// In en, this message translates to:
  /// **'Spent without a budget this month'**
  String get spentWithoutBudget;

  /// No description provided for @stopTracking.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get stopTracking;

  /// No description provided for @toGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String toGo(String amount);

  /// No description provided for @todayYouCanSpend.
  ///
  /// In en, this message translates to:
  /// **'Today you can spend'**
  String get todayYouCanSpend;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @txnCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String txnCount(int count);

  /// No description provided for @wallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get wallets;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @yourAverage.
  ///
  /// In en, this message translates to:
  /// **'Your monthly average: {amount}'**
  String yourAverage(String amount);

  /// No description provided for @yourRecurring.
  ///
  /// In en, this message translates to:
  /// **'Your recurring payments'**
  String get yourRecurring;

  /// No description provided for @googleBackup.
  ///
  /// In en, this message translates to:
  /// **'Google backup'**
  String get googleBackup;

  /// No description provided for @googleBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Encrypted, in your own Google account. Comes back on a new phone.'**
  String get googleBackupBody;

  /// No description provided for @googleBackupHelp.
  ///
  /// In en, this message translates to:
  /// **'Kise encrypts a copy with this passphrase. Android keeps it in your Google account with your phone backup and puts it back when you install Kise on a new or reset phone. Only this passphrase opens it.'**
  String get googleBackupHelp;

  /// No description provided for @backupFound.
  ///
  /// In en, this message translates to:
  /// **'Backup found'**
  String get backupFound;

  /// No description provided for @backupFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Your Google backup from {date} is on this phone. Bring back all your history?'**
  String backupFoundBody(String date);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get chooseFile;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Transaction alerts'**
  String get alerts;

  /// No description provided for @alertsBody.
  ///
  /// In en, this message translates to:
  /// **'Notify me when a bank message arrives'**
  String get alertsBody;

  /// No description provided for @alertsDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Kise in Android settings'**
  String get alertsDenied;

  /// No description provided for @alertPublic.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get alertPublic;

  /// No description provided for @alertChannel.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get alertChannel;

  /// No description provided for @equbIdir.
  ///
  /// In en, this message translates to:
  /// **'Equb & Idir'**
  String get equbIdir;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get addGroup;

  /// No description provided for @editGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get editGroup;

  /// No description provided for @groupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Track your Equb rounds and Idir fees here.'**
  String get groupsEmpty;

  /// No description provided for @equb.
  ///
  /// In en, this message translates to:
  /// **'Equb'**
  String get equb;

  /// No description provided for @idir.
  ///
  /// In en, this message translates to:
  /// **'Idir'**
  String get idir;

  /// No description provided for @eachPayment.
  ///
  /// In en, this message translates to:
  /// **'Each payment'**
  String get eachPayment;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @firstPayment.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get firstPayment;

  /// No description provided for @myTurnOptional.
  ///
  /// In en, this message translates to:
  /// **'My turn to collect (optional)'**
  String get myTurnOptional;

  /// No description provided for @roundsPaid.
  ///
  /// In en, this message translates to:
  /// **'Rounds paid'**
  String get roundsPaid;

  /// No description provided for @paidThisRound.
  ///
  /// In en, this message translates to:
  /// **'Paid this round'**
  String get paidThisRound;

  /// No description provided for @potReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'I received the pot'**
  String get potReceivedLabel;

  /// No description provided for @paidSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid so far'**
  String paidSoFar(String amount);

  /// No description provided for @potOn.
  ///
  /// In en, this message translates to:
  /// **'Pot {amount} on {date}'**
  String potOn(String amount, String date);

  /// No description provided for @nextPaymentOn.
  ///
  /// In en, this message translates to:
  /// **'Next payment {date}'**
  String nextPaymentOn(String date);

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @addLoan.
  ///
  /// In en, this message translates to:
  /// **'Add loan'**
  String get addLoan;

  /// No description provided for @editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get editLoan;

  /// No description provided for @loansEmpty.
  ///
  /// In en, this message translates to:
  /// **'Money you lent or borrowed, with due dates.'**
  String get loansEmpty;

  /// No description provided for @iLent.
  ///
  /// In en, this message translates to:
  /// **'I lent'**
  String get iLent;

  /// No description provided for @iBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I borrowed'**
  String get iBorrowed;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get personName;

  /// No description provided for @owedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you {amount}'**
  String owedToYou(String amount);

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String youOwe(String amount);

  /// No description provided for @repaidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Repaid so far'**
  String get repaidSoFar;

  /// No description provided for @addRepayment.
  ///
  /// In en, this message translates to:
  /// **'Add repayment'**
  String get addRepayment;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @rollover.
  ///
  /// In en, this message translates to:
  /// **'Carry unspent money to next month'**
  String get rollover;

  /// No description provided for @carriedOver.
  ///
  /// In en, this message translates to:
  /// **'+{amount} from last month'**
  String carriedOver(String amount);

  /// No description provided for @savedOfIncome.
  ///
  /// In en, this message translates to:
  /// **'Saved {pct}%'**
  String savedOfIncome(String pct);

  /// No description provided for @spendingUp.
  ///
  /// In en, this message translates to:
  /// **'+{pct}%'**
  String spendingUp(String pct);

  /// No description provided for @spendingDown.
  ///
  /// In en, this message translates to:
  /// **'−{pct}%'**
  String spendingDown(String pct);

  /// No description provided for @monthEnd.
  ///
  /// In en, this message translates to:
  /// **'Month-end estimate'**
  String get monthEnd;

  /// No description provided for @monthEndBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s balance, less your usual spending, plus usual income still to come'**
  String get monthEndBody;

  /// No description provided for @feesThisYear.
  ///
  /// In en, this message translates to:
  /// **'Fees this year'**
  String get feesThisYear;

  /// No description provided for @feesYearBody.
  ///
  /// In en, this message translates to:
  /// **'{count} charges'**
  String feesYearBody(String count);

  /// No description provided for @backupStale.
  ///
  /// In en, this message translates to:
  /// **'No backup in the last 7 days'**
  String get backupStale;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccounts;

  /// No description provided for @minAmount.
  ///
  /// In en, this message translates to:
  /// **'From amount'**
  String get minAmount;

  /// No description provided for @maxAmount.
  ///
  /// In en, this message translates to:
  /// **'To amount'**
  String get maxAmount;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearFilters;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @copyRedacted.
  ///
  /// In en, this message translates to:
  /// **'Copy without private details'**
  String get copyRedacted;

  /// No description provided for @recurringCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} =1{1 active} other{{count} active}}'**
  String recurringCount(int count);

  /// No description provided for @backupWhere.
  ///
  /// In en, this message translates to:
  /// **'Where should backups go?'**
  String get backupWhere;

  /// No description provided for @backupToDrive.
  ///
  /// In en, this message translates to:
  /// **'Google Drive'**
  String get backupToDrive;

  /// No description provided for @backupToDriveBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your Google account and a folder in Drive. Kise keeps one encrypted file there up to date, and the Drive app uploads it.'**
  String get backupToDriveBody;

  /// No description provided for @backupToFolder.
  ///
  /// In en, this message translates to:
  /// **'A folder'**
  String get backupToFolder;

  /// No description provided for @backupToFolderBody.
  ///
  /// In en, this message translates to:
  /// **'On this phone, a memory card, or another storage app. Keeps the last 5 copies.'**
  String get backupToFolderBody;

  /// No description provided for @chooseInDrive.
  ///
  /// In en, this message translates to:
  /// **'Choose in Drive'**
  String get chooseInDrive;

  /// No description provided for @driveHint.
  ///
  /// In en, this message translates to:
  /// **'In the next screen, open the menu, choose Drive and your account, then Save.'**
  String get driveHint;

  /// No description provided for @alertBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get alertBalance;

  /// No description provided for @budgetChannel.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetChannel;

  /// No description provided for @budgetNearTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {pct}% used'**
  String budgetNearTitle(String name, int pct);

  /// No description provided for @budgetOverTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · over budget'**
  String budgetOverTitle(String name);

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @spentTodayShort.
  ///
  /// In en, this message translates to:
  /// **'Today −{amount}'**
  String spentTodayShort(String amount);

  /// No description provided for @alertFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get alertFrom;

  /// No description provided for @alertTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get alertTo;

  /// No description provided for @alertAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get alertAccount;

  /// No description provided for @alertFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get alertFee;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @accountsShort.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsShort;

  /// No description provided for @scamTitle.
  ///
  /// In en, this message translates to:
  /// **'Possible scam message'**
  String get scamTitle;

  /// No description provided for @scamBody.
  ///
  /// In en, this message translates to:
  /// **'Banks never ask for your PIN or code by SMS. Don\'t tap links or reply.'**
  String get scamBody;

  /// No description provided for @popupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Kise'**
  String get popupOpen;

  /// No description provided for @popupStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get popupStop;

  /// No description provided for @popupCard.
  ///
  /// In en, this message translates to:
  /// **'Pop-up card'**
  String get popupCard;

  /// No description provided for @popupCardBody.
  ///
  /// In en, this message translates to:
  /// **'Kise card over the screen when money moves'**
  String get popupCardBody;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @privacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get privacySecurity;

  /// No description provided for @alertsSection.
  ///
  /// In en, this message translates to:
  /// **'Alerts and messages'**
  String get alertsSection;

  /// No description provided for @accountsAndData.
  ///
  /// In en, this message translates to:
  /// **'Accounts and categories'**
  String get accountsAndData;

  /// No description provided for @aboutKise.
  ///
  /// In en, this message translates to:
  /// **'About Kise'**
  String get aboutKise;

  /// No description provided for @aboutShort.
  ///
  /// In en, this message translates to:
  /// **'Private, offline, open source'**
  String get aboutShort;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @stateOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get stateOn;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stateOff;

  /// No description provided for @exportSection.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportSection;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Spending vs last month'**
  String get vsLastMonth;

  /// No description provided for @savedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedLabel;

  /// No description provided for @alertsStepTitle.
  ///
  /// In en, this message translates to:
  /// **'See money move at a glance'**
  String get alertsStepTitle;

  /// No description provided for @alertsStepBody.
  ///
  /// In en, this message translates to:
  /// **'When a bank message arrives, Kise shows a notification and a card over the screen. Android will ask you to allow notifications and \"Display over other apps\" for Kise.'**
  String get alertsStepBody;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @popupAsk.
  ///
  /// In en, this message translates to:
  /// **'Show a Kise card when money moves?'**
  String get popupAsk;

  /// No description provided for @backupStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep a copy in your Google account'**
  String get backupStepTitle;

  /// No description provided for @backupStepBody.
  ///
  /// In en, this message translates to:
  /// **'If this phone is lost or reset, Kise brings everything back. The copy is locked before it leaves the app, and Android\'s own phone backup keeps it; Kise itself never goes online.'**
  String get backupStepBody;

  /// No description provided for @backupStepSamePass.
  ///
  /// In en, this message translates to:
  /// **'Locked with the passphrase you just chose.'**
  String get backupStepSamePass;

  /// No description provided for @backupStepNewPass.
  ///
  /// In en, this message translates to:
  /// **'Pick a backup passphrase and write it down. You\'ll need it on a new phone.'**
  String get backupStepNewPass;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now to Google'**
  String get syncNow;

  /// No description provided for @syncQueued.
  ///
  /// In en, this message translates to:
  /// **'Copy updated. Android uploads it with your next phone backup, usually overnight on Wi-Fi.'**
  String get syncQueued;

  /// No description provided for @manageGoogleBackup.
  ///
  /// In en, this message translates to:
  /// **'Google account and phone backup'**
  String get manageGoogleBackup;

  /// No description provided for @manageGoogleBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the account, or check that phone backup is on'**
  String get manageGoogleBackupBody;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @addYourName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get addYourName;

  /// No description provided for @nameOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Only shown on this phone'**
  String get nameOnlyHere;

  /// No description provided for @usingSince.
  ///
  /// In en, this message translates to:
  /// **'Using Kise since {date}'**
  String usingSince(String date);

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @savedItems.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedItems;

  /// No description provided for @backupStatus.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupStatus;

  /// No description provided for @backupOffAll.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupOffAll;

  /// No description provided for @googleBackupOnAt.
  ///
  /// In en, this message translates to:
  /// **'Google backup on · {date}'**
  String googleBackupOnAt(String date);

  /// No description provided for @googleBackupWaiting.
  ///
  /// In en, this message translates to:
  /// **'Google backup on · waiting for first copy'**
  String get googleBackupWaiting;

  /// No description provided for @folderBackupAt.
  ///
  /// In en, this message translates to:
  /// **'Folder backup · {date}'**
  String folderBackupAt(String date);

  /// No description provided for @onThisPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this phone. Kise has no account and no server.'**
  String get onThisPhoneOnly;

  /// No description provided for @homePeriod.
  ///
  /// In en, this message translates to:
  /// **'Home opens on'**
  String get homePeriod;

  /// No description provided for @pairTransfers.
  ///
  /// In en, this message translates to:
  /// **'Spot moves between my accounts'**
  String get pairTransfers;

  /// No description provided for @pairTransfersBody.
  ///
  /// In en, this message translates to:
  /// **'Money sent from one of your accounts and received in another within 15 minutes is left out of spending and income'**
  String get pairTransfersBody;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @helpBody.
  ///
  /// In en, this message translates to:
  /// **'Answers to common questions'**
  String get helpBody;

  /// No description provided for @faq1Q.
  ///
  /// In en, this message translates to:
  /// **'Why is my balance different from the bank\'s?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In en, this message translates to:
  /// **'Kise works out balances from the messages it has read. If a message was missed or deleted, the balance can drift. Most bank messages include the new balance, so Kise corrects itself with the next one.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In en, this message translates to:
  /// **'A transaction has the wrong category'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In en, this message translates to:
  /// **'Open it and pick the right category. Kise offers to use it for every transaction from the same name.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In en, this message translates to:
  /// **'My bank\'s messages don\'t show up'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In en, this message translates to:
  /// **'Kise reads the banks and wallets it knows, and any sender you mark as your bank. Go to Settings > Banks and wallets: senders on your phone that send amounts are listed there. Tap yours and pick the bank, or Another bank. Its old messages are read too.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In en, this message translates to:
  /// **'Alerts arrive late or not at all'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In en, this message translates to:
  /// **'Some phones (Tecno, Infinix, Itel, Xiaomi and others) stop apps in the background to save battery. Go to Settings > Alerts > Keep alerts working, and allow Kise.'**
  String get faq4A;

  /// No description provided for @faq5Q.
  ///
  /// In en, this message translates to:
  /// **'How do I keep my data if I lose my phone?'**
  String get faq5Q;

  /// No description provided for @faq5A.
  ///
  /// In en, this message translates to:
  /// **'Keep Google backup on in Settings > Backup. It saves a locked copy by itself every few hours. For a second copy, turn on automatic backups to a folder. For a second way in, set a backup password in Settings > Backup.'**
  String get faq5A;

  /// No description provided for @faq6Q.
  ///
  /// In en, this message translates to:
  /// **'How do I move to a new phone?'**
  String get faq6Q;

  /// No description provided for @faq6A.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the same Google account on the new phone and, when it asks, enter your old phone\'s screen lock so Android restores your apps. Install Kise and it brings everything back by itself. Without that, use \"Back up now\" on the old phone and Settings > Backup > Restore from backup on the new one.'**
  String get faq6A;

  /// No description provided for @faq7Q.
  ///
  /// In en, this message translates to:
  /// **'Can anyone else see my money?'**
  String get faq7Q;

  /// No description provided for @faq7A.
  ///
  /// In en, this message translates to:
  /// **'No. Kise has no internet permission and no account. Your data is encrypted on this phone. Your backups are locked with a key that only travels inside Google\'s end-to-end encrypted phone backup, which only your screen lock opens.'**
  String get faq7A;

  /// No description provided for @faq8Q.
  ///
  /// In en, this message translates to:
  /// **'I forgot my passphrase'**
  String get faq8Q;

  /// No description provided for @faq8A.
  ///
  /// In en, this message translates to:
  /// **'Nobody can recover it, not even the developer. Backups don\'t use a passphrase, so they still come back on a new phone with your Google account and screen lock. If you chose a passphrase to open Kise and forget it, the data on this phone can\'t be opened, but a backup can restore it.'**
  String get faq8A;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem or a missing bank'**
  String get reportProblem;

  /// No description provided for @reportProblemBody.
  ///
  /// In en, this message translates to:
  /// **'Opens Kise\'s page on GitHub in your browser. Never include account numbers.'**
  String get reportProblemBody;

  /// No description provided for @shareToDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Send to the developer'**
  String get shareToDeveloper;

  /// No description provided for @shareSubject.
  ///
  /// In en, this message translates to:
  /// **'Kise: a message it couldn\'t read'**
  String get shareSubject;

  /// No description provided for @batteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep alerts working'**
  String get batteryTitle;

  /// No description provided for @batteryOff.
  ///
  /// In en, this message translates to:
  /// **'Your phone may stop Kise in the background. Tap, then choose Allow or Don\'t optimise for Kise.'**
  String get batteryOff;

  /// No description provided for @batteryOn.
  ///
  /// In en, this message translates to:
  /// **'Kise can run in the background.'**
  String get batteryOn;

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdates;

  /// No description provided for @checkUpdatesBody.
  ///
  /// In en, this message translates to:
  /// **'Opens the download page in your browser'**
  String get checkUpdatesBody;

  /// No description provided for @autoBackupNote.
  ///
  /// In en, this message translates to:
  /// **'Automatic: Google\'s phone backup locks it with your screen lock. Nothing to remember; on a new phone, sign in to the same Google account and enter your old screen lock.'**
  String get autoBackupNote;

  /// No description provided for @bkAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Backed up automatically'**
  String get bkAutoTitle;

  /// No description provided for @bkAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing to remember. On a new phone, sign in to the same Google account and enter your old screen lock; Kise brings everything back.'**
  String get bkAutoBody;

  /// No description provided for @bkPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked with your backup passphrase'**
  String get bkPassTitle;

  /// No description provided for @bkPassBody.
  ///
  /// In en, this message translates to:
  /// **'On a new phone, install Kise and type this passphrase. Keep it written down somewhere safe.'**
  String get bkPassBody;

  /// No description provided for @bkOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Not backed up'**
  String get bkOffTitle;

  /// No description provided for @bkOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on Google backup so a lost phone doesn\'t mean lost money records.'**
  String get bkOffBody;

  /// No description provided for @nkReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get nkReceived;

  /// No description provided for @nkSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get nkSent;

  /// No description provided for @nkPaid.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get nkPaid;

  /// No description provided for @nkAirtime.
  ///
  /// In en, this message translates to:
  /// **'Airtime'**
  String get nkAirtime;

  /// No description provided for @nkCash.
  ///
  /// In en, this message translates to:
  /// **'Cash withdrawal'**
  String get nkCash;

  /// No description provided for @nkRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get nkRefund;

  /// No description provided for @nkReason.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get nkReason;

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct balance'**
  String get correctBalance;

  /// No description provided for @correctBalanceBody.
  ///
  /// In en, this message translates to:
  /// **'Type the balance your bank or wallet app shows right now. New messages carry on from it.'**
  String get correctBalanceBody;

  /// No description provided for @balanceSet.
  ///
  /// In en, this message translates to:
  /// **'Balance set to {amount}'**
  String balanceSet(String amount);

  /// No description provided for @secBanks.
  ///
  /// In en, this message translates to:
  /// **'Banks and wallets'**
  String get secBanks;

  /// No description provided for @secBanksSub.
  ///
  /// In en, this message translates to:
  /// **'{n} supported · add yours'**
  String secBanksSub(int n);

  /// No description provided for @secMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get secMessages;

  /// No description provided for @secAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get secAlerts;

  /// No description provided for @secFiles.
  ///
  /// In en, this message translates to:
  /// **'Files and export'**
  String get secFiles;

  /// No description provided for @banksBody.
  ///
  /// In en, this message translates to:
  /// **'Kise reads only messages from these senders. If your bank is missing, pick it from the list below or add its sender.'**
  String get banksBody;

  /// No description provided for @foundOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Found on your phone'**
  String get foundOnPhone;

  /// No description provided for @foundBody.
  ///
  /// In en, this message translates to:
  /// **'These senders sent messages with amounts in birr. Tap the one that is your bank.'**
  String get foundBody;

  /// No description provided for @foundNone.
  ///
  /// In en, this message translates to:
  /// **'No other senders with money messages on this phone.'**
  String get foundNone;

  /// No description provided for @moneyMessages.
  ///
  /// In en, this message translates to:
  /// **'{n} messages with amounts'**
  String moneyMessages(int n);

  /// No description provided for @whichBank.
  ///
  /// In en, this message translates to:
  /// **'Which bank sends these?'**
  String get whichBank;

  /// No description provided for @otherBank.
  ///
  /// In en, this message translates to:
  /// **'Another bank'**
  String get otherBank;

  /// No description provided for @bankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get bankName;

  /// No description provided for @yourSenders.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get yourSenders;

  /// No description provided for @addSender.
  ///
  /// In en, this message translates to:
  /// **'Add a sender by name'**
  String get addSender;

  /// No description provided for @senderHint.
  ///
  /// In en, this message translates to:
  /// **'Sender name, as Messages shows it'**
  String get senderHint;

  /// No description provided for @senderAdded.
  ///
  /// In en, this message translates to:
  /// **'Kise now reads {name}'**
  String senderAdded(String name);

  /// No description provided for @supportedBanks.
  ///
  /// In en, this message translates to:
  /// **'Supported banks and wallets ({n})'**
  String supportedBanks(int n);

  /// No description provided for @removeSender.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeSender;

  /// No description provided for @countInTotal.
  ///
  /// In en, this message translates to:
  /// **'Count in net worth'**
  String get countInTotal;

  /// No description provided for @countInTotalBody.
  ///
  /// In en, this message translates to:
  /// **'Turn off for someone else\'s SIM or an account you don\'t use'**
  String get countInTotalBody;

  /// No description provided for @notCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get notCounted;

  /// No description provided for @findBank.
  ///
  /// In en, this message translates to:
  /// **'Bank not read?'**
  String get findBank;

  /// No description provided for @findBankBody.
  ///
  /// In en, this message translates to:
  /// **'Mark the sender as your bank and Kise reads it from now on, old messages too.'**
  String get findBankBody;

  /// No description provided for @feesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fees and VAT'**
  String get feesTitle;

  /// No description provided for @feesWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get feesWeek;

  /// No description provided for @feesMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get feesMonth;

  /// No description provided for @feesYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get feesYear;

  /// No description provided for @feesPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid in charges'**
  String get feesPaid;

  /// No description provided for @feesCount.
  ///
  /// In en, this message translates to:
  /// **'On {n} transactions'**
  String feesCount(int n);

  /// No description provided for @feesUp.
  ///
  /// In en, this message translates to:
  /// **'{pct}% more than the period before'**
  String feesUp(String pct);

  /// No description provided for @feesDown.
  ///
  /// In en, this message translates to:
  /// **'{pct}% less than the period before'**
  String feesDown(String pct);

  /// No description provided for @feesService.
  ///
  /// In en, this message translates to:
  /// **'Service charges and levies'**
  String get feesService;

  /// No description provided for @feesVat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get feesVat;

  /// No description provided for @feesNone.
  ///
  /// In en, this message translates to:
  /// **'No charges in this period.'**
  String get feesNone;

  /// No description provided for @feesBiggest.
  ///
  /// In en, this message translates to:
  /// **'Biggest charges'**
  String get feesBiggest;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @feesOpen.
  ///
  /// In en, this message translates to:
  /// **'See what charges cost you by week, month and year'**
  String get feesOpen;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @movedToTrash.
  ///
  /// In en, this message translates to:
  /// **'Moved to trash'**
  String get movedToTrash;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @emptyTrashBody.
  ///
  /// In en, this message translates to:
  /// **'These transactions will be gone for good.'**
  String get emptyTrashBody;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmpty;

  /// No description provided for @trashBody.
  ///
  /// In en, this message translates to:
  /// **'Deleted transactions stay here for 30 days. Restore one and your balance comes back too.'**
  String get trashBody;

  /// No description provided for @restoreOne.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreOne;

  /// No description provided for @txRestored.
  ///
  /// In en, this message translates to:
  /// **'Transaction restored'**
  String get txRestored;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} days left'**
  String daysLeft(int n);

  /// No description provided for @trashRow.
  ///
  /// In en, this message translates to:
  /// **'{n} deleted, kept 30 days'**
  String trashRow(int n);

  /// No description provided for @packagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone packages'**
  String get packagesTitle;

  /// No description provided for @packageEndsTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} ends soon'**
  String packageEndsTitle(String name);

  /// No description provided for @packageEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Use it or renew before {time}'**
  String packageEndsAt(String time);

  /// No description provided for @packageUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String packageUntil(String date);

  /// No description provided for @packageUsed.
  ///
  /// In en, this message translates to:
  /// **'{pct}% used'**
  String packageUsed(int pct);

  /// No description provided for @packageLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} left'**
  String packageLeft(String left);

  /// No description provided for @packagesNote.
  ///
  /// In en, this message translates to:
  /// **'From your operator\'s messages. Kise only reads them, nothing is sent.'**
  String get packagesNote;

  /// No description provided for @readPackages.
  ///
  /// In en, this message translates to:
  /// **'Show phone packages'**
  String get readPackages;

  /// No description provided for @readPackagesBody.
  ///
  /// In en, this message translates to:
  /// **'Data, minutes and SMS left, from 994 and Safaricom messages'**
  String get readPackagesBody;

  /// No description provided for @stopReadingBody.
  ///
  /// In en, this message translates to:
  /// **'Turn one off and Kise stops reading its messages, alerts included. What\'s already saved stays.'**
  String get stopReadingBody;

  /// No description provided for @notRead.
  ///
  /// In en, this message translates to:
  /// **'Not read'**
  String get notRead;

  /// No description provided for @loanChannel.
  ///
  /// In en, this message translates to:
  /// **'Loan reminders'**
  String get loanChannel;

  /// No description provided for @loanDueLent.
  ///
  /// In en, this message translates to:
  /// **'{person} owes you {amount}'**
  String loanDueLent(String person, String amount);

  /// No description provided for @loanDueBorrowed.
  ///
  /// In en, this message translates to:
  /// **'You owe {person} {amount}'**
  String loanDueBorrowed(String person, String amount);

  /// No description provided for @loanDueIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Due tomorrow} other{Due in {n} days}}'**
  String loanDueIn(int n);

  /// No description provided for @loanDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get loanDueToday;

  /// No description provided for @loanOverdue.
  ///
  /// In en, this message translates to:
  /// **'The due date has passed'**
  String get loanOverdue;

  /// No description provided for @splitBill.
  ///
  /// In en, this message translates to:
  /// **'Split with friends'**
  String get splitBill;

  /// No description provided for @splitBillBody.
  ///
  /// In en, this message translates to:
  /// **'Each share is added to People as money owed to you'**
  String get splitBillBody;

  /// No description provided for @splitNames.
  ///
  /// In en, this message translates to:
  /// **'Who shared it?'**
  String get splitNames;

  /// No description provided for @splitNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Names, separated by commas'**
  String get splitNamesHint;

  /// No description provided for @splitIncludeMe.
  ///
  /// In en, this message translates to:
  /// **'I paid a share too'**
  String get splitIncludeMe;

  /// No description provided for @splitEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String splitEach(String amount);

  /// No description provided for @splitDone.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person owes you {amount}} other{{n} people owe you {amount} each}}'**
  String splitDone(int n, String amount);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @lookBack.
  ///
  /// In en, this message translates to:
  /// **'Look back'**
  String get lookBack;

  /// No description provided for @wrappedOpen.
  ///
  /// In en, this message translates to:
  /// **'Your year with Kise'**
  String get wrappedOpen;

  /// No description provided for @wrappedOpenBody.
  ///
  /// In en, this message translates to:
  /// **'Where your money went, in a few cards'**
  String get wrappedOpenBody;

  /// No description provided for @wrappedTitle.
  ///
  /// In en, this message translates to:
  /// **'{year} with Kise'**
  String wrappedTitle(String year);

  /// No description provided for @wrappedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded this year'**
  String get wrappedEmpty;

  /// No description provided for @wrappedActive.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions on {days} days'**
  String wrappedActive(int days, int count);

  /// No description provided for @wrappedKept.
  ///
  /// In en, this message translates to:
  /// **'You kept {amount}'**
  String wrappedKept(String amount);

  /// No description provided for @wrappedOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} more out than in'**
  String wrappedOver(String amount);

  /// No description provided for @wrappedTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Most spent on'**
  String get wrappedTopCategory;

  /// No description provided for @wrappedTopPerson.
  ///
  /// In en, this message translates to:
  /// **'Paid most to'**
  String get wrappedTopPerson;

  /// No description provided for @wrappedBusiestMonth.
  ///
  /// In en, this message translates to:
  /// **'Biggest spending month'**
  String get wrappedBusiestMonth;

  /// No description provided for @wrappedBiggest.
  ///
  /// In en, this message translates to:
  /// **'Biggest single payment'**
  String get wrappedBiggest;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Birr'**
  String get currency;

  /// No description provided for @colDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @colFees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get colFees;

  /// No description provided for @colDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get colDetails;

  /// No description provided for @statementWhich.
  ///
  /// In en, this message translates to:
  /// **'Which month?'**
  String get statementWhich;

  /// No description provided for @statementAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get statementAll;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Kise statement · {period}'**
  String statementTitle(String period);

  /// No description provided for @statementMade.
  ///
  /// In en, this message translates to:
  /// **'Made on this phone, {date}'**
  String statementMade(String date);

  /// No description provided for @statementNet.
  ///
  /// In en, this message translates to:
  /// **'Net after fees'**
  String get statementNet;

  /// No description provided for @statementFooter.
  ///
  /// In en, this message translates to:
  /// **'From your bank and wallet SMS. Not an official bank statement.'**
  String get statementFooter;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Statement (PDF)'**
  String get exportPdf;

  /// No description provided for @exportPdfBody.
  ///
  /// In en, this message translates to:
  /// **'One month, ready to print or send'**
  String get exportPdfBody;

  /// No description provided for @exportXlsx.
  ///
  /// In en, this message translates to:
  /// **'Excel (.xlsx)'**
  String get exportXlsx;

  /// No description provided for @exportXlsxBody.
  ///
  /// In en, this message translates to:
  /// **'A month or everything, with real dates and numbers'**
  String get exportXlsxBody;

  /// No description provided for @splitCategories.
  ///
  /// In en, this message translates to:
  /// **'Split across categories'**
  String get splitCategories;

  /// No description provided for @splitCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'For a payment that covered more than one thing'**
  String get splitCategoriesHint;

  /// No description provided for @splitCategoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Move part of the amount to another category. The rest stays where it is.'**
  String get splitCategoriesBody;

  /// No description provided for @splitRest.
  ///
  /// In en, this message translates to:
  /// **'The rest, charges included'**
  String get splitRest;

  /// No description provided for @splitAddPart.
  ///
  /// In en, this message translates to:
  /// **'Add a part'**
  String get splitAddPart;

  /// No description provided for @splitUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String splitUpTo(String amount);

  /// No description provided for @toCheck.
  ///
  /// In en, this message translates to:
  /// **'To check'**
  String get toCheck;

  /// No description provided for @checkThese.
  ///
  /// In en, this message translates to:
  /// **'Check these'**
  String get checkThese;

  /// No description provided for @checkTheseHelp.
  ///
  /// In en, this message translates to:
  /// **'Kise wasn\'t fully sure about these. Open one to fix it, or tap Looks right.'**
  String get checkTheseHelp;

  /// No description provided for @checkTheseBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction to check} other{{count} transactions to check}}'**
  String checkTheseBanner(int count);

  /// No description provided for @looksRight.
  ///
  /// In en, this message translates to:
  /// **'Looks right'**
  String get looksRight;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Kise wasn\'t sure about this one'**
  String get notSure;

  /// No description provided for @notSureBody.
  ///
  /// In en, this message translates to:
  /// **'Check the amount and whether money came in or went out.'**
  String get notSureBody;

  /// No description provided for @fixAmount.
  ///
  /// In en, this message translates to:
  /// **'Fix amount'**
  String get fixAmount;

  /// No description provided for @openReceipt.
  ///
  /// In en, this message translates to:
  /// **'Open receipt ({site})'**
  String openReceipt(String site);

  /// No description provided for @sharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Add from shared text'**
  String get sharedTitle;

  /// No description provided for @sharedBody.
  ///
  /// In en, this message translates to:
  /// **'Kise read this from the text you shared. Check it, then add it.'**
  String get sharedBody;

  /// No description provided for @addIt.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addIt;

  /// No description provided for @sharedAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get sharedAdded;

  /// No description provided for @sharedDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already in Kise, so it wasn\'t added twice'**
  String get sharedDuplicate;

  /// No description provided for @sharedNotRead.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t read an amount in that text. Fill it in here.'**
  String get sharedNotRead;

  /// No description provided for @spanThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get spanThisWeek;

  /// No description provided for @spanThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get spanThisMonth;

  /// No description provided for @spanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get spanLastMonth;

  /// No description provided for @spanThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get spanThisYear;

  /// No description provided for @statementImport.
  ///
  /// In en, this message translates to:
  /// **'Import a statement'**
  String get statementImport;

  /// No description provided for @statementImportShort.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get statementImportShort;

  /// No description provided for @statementImportBody.
  ///
  /// In en, this message translates to:
  /// **'PDF, Excel or CSV from your bank. Rows already in Kise are skipped.'**
  String get statementImportBody;

  /// No description provided for @statementNothing.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t find transactions in that file'**
  String get statementNothing;

  /// No description provided for @statementPdfUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone can\'t read text from PDFs. Ask your bank for Excel or CSV instead.'**
  String get statementPdfUnsupported;

  /// No description provided for @statementLocked.
  ///
  /// In en, this message translates to:
  /// **'This statement is locked'**
  String get statementLocked;

  /// No description provided for @statementLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Type the password your bank gave for it. Kise uses it only to read this file.'**
  String get statementLockedBody;

  /// No description provided for @statementWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password didn\'t open it. Try again.'**
  String get statementWrongPassword;

  /// No description provided for @statementPassword.
  ///
  /// In en, this message translates to:
  /// **'Statement password'**
  String get statementPassword;

  /// No description provided for @statementOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statementOpen;

  /// No description provided for @statementFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction found} other{{count} transactions found}}'**
  String statementFound(int count);

  /// No description provided for @statementInto.
  ///
  /// In en, this message translates to:
  /// **'Add to account'**
  String get statementInto;

  /// No description provided for @statementNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing new} =1{1 new} other{{count} new}}'**
  String statementNew(int count);

  /// No description provided for @statementAlready.
  ///
  /// In en, this message translates to:
  /// **'{count} already in Kise from your SMS'**
  String statementAlready(int count);

  /// No description provided for @statementInKise.
  ///
  /// In en, this message translates to:
  /// **'already in Kise'**
  String get statementInKise;

  /// No description provided for @statementImportN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1} other{Import {count}}}'**
  String statementImportN(int count);

  /// No description provided for @statementAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction added} other{{count} transactions added}}'**
  String statementAdded(int count);

  /// No description provided for @kindBank.
  ///
  /// In en, this message translates to:
  /// **'Banks'**
  String get kindBank;

  /// No description provided for @kindMicrofinance.
  ///
  /// In en, this message translates to:
  /// **'Microfinance'**
  String get kindMicrofinance;

  /// No description provided for @kindWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get kindWallet;

  /// No description provided for @kindInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get kindInsurance;

  /// No description provided for @kindGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government and public'**
  String get kindGovernment;

  /// No description provided for @kindGateway.
  ///
  /// In en, this message translates to:
  /// **'Payment services'**
  String get kindGateway;

  /// No description provided for @knownPayees.
  ///
  /// In en, this message translates to:
  /// **'Recognised when you pay them'**
  String get knownPayees;

  /// No description provided for @knownPayeesBody.
  ///
  /// In en, this message translates to:
  /// **'Insurers, public offices and payment services don\'t hold your money, so they never become accounts. A payment to one shows its logo and goes to the right category.'**
  String get knownPayeesBody;

  /// No description provided for @nameFromMessages.
  ///
  /// In en, this message translates to:
  /// **'From your bank messages'**
  String get nameFromMessages;

  /// No description provided for @nameClearToUseBank.
  ///
  /// In en, this message translates to:
  /// **'Only shown on this phone. Leave it empty to use {name}, the name your bank uses.'**
  String nameClearToUseBank(String name);

  /// No description provided for @backupNeedsLock.
  ///
  /// In en, this message translates to:
  /// **'Google backup needs a screen lock (PIN, pattern or password) on this phone. Google then locks the backup with it, so there\'s no passphrase to remember.'**
  String get backupNeedsLock;

  /// No description provided for @setScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock'**
  String get setScreenLock;

  /// No description provided for @bkWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your backup is'**
  String get bkWhereTitle;

  /// No description provided for @bkWhereLocal.
  ///
  /// In en, this message translates to:
  /// **'On this phone, encrypted'**
  String get bkWhereLocal;

  /// No description provided for @bkWhereGoogle.
  ///
  /// In en, this message translates to:
  /// **'In your Google account'**
  String get bkWhereGoogle;

  /// No description provided for @bkWhereGoogleBody.
  ///
  /// In en, this message translates to:
  /// **'With your phone backup (Settings › Google › Backup), about once a day on Wi-Fi. Only your screen lock opens it.'**
  String get bkWhereGoogleBody;

  /// No description provided for @bkHowTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get bkHowTitle;

  /// No description provided for @bkHow1.
  ///
  /// In en, this message translates to:
  /// **'Tap Back up now to Google above. Kise saves a fresh encrypted copy on this phone.'**
  String get bkHow1;

  /// No description provided for @bkHow2.
  ///
  /// In en, this message translates to:
  /// **'Tap Google account and phone backup, then Back up now. Android sends it to your Google account.'**
  String get bkHow2;

  /// No description provided for @bkHow3.
  ///
  /// In en, this message translates to:
  /// **'Check the date under Google backup there: it shows when it last reached Google.'**
  String get bkHow3;

  /// No description provided for @bkNewPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'On a new or reset phone'**
  String get bkNewPhoneTitle;

  /// No description provided for @bkNew1.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the same Google account and restore your phone backup when the phone asks.'**
  String get bkNew1;

  /// No description provided for @bkNew2.
  ///
  /// In en, this message translates to:
  /// **'Enter your old phone\'s screen lock when Google asks for it.'**
  String get bkNew2;

  /// No description provided for @bkNew3.
  ///
  /// In en, this message translates to:
  /// **'Open Kise. It finds the backup and brings everything back, with nothing to type.'**
  String get bkNew3;

  /// No description provided for @bkHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to'**
  String get bkHelpTitle;

  /// No description provided for @fullGuide.
  ///
  /// In en, this message translates to:
  /// **'Full guide (PDF)'**
  String get fullGuide;

  /// No description provided for @fullGuideBody.
  ///
  /// In en, this message translates to:
  /// **'Every screen explained, with examples and steps'**
  String get fullGuideBody;

  /// No description provided for @nYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String nYears(int count);

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatches;

  /// No description provided for @noMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Try fewer words, or clear the filters.'**
  String get noMatchesBody;

  /// No description provided for @loanPayment.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanPayment;

  /// No description provided for @protectStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays locked on this phone'**
  String get protectStepTitle;

  /// No description provided for @nkLoanIn.
  ///
  /// In en, this message translates to:
  /// **'Loan received'**
  String get nkLoanIn;

  /// No description provided for @nkLoanPaid.
  ///
  /// In en, this message translates to:
  /// **'Loan repaid'**
  String get nkLoanPaid;

  /// No description provided for @nkDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get nkDeposit;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get cardNumber;

  /// No description provided for @cardHolder.
  ///
  /// In en, this message translates to:
  /// **'Account holder'**
  String get cardHolder;

  /// No description provided for @cardBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get cardBalance;

  /// No description provided for @cardUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String cardUpdated(String date);

  /// No description provided for @cardAddNumber.
  ///
  /// In en, this message translates to:
  /// **'Add the full number'**
  String get cardAddNumber;

  /// No description provided for @cardNumberBody.
  ///
  /// In en, this message translates to:
  /// **'Bank messages show only the last digits. Type the whole number to keep it here; it never leaves this phone.'**
  String get cardNumberBody;

  /// No description provided for @cardAddName.
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get cardAddName;

  /// No description provided for @cardBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get cardBank;

  /// No description provided for @cardWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get cardWallet;

  /// No description provided for @cardCash.
  ///
  /// In en, this message translates to:
  /// **'Cash in hand'**
  String get cardCash;

  /// No description provided for @cardSeeTx.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get cardSeeTx;

  /// No description provided for @a11yClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get a11yClear;

  /// No description provided for @a11yPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get a11yPrevMonth;

  /// No description provided for @a11yNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get a11yNextMonth;

  /// No description provided for @a11yIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon {n}'**
  String a11yIcon(String n);

  /// No description provided for @a11yColour.
  ///
  /// In en, this message translates to:
  /// **'Colour {n}'**
  String a11yColour(String n);

  /// No description provided for @a11yCard.
  ///
  /// In en, this message translates to:
  /// **'{bank}, {kind}, number {number}, balance {balance}. Opens its transactions.'**
  String a11yCard(String bank, String kind, String number, String balance);

  /// No description provided for @catMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get catMoneyIn;

  /// No description provided for @afterLoans.
  ///
  /// In en, this message translates to:
  /// **'{amount} after loans you gave and owe'**
  String afterLoans(String amount);

  /// No description provided for @popupHowTo.
  ///
  /// In en, this message translates to:
  /// **'Android opens a list of apps next. Tap Kise there, turn on \"Allow display over other apps\", then come back.'**
  String get popupHowTo;

  /// No description provided for @whoseAccount.
  ///
  /// In en, this message translates to:
  /// **'Whose account'**
  String get whoseAccount;

  /// No description provided for @whoseMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get whoseMine;

  /// No description provided for @whoseMineBody.
  ///
  /// In en, this message translates to:
  /// **'Your own money. Counts in everything.'**
  String get whoseMineBody;

  /// No description provided for @whoseJoint.
  ///
  /// In en, this message translates to:
  /// **'Joint'**
  String get whoseJoint;

  /// No description provided for @whoseJointBody.
  ///
  /// In en, this message translates to:
  /// **'Shared with your spouse or family. Not counted unless you switch it on.'**
  String get whoseJointBody;

  /// No description provided for @whoseBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get whoseBusiness;

  /// No description provided for @whoseBusinessBody.
  ///
  /// In en, this message translates to:
  /// **'A company or shop account. Kept out of your own totals.'**
  String get whoseBusinessBody;

  /// No description provided for @whoseOther.
  ///
  /// In en, this message translates to:
  /// **'Someone else\'s'**
  String get whoseOther;

  /// No description provided for @whoseOtherBody.
  ///
  /// In en, this message translates to:
  /// **'Money you look after for a parent, a group or an iddir. Kept out of your own totals.'**
  String get whoseOtherBody;

  /// No description provided for @apartBusiness.
  ///
  /// In en, this message translates to:
  /// **'On a business account, so it\'s kept out of your own totals'**
  String get apartBusiness;

  /// No description provided for @apartOther.
  ///
  /// In en, this message translates to:
  /// **'On someone else\'s account, so it\'s kept out of your own totals'**
  String get apartOther;

  /// No description provided for @whoseAuto.
  ///
  /// In en, this message translates to:
  /// **'Set from the bank\'s messages'**
  String get whoseAuto;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Add receipt details'**
  String get receiptTitle;

  /// No description provided for @receiptBody.
  ///
  /// In en, this message translates to:
  /// **'Kise found the transaction this receipt is for. It will add what the message didn\'t say.'**
  String get receiptBody;

  /// No description provided for @receiptAdd.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get receiptAdd;

  /// No description provided for @receiptYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get receiptYourAccount;

  /// No description provided for @receiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Receipt details added'**
  String get receiptAdded;

  /// No description provided for @receiptNothingNew.
  ///
  /// In en, this message translates to:
  /// **'This transaction already has everything on the receipt'**
  String get receiptNothingNew;

  /// No description provided for @receiptNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No transaction matches this receipt yet, so it\'s opened as a new entry'**
  String get receiptNoMatch;

  /// No description provided for @receiptUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t read this receipt'**
  String get receiptUnreadable;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Is Kise safe?'**
  String get safetyTitle;

  /// No description provided for @safetyBody.
  ///
  /// In en, this message translates to:
  /// **'What Kise can and can\'t do on this phone'**
  String get safetyBody;

  /// No description provided for @safeNet.
  ///
  /// In en, this message translates to:
  /// **'Kise can\'t go online'**
  String get safeNet;

  /// No description provided for @safeNetBody.
  ///
  /// In en, this message translates to:
  /// **'Checked with Android just now: this copy has no internet permission, so it can\'t send your data to anyone, the developer included.'**
  String get safeNetBody;

  /// No description provided for @safeNetBad.
  ///
  /// In en, this message translates to:
  /// **'This copy can go online'**
  String get safeNetBad;

  /// No description provided for @safeNetBadBody.
  ///
  /// In en, this message translates to:
  /// **'The real Kise never asks for internet. Uninstall this copy and get Kise from its GitHub page.'**
  String get safeNetBadBody;

  /// No description provided for @safeCodes.
  ///
  /// In en, this message translates to:
  /// **'One-time codes are skipped'**
  String get safeCodes;

  /// No description provided for @safeCodesBody.
  ///
  /// In en, this message translates to:
  /// **'When a message brings an OTP, PIN or password, Kise doesn\'t save it, show it or back it up. A code inside a payment message is blanked out.'**
  String get safeCodesBody;

  /// No description provided for @safePeople.
  ///
  /// In en, this message translates to:
  /// **'Private messages stay private'**
  String get safePeople;

  /// No description provided for @safePeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Kise saves only bank and wallet messages. To warn you about scams, it checks each new message as it arrives and keeps nothing of it.'**
  String get safePeopleBody;

  /// No description provided for @safePin.
  ///
  /// In en, this message translates to:
  /// **'Kise never asks for your bank PIN'**
  String get safePin;

  /// No description provided for @safePinBody.
  ///
  /// In en, this message translates to:
  /// **'It can\'t log in to your bank or move money. If anyone asks for your PIN in Kise\'s name, it\'s a scam.'**
  String get safePinBody;

  /// No description provided for @safeStore.
  ///
  /// In en, this message translates to:
  /// **'Your records stay on this phone'**
  String get safeStore;

  /// No description provided for @safeStoreBody.
  ///
  /// In en, this message translates to:
  /// **'They are encrypted here. A copy leaves only when you back up, export or share. Backups are encrypted too; exported PDF, Excel, CSV and JSON files are not.'**
  String get safeStoreBody;

  /// No description provided for @safeNotBank.
  ///
  /// In en, this message translates to:
  /// **'Kise is not a bank'**
  String get safeNotBank;

  /// No description provided for @safeNotBankBody.
  ///
  /// In en, this message translates to:
  /// **'It is an independent record book, not part of any bank, Ethio telecom or the National Bank. It holds no money and needs no ID or Fayda number.'**
  String get safeNotBankBody;

  /// No description provided for @safeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check it yourself'**
  String get safeCheck;

  /// No description provided for @safePerms.
  ///
  /// In en, this message translates to:
  /// **'See Kise\'s permissions in Android'**
  String get safePerms;

  /// No description provided for @safePermsBody.
  ///
  /// In en, this message translates to:
  /// **'Android\'s own page. Tap Permissions to see or take back what Kise may use.'**
  String get safePermsBody;

  /// No description provided for @safeSigner.
  ///
  /// In en, this message translates to:
  /// **'This copy\'s signature'**
  String get safeSigner;

  /// No description provided for @safeSignerBody.
  ///
  /// In en, this message translates to:
  /// **'It should match the one on Kise\'s GitHub page. If it doesn\'t, someone changed the app. Tap to copy.'**
  String get safeSignerBody;

  /// No description provided for @fakePayTitle.
  ///
  /// In en, this message translates to:
  /// **'Possible fake payment message'**
  String get fakePayTitle;

  /// No description provided for @fakePayBody.
  ///
  /// In en, this message translates to:
  /// **'It looks like a bank message, but it came from a personal number. Check your bank or wallet app before you trust it.'**
  String get fakePayBody;

  /// No description provided for @payCheck.
  ///
  /// In en, this message translates to:
  /// **'Is this payment real?'**
  String get payCheck;

  /// No description provided for @payCheckHint.
  ///
  /// In en, this message translates to:
  /// **'See what your messages show'**
  String get payCheckHint;

  /// No description provided for @payOk.
  ///
  /// In en, this message translates to:
  /// **'The balance adds up'**
  String get payOk;

  /// No description provided for @payOkBody.
  ///
  /// In en, this message translates to:
  /// **'It follows from the message before this one. That\'s a good sign, but not proof.'**
  String get payOkBody;

  /// No description provided for @payOff.
  ///
  /// In en, this message translates to:
  /// **'The balance doesn\'t add up'**
  String get payOff;

  /// No description provided for @payOffBody.
  ///
  /// In en, this message translates to:
  /// **'It doesn\'t follow from the message before this one. A message may be missing, or this one may be fake.'**
  String get payOffBody;

  /// No description provided for @payUnknown.
  ///
  /// In en, this message translates to:
  /// **'Kise can\'t tell'**
  String get payUnknown;

  /// No description provided for @payUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'There\'s no balance to compare in this message or the ones before it.'**
  String get payUnknownBody;

  /// No description provided for @payShared.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t from a bank\'s SMS'**
  String get payShared;

  /// No description provided for @paySharedBody.
  ///
  /// In en, this message translates to:
  /// **'It was added from text shared into Kise. Anyone can write text like this.'**
  String get paySharedBody;

  /// No description provided for @payAdvice.
  ///
  /// In en, this message translates to:
  /// **'Before you hand over goods or money, open your own bank or wallet app and check that the money is there. A screenshot or a forwarded message is not proof.'**
  String get payAdvice;

  /// No description provided for @linkUnknown.
  ///
  /// In en, this message translates to:
  /// **'Kise doesn\'t know this site'**
  String get linkUnknown;

  /// No description provided for @linkUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'{site} isn\'t on Kise\'s list of bank sites. Never type your PIN or password there.'**
  String linkUnknownBody(String site);

  /// No description provided for @linkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get linkOpen;

  /// No description provided for @recTitle.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t open your records'**
  String get recTitle;

  /// No description provided for @recBody.
  ///
  /// In en, this message translates to:
  /// **'The key that opens them is no longer on this phone. This can happen after a repair or a system reset. Kise can read your bank messages again, and a backup can bring back the rest.'**
  String get recBody;

  /// No description provided for @recBodyRetry.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening. Nothing was deleted. Try again, or restart the phone first.'**
  String get recBodyRetry;

  /// No description provided for @recRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get recRetry;

  /// No description provided for @recFresh.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get recFresh;

  /// No description provided for @recConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the records on this phone that can\'t be opened, then sets Kise up again. If a Google backup is here, Kise offers it after setup.'**
  String get recConfirm;

  /// No description provided for @bkPw.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get bkPw;

  /// No description provided for @bkPwOff.
  ///
  /// In en, this message translates to:
  /// **'Optional. A second way to open your backups on any phone'**
  String get bkPwOff;

  /// No description provided for @bkPwOn.
  ///
  /// In en, this message translates to:
  /// **'On. Tap to change it'**
  String get bkPwOn;

  /// No description provided for @bkPwBody.
  ///
  /// In en, this message translates to:
  /// **'Google backup keeps working by itself, with nothing to remember. This password also opens your backup files if Google\'s copy doesn\'t come back. Forgot it? Set a new one here any time.'**
  String get bkPwBody;

  /// No description provided for @bkPwAsk.
  ///
  /// In en, this message translates to:
  /// **'Type the backup password or the recovery key.'**
  String get bkPwAsk;

  /// No description provided for @bkPwWrong.
  ///
  /// In en, this message translates to:
  /// **'That password or recovery key doesn\'t open this backup.'**
  String get bkPwWrong;

  /// No description provided for @bkKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery key'**
  String get bkKeyTitle;

  /// No description provided for @bkKeyBody.
  ///
  /// In en, this message translates to:
  /// **'It opens your backups if you forget the password. Write it down and keep it away from the phone. Kise shows it only once.'**
  String get bkKeyBody;

  /// No description provided for @bkKeySaved.
  ///
  /// In en, this message translates to:
  /// **'I wrote it down'**
  String get bkKeySaved;

  /// No description provided for @bkWho.
  ///
  /// In en, this message translates to:
  /// **'Who can open my backup?'**
  String get bkWho;

  /// No description provided for @bkWho1.
  ///
  /// In en, this message translates to:
  /// **'The file is encrypted before it leaves Kise. Someone who finds it, Google included, sees only scrambled data.'**
  String get bkWho1;

  /// No description provided for @bkWho2.
  ///
  /// In en, this message translates to:
  /// **'You can open it with the same Google account and your old screen lock, or with the backup password or recovery key if you set them.'**
  String get bkWho2;

  /// No description provided for @bkWho3.
  ///
  /// In en, this message translates to:
  /// **'If all of those are lost, nobody can open it, not even the developer.'**
  String get bkWho3;

  /// No description provided for @faqCodesQ.
  ///
  /// In en, this message translates to:
  /// **'Does Kise read my OTP, PIN or private messages?'**
  String get faqCodesQ;

  /// No description provided for @faqCodesA.
  ///
  /// In en, this message translates to:
  /// **'Android\'s message permission covers the whole inbox, so Kise limits itself. It saves only bank and wallet messages, skips one-time codes, and never asks for your PIN. If scam warnings are on, it checks new messages as they arrive and keeps nothing. It has no internet permission, so nothing it sees can be sent out.'**
  String get faqCodesA;

  /// No description provided for @faqWhoQ.
  ///
  /// In en, this message translates to:
  /// **'Is Kise from my bank, Ethio telecom or the National Bank?'**
  String get faqWhoQ;

  /// No description provided for @faqWhoA.
  ///
  /// In en, this message translates to:
  /// **'No. Kise is an independent, open-source app that keeps your records. It holds no money, makes no transfers and isn\'t licensed or endorsed by any of them. Their logos only show which bank a record is from.'**
  String get faqWhoA;

  /// No description provided for @faqFakeQ.
  ///
  /// In en, this message translates to:
  /// **'Can Kise tell if a payment message is fake?'**
  String get faqFakeQ;

  /// No description provided for @faqFakeA.
  ///
  /// In en, this message translates to:
  /// **'It can warn you, not prove it. Kise warns when a personal number sends something that looks like a bank message, and \"Is this payment real?\" on a transaction checks whether the balance adds up. Only your own bank or wallet app can confirm that money arrived.'**
  String get faqFakeA;

  /// No description provided for @faqInstallQ.
  ///
  /// In en, this message translates to:
  /// **'Why does Android warn me when I install Kise?'**
  String get faqInstallQ;

  /// No description provided for @faqInstallA.
  ///
  /// In en, this message translates to:
  /// **'Android shows that warning for every app that doesn\'t come from Play Store. Get Kise only from its GitHub page, never from a Telegram or forwarded file. To check your copy, compare its signature in Settings > Is Kise safe? with the one on GitHub.'**
  String get faqInstallA;

  /// No description provided for @faqCostQ.
  ///
  /// In en, this message translates to:
  /// **'Does Kise cost money or use mobile data?'**
  String get faqCostQ;

  /// No description provided for @faqCostA.
  ///
  /// In en, this message translates to:
  /// **'No. Kise is free, with no ads, fees or subscription, and it works fully offline. Android\'s Google backup may use some Wi-Fi or data, which you control in the phone\'s backup settings.'**
  String get faqCostA;

  /// No description provided for @faqNoSmsQ.
  ///
  /// In en, this message translates to:
  /// **'Can I use Kise without giving it my messages?'**
  String get faqNoSmsQ;

  /// No description provided for @faqNoSmsA.
  ///
  /// In en, this message translates to:
  /// **'Yes. Add cash and payments by hand, or import a bank statement file. You can also stop Kise from reading one bank in Settings > Banks and wallets, or take the permission back in Android at any time.'**
  String get faqNoSmsA;

  /// No description provided for @faqWipeQ.
  ///
  /// In en, this message translates to:
  /// **'How do I delete everything?'**
  String get faqWipeQ;

  /// No description provided for @faqWipeA.
  ///
  /// In en, this message translates to:
  /// **'Settings > About Kise > Erase all data removes everything Kise keeps on this phone. Backup files you saved in Drive or a folder, and exported files, are yours to delete there. Your SMS messages stay in the phone\'s inbox.'**
  String get faqWipeA;

  /// No description provided for @exLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock this file?'**
  String get exLockTitle;

  /// No description provided for @exLockBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who gets a file without a lock can read every payment in it. A locked file is encrypted and opens only with the password you choose.'**
  String get exLockBody;

  /// No description provided for @exLockYes.
  ///
  /// In en, this message translates to:
  /// **'Lock with a password'**
  String get exLockYes;

  /// No description provided for @exLockNo.
  ///
  /// In en, this message translates to:
  /// **'Save without a lock'**
  String get exLockNo;

  /// No description provided for @exPw.
  ///
  /// In en, this message translates to:
  /// **'File password'**
  String get exPw;

  /// No description provided for @exPwBody.
  ///
  /// In en, this message translates to:
  /// **'Kise doesn\'t keep this password, and without it nobody can open the file. If you send the file, give the password another way, such as a phone call.'**
  String get exPwBody;

  /// No description provided for @exPwZip.
  ///
  /// In en, this message translates to:
  /// **'It is saved as a locked zip. Open it with 7-Zip or WinRAR on a computer, or ZArchiver on a phone.'**
  String get exPwZip;

  /// No description provided for @exSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get exSaved;

  /// No description provided for @exFailed.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t lock the file, so nothing was saved. Try again.'**
  String get exFailed;

  /// No description provided for @pwMinLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least {n} characters.'**
  String pwMinLength(int n);

  /// No description provided for @pwTooEasy.
  ///
  /// In en, this message translates to:
  /// **'Too easy to guess. Use four or five random words, or let Kise make one.'**
  String get pwTooEasy;

  /// No description provided for @pwEnglishOnly.
  ///
  /// In en, this message translates to:
  /// **'Use English letters, numbers and signs, so the file opens in every program.'**
  String get pwEnglishOnly;

  /// No description provided for @bkNewKey.
  ///
  /// In en, this message translates to:
  /// **'Make a new recovery key'**
  String get bkNewKey;

  /// No description provided for @bkNewKeyBody.
  ///
  /// In en, this message translates to:
  /// **'For when someone may have seen the old one'**
  String get bkNewKeyBody;

  /// No description provided for @bkNewKeyAsk.
  ///
  /// In en, this message translates to:
  /// **'Type your backup password. Backups made from now on won\'t open with the old key. Copies someone already has still will, so delete old backup files you don\'t need.'**
  String get bkNewKeyAsk;

  /// No description provided for @faqLostQ.
  ///
  /// In en, this message translates to:
  /// **'My phone was lost or stolen. What should I do?'**
  String get faqLostQ;

  /// No description provided for @faqLostA.
  ///
  /// In en, this message translates to:
  /// **'1. On any phone or computer, open google.com/android/find and sign in to your Google account. You can lock the phone or erase it.\n2. Ask your mobile operator to block the SIM, and tell your bank and wallet.\n3. Kise\'s data stays encrypted on the lost phone, and with app lock on it asks for your fingerprint or screen lock.\n4. On your new phone, sign in with the same Google account, install Kise and restore your backup.'**
  String get faqLostA;

  /// No description provided for @smsDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Kise reads the SMS on this phone to find your bank and wallet messages and turn them into balances, budgets and reports. It also checks new messages as they arrive, even when Kise is closed, to show money alerts and scam warnings. Nothing is sent off your phone.'**
  String get smsDisclosure;

  /// No description provided for @checkUpdatesPlay.
  ///
  /// In en, this message translates to:
  /// **'Opens Kise in Google Play'**
  String get checkUpdatesPlay;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'What Kise reads and where it stays. Opens in your browser'**
  String get privacyPolicyBody;

  /// No description provided for @smsAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get smsAgree;

  /// No description provided for @countJointBody.
  ///
  /// In en, this message translates to:
  /// **'On: its money and payments count as yours in net worth, budgets and reports.'**
  String get countJointBody;

  /// No description provided for @apartJoint.
  ///
  /// In en, this message translates to:
  /// **'On a joint account that isn\'t counted, so it\'s kept out of your own totals'**
  String get apartJoint;

  /// No description provided for @unnamedBody.
  ///
  /// In en, this message translates to:
  /// **'These messages don\'t say whose account it is. Tap if one isn\'t yours.'**
  String get unnamedBody;

  /// No description provided for @unnamedWhich.
  ///
  /// In en, this message translates to:
  /// **'Which one isn\'t only yours?'**
  String get unnamedWhich;

  /// No description provided for @myShare.
  ///
  /// In en, this message translates to:
  /// **'My share'**
  String get myShare;

  /// No description provided for @myShareBody.
  ///
  /// In en, this message translates to:
  /// **'How much of this balance counts in your net worth'**
  String get myShareBody;

  /// No description provided for @dropAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove and stop reading'**
  String get dropAccount;

  /// No description provided for @dropAccountBody.
  ///
  /// In en, this message translates to:
  /// **'For the other person\'s privacy: Kise forgets this account'**
  String get dropAccountBody;

  /// No description provided for @dropAccountAsk.
  ///
  /// In en, this message translates to:
  /// **'Kise deletes this account and all its payments, and skips its messages from now on. The messages stay in your phone\'s inbox. To read it again: Settings > Accounts.'**
  String get dropAccountAsk;

  /// No description provided for @droppedTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts Kise doesn\'t read'**
  String get droppedTitle;

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgain;

  /// No description provided for @exOthers.
  ///
  /// In en, this message translates to:
  /// **'Include accounts that aren\'t mine'**
  String get exOthers;

  /// No description provided for @whoseGreets.
  ///
  /// In en, this message translates to:
  /// **'Its messages greet {name}. Not counted in your totals.'**
  String whoseGreets(String name);

  /// No description provided for @gapTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance differences'**
  String get gapTitle;

  /// No description provided for @gapHelp.
  ///
  /// In en, this message translates to:
  /// **'The bank\'s balance moved by more than the messages Kise read can explain. Your balance is still the bank\'s own figure; only the transaction is missing.'**
  String get gapHelp;

  /// No description provided for @gapBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 balance difference to look at} other{{count} balance differences to look at}}'**
  String gapBanner(int count);

  /// No description provided for @gapOut.
  ///
  /// In en, this message translates to:
  /// **'{amount} went out without a message'**
  String gapOut(String amount);

  /// No description provided for @gapIn.
  ///
  /// In en, this message translates to:
  /// **'{amount} came in without a message'**
  String gapIn(String amount);

  /// No description provided for @gapBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {from} and {to}'**
  String gapBetween(String from, String to);

  /// No description provided for @gapWhyCash.
  ///
  /// In en, this message translates to:
  /// **'Probably cash from an ATM, or a card payment.'**
  String get gapWhyCash;

  /// No description provided for @gapWhyUnread.
  ///
  /// In en, this message translates to:
  /// **'Kise couldn\'t read a message from these days. It may be this one.'**
  String get gapWhyUnread;

  /// No description provided for @gapWhyOwn.
  ///
  /// In en, this message translates to:
  /// **'The same amount moved on your {account} account.'**
  String gapWhyOwn(String account);

  /// No description provided for @gapWhyDoubled.
  ///
  /// In en, this message translates to:
  /// **'Kise counted {amount} that never moved the bank\'s balance. It may be counted twice.'**
  String gapWhyDoubled(String amount);

  /// No description provided for @gapWhyTurned.
  ///
  /// In en, this message translates to:
  /// **'{amount} seems to be recorded the wrong way round: in instead of out, or out instead of in.'**
  String gapWhyTurned(String amount);

  /// No description provided for @gapWhyOther.
  ///
  /// In en, this message translates to:
  /// **'A message may not have reached this phone.'**
  String get gapWhyOther;

  /// No description provided for @gapCash.
  ///
  /// In en, this message translates to:
  /// **'It was cash'**
  String get gapCash;

  /// No description provided for @gapFee.
  ///
  /// In en, this message translates to:
  /// **'Bank charge'**
  String get gapFee;

  /// No description provided for @gapSpent.
  ///
  /// In en, this message translates to:
  /// **'Something I paid'**
  String get gapSpent;

  /// No description provided for @gapGot.
  ///
  /// In en, this message translates to:
  /// **'Money I received'**
  String get gapGot;

  /// No description provided for @gapInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest or profit'**
  String get gapInterest;

  /// No description provided for @gapOwn.
  ///
  /// In en, this message translates to:
  /// **'Between my own accounts'**
  String get gapOwn;

  /// No description provided for @gapRead.
  ///
  /// In en, this message translates to:
  /// **'Read the message'**
  String get gapRead;

  /// No description provided for @gapSee.
  ///
  /// In en, this message translates to:
  /// **'See it'**
  String get gapSee;

  /// No description provided for @gapRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove it'**
  String get gapRemove;

  /// No description provided for @gapTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn it round'**
  String get gapTurn;

  /// No description provided for @gapOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get gapOther;

  /// No description provided for @gapLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave it'**
  String get gapLeave;

  /// No description provided for @gapAdded.
  ///
  /// In en, this message translates to:
  /// **'Added. If the real message arrives later, Kise replaces this entry with it.'**
  String get gapAdded;

  /// No description provided for @gapFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get gapFixed;

  /// No description provided for @gapCharges.
  ///
  /// In en, this message translates to:
  /// **'Likely bank charges: {amount}'**
  String gapCharges(String amount);

  /// No description provided for @gapInterests.
  ///
  /// In en, this message translates to:
  /// **'Likely interest or profit: {amount}'**
  String gapInterests(String amount);

  /// No description provided for @gapSmall.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 small amount no message explains} other{{count} small amounts no message explains}}'**
  String gapSmall(int count);

  /// No description provided for @gapAddAll.
  ///
  /// In en, this message translates to:
  /// **'Add them'**
  String get gapAddAll;

  /// No description provided for @balMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches the bank'**
  String get balMatches;

  /// No description provided for @balMatchesOn.
  ///
  /// In en, this message translates to:
  /// **'Last checked against its message of {date}'**
  String balMatchesOn(String date);

  /// No description provided for @balDiffers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 difference with the bank} other{{count} differences with the bank}}'**
  String balDiffers(int count);

  /// No description provided for @balDiffersBody.
  ///
  /// In en, this message translates to:
  /// **'The balance is the bank\'s own. See what is missing.'**
  String get balDiffersBody;

  /// No description provided for @balStated.
  ///
  /// In en, this message translates to:
  /// **'The bank\'s own balance'**
  String get balStated;

  /// No description provided for @balStatedOn.
  ///
  /// In en, this message translates to:
  /// **'From its message of {date}'**
  String balStatedOn(String date);

  /// No description provided for @balWorkedOut.
  ///
  /// In en, this message translates to:
  /// **'Worked out by Kise'**
  String get balWorkedOut;

  /// No description provided for @balWorkedOutBody.
  ///
  /// In en, this message translates to:
  /// **'These messages don\'t state a balance. Check your bank or wallet app now and then, and type what it shows.'**
  String get balWorkedOutBody;

  /// No description provided for @balConfirm.
  ///
  /// In en, this message translates to:
  /// **'Time to check this balance'**
  String get balConfirm;

  /// No description provided for @payRefBody.
  ///
  /// In en, this message translates to:
  /// **'Its transaction number is from another day than the message. It may be an old or a made-up message.'**
  String get payRefBody;

  /// No description provided for @fileTitle.
  ///
  /// In en, this message translates to:
  /// **'What were these for?'**
  String get fileTitle;

  /// No description provided for @fileHelp.
  ///
  /// In en, this message translates to:
  /// **'Answer once for a person or shop, and Kise files the rest by itself, before and after.'**
  String get fileHelp;

  /// No description provided for @fileBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment without a category} other{{count} payments without a category}}'**
  String fileBanner(int count);

  /// No description provided for @fileMonthly.
  ///
  /// In en, this message translates to:
  /// **'{amount} every month. Is it rent?'**
  String fileMonthly(String amount);

  /// No description provided for @filePayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String filePayments(int count);

  /// No description provided for @fileOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get fileOther;

  /// No description provided for @fileLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave it'**
  String get fileLeave;

  /// No description provided for @fileDone.
  ///
  /// In en, this message translates to:
  /// **'Everything has a category'**
  String get fileDone;

  /// No description provided for @fileNoName.
  ///
  /// In en, this message translates to:
  /// **'Payment without a name'**
  String get fileNoName;

  /// No description provided for @fileAlso.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Kise will do the same for {name} from now on} =1{1 other payment with {name} filed too} other{{count} other payments with {name} filed too}}'**
  String fileAlso(int count, String name);
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om', 'so', 'ti'].contains(locale.languageCode);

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
    case 'om':
      return LOm();
    case 'so':
      return LSo();
    case 'ti':
      return LTi();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
