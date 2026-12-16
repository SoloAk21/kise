// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class LAm extends L {
  LAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'ኪሴ';

  @override
  String get welcomeTitle => 'ዝምተኛ የገንዘብ መከታተያ';

  @override
  String get welcomeBody =>
      'ኪሴ ባንክዎና ቴሌብር የሚልኩልዎትን የግብይት መልዕክቶች አንብቦ ወደ ቀሪ ሂሳብ፣ በጀትና ሪፖርት ይቀይራቸዋል።';

  @override
  String get promiseNoInternet =>
      'የኢንተርኔት ፈቃድ የለውም። ኪሴ ምንም ነገር ወደ የትም መላክ አይችልም።';

  @override
  String get promiseNoAccount => 'መለያ፣ ምዝገባ ወይም ክትትል የለም።';

  @override
  String get promiseEncrypted => 'ሁሉም ነገር በዚህ ስልክ ላይ ተመስጥሮ ይቀመጣል።';

  @override
  String get promiseBackups => 'ምትኬዎች ከመተግበሪያው ከመውጣታቸው በፊት በይለፍ ሐረግዎ ይቆለፋሉ።';

  @override
  String get getStarted => 'እንጀምር';

  @override
  String get next => 'ቀጣይ';

  @override
  String get back => 'ተመለስ';

  @override
  String get protectTitle => 'ኪሴ መረጃዎን እንዴት ይጠብቅ?';

  @override
  String get modeDevice => 'የስልክ ደህንነት';

  @override
  String get modeDeviceBody =>
      'ቁልፉ በስልክዎ ደህንነቱ የተጠበቀ ሃርድዌር ይያዛል። በአሻራ ወይም በስክሪን መቆለፊያ ይከፈታል።';

  @override
  String get modePassphrase => 'የይለፍ ሐረግ';

  @override
  String get modePassphraseBody =>
      'መረጃው የሚከፈተው እርስዎ በሚጽፉት የይለፍ ሐረግ ብቻ ነው። በጣም ጠንካራ ነው፤ ቢረሱት ግን በዚህ ስልክ ያለው መረጃ ይጠፋል።';

  @override
  String get passphrase => 'የይለፍ ሐረግ';

  @override
  String get confirmPassphrase => 'የይለፍ ሐረጉን ይድገሙ';

  @override
  String get passphraseTooShort => 'ቢያንስ 10 ፊደላት ይጠቀሙ።';

  @override
  String get passphraseMismatch => 'የይለፍ ሐረጎቹ አይመሳሰሉም።';

  @override
  String get strengthWeak => 'ደካማ';

  @override
  String get strengthOk => 'መካከለኛ';

  @override
  String get strengthStrong => 'ጠንካራ';

  @override
  String get useAppLock => 'ሲከፈት አሻራ ወይም የስክሪን መቆለፊያ ይጠይቅ';

  @override
  String get smsTitle => 'የባንክ መልዕክቶችን ማንበብ';

  @override
  String get smsBody =>
      'ኪሴ የሚያየው እንደ ንግድ ባንክ፣ ቴሌብር፣ አዋሽ ወይም ዳሽን ካሉ ከሚያውቃቸው ባንኮችና ዋሌቶች የመጡ መልዕክቶችን ብቻ ነው። ከሰዎች የመጡ መልዕክቶች በፍጹም አይነበቡም።';

  @override
  String get allowSms => 'መልዕክቶችን እንዲያነብ ፍቀድ';

  @override
  String get skipSms => 'አሁን አይደለም፤ ግብይቶችን በእጅ እጨምራለሁ';

  @override
  String get smsDenied => 'የመልዕክት ፈቃድ አልተሰጠም። በኋላ በቅንብሮች ውስጥ መፍቀድ ይችላሉ።';

  @override
  String get settingUp => 'ምስጠራ እየተዘጋጀ ነው…';

  @override
  String get unlock => 'ክፈት';

  @override
  String get unlockTitle => 'ኪሴ ተቆልፏል';

  @override
  String get unlockReason => 'ገንዘብዎን ለማየት ይክፈቱ';

  @override
  String get wrongPassphrase => 'የይለፍ ሐረጉ ትክክል አይደለም።';

  @override
  String get home => 'መነሻ';

  @override
  String get activity => 'ግብይቶች';

  @override
  String get plan => 'ዕቅድ';

  @override
  String get reports => 'ሪፖርቶች';

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get balanceUnknown => 'እስካሁን ቀሪ ሂሳብ የለም';

  @override
  String get moneyIn => 'ገቢ';

  @override
  String get moneyOut => 'ወጪ';

  @override
  String get fees => 'ክፍያዎች';

  @override
  String get accounts => 'ሂሳቦች';

  @override
  String get recent => 'የቅርብ ጊዜ';

  @override
  String get seeAll => 'ሁሉንም እይ';

  @override
  String get noTransactions => 'እስካሁን ግብይት የለም';

  @override
  String get noTransactionsBody =>
      'ባንክዎ መልዕክት ሲልክ እዚህ ይታያል። የጥሬ ገንዘብ ወጪን በ + ቁልፍ መጨመርም ይችላሉ።';

  @override
  String get upcoming => 'የሚመጡ';

  @override
  String dueOn(String date) {
    return 'በ$date';
  }

  @override
  String unrecognisedBanner(int count) {
    return '$count የባንክ መልዕክቶች ሊነበቡ አልቻሉም';
  }

  @override
  String get search => 'ስም፣ ማስታወሻ ወይም መጠን ይፈልጉ';

  @override
  String get filterAll => 'ሁሉም';

  @override
  String get filterIn => 'ገቢ';

  @override
  String get filterOut => 'ወጪ';

  @override
  String get filterUncategorised => 'ምድብ የሌላቸው';

  @override
  String get today => 'ዛሬ';

  @override
  String get yesterday => 'ትናንት';

  @override
  String get addTransaction => 'ግብይት ጨምር';

  @override
  String get amount => 'መጠን';

  @override
  String get spent => 'ወጪ';

  @override
  String get received => 'ገቢ';

  @override
  String get payee => 'የተከፈለለት / የተቀበሉት ከ';

  @override
  String get note => 'ማስታወሻ';

  @override
  String get date => 'ቀን';

  @override
  String get category => 'ምድብ';

  @override
  String get noCategory => 'ምድብ የለም';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get cancel => 'ይቅር';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get deleteConfirm => 'ይህ ግብይት ይሰረዝ?';

  @override
  String get account => 'ሂሳብ';

  @override
  String get reference => 'መለያ ቁጥር';

  @override
  String get serviceCharge => 'የአገልግሎት ክፍያ';

  @override
  String get vat => 'ተ.እ.ታ';

  @override
  String get balanceAfter => 'ከግብይቱ በኋላ ቀሪ';

  @override
  String get originalMessage => 'ዋናው መልዕክት';

  @override
  String get excludeFromTotals => 'ከድምሮችና ከበጀት አስወጣ';

  @override
  String get excludeHint => 'በራስዎ ሂሳቦች መካከል ለሚደረግ ዝውውር';

  @override
  String alwaysUseCategory(String name) {
    return 'ለ\"$name\" ሁሉም ግብይቶች ይህን ምድብ ልጠቀም?';
  }

  @override
  String updatedSimilar(int count) {
    return '$count ተመሳሳይ ግብይቶች ተስተካክለዋል';
  }

  @override
  String get budgets => 'ወርሃዊ በጀቶች';

  @override
  String get budgetsEmpty => 'ምን ያህል እንደቀረ ለማየት ለአንድ ምድብ ወርሃዊ ገደብ ያስቀምጡ።';

  @override
  String get addBudget => 'በጀት ጨምር';

  @override
  String get limit => 'ወርሃዊ ገደብ';

  @override
  String leftOf(String left, String limit) {
    return 'ከ$limit $left ቀርቷል';
  }

  @override
  String overBy(String amount) {
    return 'በ$amount አልፏል';
  }

  @override
  String get goals => 'የቁጠባ ግቦች';

  @override
  String get goalsEmpty => 'ለአንድ ነገር እየቆጠቡ ነው? ግብ ጨምረው እዚህ ይከታተሉት።';

  @override
  String get addGoal => 'ግብ ጨምር';

  @override
  String get goalName => 'ለምን እየቆጠቡ ነው?';

  @override
  String get target => 'የታለመ መጠን';

  @override
  String get savedSoFar => 'እስካሁን የተቆጠበ';

  @override
  String get addMoney => 'ገንዘብ ጨምር';

  @override
  String get deadlineOptional => 'እስከ ቀን (አማራጭ)';

  @override
  String get lastSixMonths => 'ያለፉት 6 ወራት';

  @override
  String get byCategory => 'ወጪ በምድብ';

  @override
  String get feesByBank => 'ክፍያዎች በባንክ';

  @override
  String get feesExplain => 'ባንኮችና ዋሌቶች የወሰዷቸው የአገልግሎት ክፍያዎች፣ ቀረጥና ተ.እ.ታ።';

  @override
  String get recurring => 'የሚደጋገሙ ክፍያዎች';

  @override
  String get recurringEmpty => 'በየሳምንቱ ወይም በየወሩ የሚደጋገሙ ክፍያዎች እዚህ ይታያሉ።';

  @override
  String get everyWeek => 'በየሳምንቱ';

  @override
  String get everyMonth => 'በየወሩ';

  @override
  String get nothingThisMonth => 'በዚህ ወር ምንም ወጪ የለም';

  @override
  String get language => 'ቋንቋ';

  @override
  String get security => 'ደህንነት';

  @override
  String get appLock => 'የመተግበሪያ መቆለፊያ';

  @override
  String get appLockBody => 'ሲከፈት አሻራ ወይም የስክሪን መቆለፊያ ይጠይቅ';

  @override
  String get hideContent => 'በቅርብ መተግበሪያዎች ውስጥ ደብቅ፣ ስክሪንሾትን ከልክል';

  @override
  String get protection => 'ጥበቃ';

  @override
  String get changePassphrase => 'የይለፍ ሐረግ ቀይር';

  @override
  String get switchToPassphrase => 'ወደ የይለፍ ሐረግ ቀይር';

  @override
  String get switchToDevice => 'ወደ የስልክ ደህንነት ቀይር';

  @override
  String get backup => 'ምትኬ';

  @override
  String get backupNow => 'አሁን ምትኬ ያስቀምጡ';

  @override
  String get backupNowBody =>
      'የተመሰጠረ ምትኬ በስልክዎ፣ በGoogle Drive፣ በNextcloud ወይም በማንኛውም የማከማቻ መተግበሪያ ያስቀምጡ';

  @override
  String get restore => 'ከምትኬ መልስ';

  @override
  String get restoreBody => 'በኪሴ ያለውን ሁሉ በምትኬው ይተካል';

  @override
  String restoreConfirm(String date) {
    return 'የ$date ምትኬ ይመለስ? አሁን በኪሴ ያለው ሁሉ ይተካል።';
  }

  @override
  String get restored => 'ምትኬው ተመልሷል';

  @override
  String get backupSaved => 'ምትኬው ተቀምጧል';

  @override
  String get backupPassphraseTitle => 'የምትኬ ይለፍ ሐረግ';

  @override
  String get backupPassphraseBody =>
      'ምትኬው በዚህ የይለፍ ሐረግ ይመሰጠራል። ያለ እሱ ማንም፣ እርስዎንም ጨምሮ፣ ምትኬውን መክፈት አይችልም። ይጻፉት።';

  @override
  String get generate => 'አንድ ፍጠርልኝ';

  @override
  String get copied => 'ተቀድቷል';

  @override
  String get autoBackup => 'ራስ-ሰር ምትኬ';

  @override
  String get autoBackupOff => 'ጠፍቷል';

  @override
  String autoBackupOn(int days, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'በየ$days ቀኑ',
      one: 'በየቀኑ',
    );
    return '$_temp0 ወደ $folder';
  }

  @override
  String get chooseFolder => 'አቃፊ ይምረጡ';

  @override
  String get turnOff => 'አጥፋ';

  @override
  String get daily => 'በየቀኑ';

  @override
  String get weekly => 'በየሳምንቱ';

  @override
  String lastBackup(String date) {
    return 'የመጨረሻ ምትኬ፦ $date';
  }

  @override
  String get notABackup => 'ይህ ፋይል የኪሴ ምትኬ አይደለም።';

  @override
  String get backupDamaged => 'የይለፍ ሐረጉ ትክክል አይደለም፣ ወይም ፋይሉ ተበላሽቷል።';

  @override
  String get backupNewer => 'ይህ ምትኬ የተሰራው በአዲስ የኪሴ ስሪት ነው።';

  @override
  String get exportCsv => 'እንደ ተመን ሉህ (CSV) ላክ';

  @override
  String get exportCsvBody => 'አልተመሰጠረም። ፋይሉን ያገኘ ማንም ሊያነበው ይችላል።';

  @override
  String get categories => 'ምድቦችና ደንቦች';

  @override
  String get rules => 'ደንቦች';

  @override
  String get rulesEmpty => 'ምድብ መርጠው \"ሁልጊዜ ተጠቀም\"ን ሲመርጡ ደንብ እዚህ ይታያል።';

  @override
  String get newCategory => 'አዲስ ምድብ';

  @override
  String get name => 'ስም';

  @override
  String get income => 'ገቢ';

  @override
  String get manageAccounts => 'ሂሳቦች';

  @override
  String get rename => 'ስም ቀይር';

  @override
  String get hide => 'ደብቅ';

  @override
  String get show => 'አሳይ';

  @override
  String get unrecognised => 'ያልተለዩ መልዕክቶች';

  @override
  String get unrecognisedEmpty => 'ሁሉም የባንክ መልዕክቶች ተረድተዋል።';

  @override
  String get unrecognisedHelp =>
      'እነዚህ መልዕክቶች የባንክ ማሳወቂያ ይመስላሉ፤ ኪሴ ግን ሊያነባቸው አልቻለም። በእጅ መጨመር ይችላሉ።';

  @override
  String get addByHand => 'በእጅ ጨምር';

  @override
  String get dismiss => 'አስወግድ';

  @override
  String get rescan => 'አዲስ መልዕክቶችን ፈልግ';

  @override
  String rescanDone(int count) {
    return '$count አዲስ ግብይቶች';
  }

  @override
  String get eraseAll => 'ሁሉንም መረጃ አጥፋ';

  @override
  String get eraseConfirm =>
      'በዚህ ስልክ ያሉ ሁሉም ግብይቶች፣ በጀቶችና ግቦች ይጥፉ? ይህ ሊቀለበስ አይችልም። ሊያስፈልግዎ ከቻለ መጀመሪያ ምትኬ ያስቀምጡ።';

  @override
  String get erase => 'አጥፋ';

  @override
  String get about => 'ስለ ኪሴና ግላዊነት';

  @override
  String get aboutBody =>
      'ኪሴ ነፃና ክፍት ምንጭ ሶፍትዌር ነው (GPL-3.0)። የኢንተርኔት ፈቃድ፣ ትንታኔ ወይም ማስታወቂያ የለውም። እርስዎ ራስዎ ካልላኩት ወይም ምትኬ ካላስቀመጡት በስተቀር መረጃዎ ከስልክዎ አይወጣም።';

  @override
  String get messageAccess => 'የመልዕክት ፈቃድ';

  @override
  String get allowed => 'ተፈቅዷል';

  @override
  String get notAllowed => 'አልተፈቀደም';

  @override
  String error(String what) {
    return 'ስህተት ተፈጥሯል፦ $what';
  }

  @override
  String get onlyThisOne => 'ይህን ብቻ';

  @override
  String get always => 'ሁልጊዜ';

  @override
  String get restoreAction => 'መልስ';

  @override
  String get copy => 'ቅዳ';

  @override
  String get writeItDown => 'ይህን ጽፈው በጥንቃቄ ያስቀምጡ። ኪሴ ዳግም ሊያሳየው አይችልም።';

  @override
  String get appLockNeedsScreenLock => 'መጀመሪያ በስልክዎ ቅንብሮች ውስጥ የስክሪን መቆለፊያ ያብሩ።';

  @override
  String accountsCount(int count) {
    return '$count ሂሳቦች';
  }

  @override
  String achievedCount(int count) {
    return '$count ተሳክተዋል';
  }

  @override
  String get active => 'ንቁ';

  @override
  String get addRecurring => 'ተደጋጋሚ ክፍያ ጨምር';

  @override
  String get balanceOf => 'የሂሳብ ቀሪ፦';

  @override
  String get calendar => 'የቀን አቆጣጠር';

  @override
  String get capExplain =>
      'በወር ለምታወጡት ሁሉ ጣሪያ። ከዚያ መነሻ ገጹ ዛሬ ምን ያህል ማውጣት እንደምትችሉ ያሳያል።';

  @override
  String capSuggestionBody(String amount) {
    return 'በወር ወደ $amount ያህል ታወጣላችሁ። ጣሪያ አስቀምጡለት።';
  }

  @override
  String get capSuggestionNoData => 'ለወር ወጪ ጣሪያ አስቀምጡ።';

  @override
  String get capSuggestionTitle => 'የወር ወጪ ገደብ';

  @override
  String cashSaved(String amount) {
    return 'የጥሬ ገንዘብ ቀሪ $amount ሆኗል';
  }

  @override
  String get checkMessages => 'አዲስ መልዕክቶችን ፈልግ';

  @override
  String get coinsAndOther => 'ሳንቲሞች እና ሌሎች';

  @override
  String get confirm => 'አረጋግጥ';

  @override
  String get confirmDetected => 'ኪሴ የሚደጋገሙ ክፍያዎችን አግኝቷል። ትክክለኞቹን ከታች አረጋግጡ።';

  @override
  String get countCash => 'ጥሬ ገንዘብ ቁጠር';

  @override
  String get countCashBody => 'በኪሳችሁ ያሉትን ብሮች ቁጠሩ፤ ኪሴ የጥሬ ገንዘብ ቀሪውን ይይዛል።';

  @override
  String get createGoal => 'ግብ ፍጠር';

  @override
  String get day => 'ቀን';

  @override
  String detectedForYou(int count) {
    return 'የተገኙ ($count)';
  }

  @override
  String get dismissed => 'የተተዉ';

  @override
  String get dueToday => 'ዛሬ የሚከፈል';

  @override
  String get dueTomorrow => 'ነገ የሚከፈል';

  @override
  String get editGoal => 'ግብ አስተካክል';

  @override
  String get emergencyFund => 'የአደጋ ጊዜ ገንዘብ';

  @override
  String emergencySuggestion(String amount) {
    return 'የሶስት ወር ወጪ፣ ወደ $amount ያህል፣ በሂሳቦቻችሁ ውስጥ።';
  }

  @override
  String get ethiopian => 'ኢትዮጵያ';

  @override
  String get everyYear => 'በየዓመቱ';

  @override
  String get exportAction => 'ላክ';

  @override
  String get exportJson => 'JSON ላክ';

  @override
  String get exportJsonBody => 'ሁሉንም እንደሚነበብ ፋይል፣ ለሌሎች መተግበሪያዎች';

  @override
  String get exportJsonWarning =>
      'ይህ ፋይል አልተመሰጠረም። ያገኘው ሁሉ እያንዳንዱን ግብይት እና መልዕክት ማንበብ ይችላል። ቅጂ ለማስቀመጥ የተመሰጠረ መጠባበቂያ ተጠቀሙ።';

  @override
  String get goalBalance => 'የሂሳብ ቀሪ';

  @override
  String get goalBalanceBody =>
      'እድገቱ የመረጣችሁትን ሂሳቦች ቀሪ ይከተላል፣ ለምሳሌ የአደጋ ጊዜ ገንዘብ።';

  @override
  String get goalManual => 'በእጅ የሚቆጠብ';

  @override
  String get goalManualBody => 'ገንዘብ ራሳችሁ ትጨምራላችሁ።';

  @override
  String get goalReached => 'ግቡ ተሳክቷል';

  @override
  String get gregorian => 'ግሪጎሪያን';

  @override
  String get hideAmounts => 'መጠኖችን ደብቅ';

  @override
  String get hideAmountsBody => 'በመነሻ ገጹ ዓይኑን እስክትነኩ ድረስ መጠኖች ይደበቃሉ';

  @override
  String leftThisMonth(String amount) {
    return 'በዚህ ወር $amount ቀርቷል';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% ተመሳሳይ';
  }

  @override
  String get monthLabel => 'ወር';

  @override
  String get monthly => 'ወርሃዊ';

  @override
  String get monthlyCap => 'የወር ገደብ';

  @override
  String monthsOfExpenses(String months) {
    return 'ወደ $months ወር ወጪ ያህል';
  }

  @override
  String get mtd => 'በዚህ ወር';

  @override
  String nDays(int count) {
    return '$count ቀን';
  }

  @override
  String nMonths(int count) {
    return '$count ወር';
  }

  @override
  String nWeeks(int count) {
    return '$count ሳምንት';
  }

  @override
  String nearLimitCount(int count) {
    return '$count ገደብ ተቃርበዋል';
  }

  @override
  String get net => 'የተጣራ';

  @override
  String get netWorth => 'ጠቅላላ ሀብት';

  @override
  String get nextPayment => 'ቀጣይ ክፍያ';

  @override
  String get noPeople => 'እስካሁን ሰው የለም';

  @override
  String get noPeopleBody => 'ገንዘብ የላካችሁላቸው ወይም የላኩላችሁ ሰዎች እዚህ ይታያሉ።';

  @override
  String get nothingRecurring => 'እስካሁን ተደጋጋሚ የለም';

  @override
  String get nothingRecurringBody =>
      'ኪራይ፣ ምዝገባዎች እና ሌሎች መደበኛ ክፍያዎች ሲደጋገሙ እዚህ ይታያሉ፣ ወይም ራሳችሁ ጨምሩ።';

  @override
  String onTrackCount(int count) {
    return '$count በመስመር ላይ';
  }

  @override
  String otherAccounts(int count) {
    return 'ሌሎች ($count ሂሳቦች)';
  }

  @override
  String get people => 'ሰዎች';

  @override
  String get perMonth => 'ተደጋጋሚ በወር';

  @override
  String get recurringTab => 'ተደጋጋሚ';

  @override
  String resetsIn(String date, int count) {
    return '$date ይጀምራል · በ$count ቀን';
  }

  @override
  String get restoreItem => 'መልስ';

  @override
  String runway(String span, String perDay) {
    return 'በቀን $perDay ከሆነ ገንዘቡ $span ይበቃል';
  }

  @override
  String get saveCashBalance => 'እንደ ጥሬ ገንዘብ ቀሪ አስቀምጥ';

  @override
  String get savingsWallets => 'የቁጠባ ሂሳቦች';

  @override
  String seenTimes(int count) {
    return '$count ጊዜ ታይቷል';
  }

  @override
  String get sent => 'የተላከ';

  @override
  String get showAmounts => 'መጠኖችን አሳይ';

  @override
  String showMore(int count) {
    return 'ሁሉንም አሳይ ($count ተጨማሪ)';
  }

  @override
  String get spendingCap => 'የወር ወጪ ገደብ';

  @override
  String get spentWithoutBudget => 'በዚህ ወር ያለ በጀት የወጣ';

  @override
  String get stopTracking => 'መከታተል አቁም';

  @override
  String toGo(String amount) {
    return '$amount ይቀራል';
  }

  @override
  String get todayYouCanSpend => 'ዛሬ ማውጣት የምትችሉት';

  @override
  String get total => 'ድምር';

  @override
  String get transactions => 'ግብይቶች';

  @override
  String txnCount(int count) {
    return '$count ግብይት';
  }

  @override
  String get wallets => 'ሂሳቦች';

  @override
  String get week => 'ሳምንት';

  @override
  String get yearly => 'ዓመታዊ';

  @override
  String yourAverage(String amount) {
    return 'የወር አማካይችሁ፦ $amount';
  }

  @override
  String get yourRecurring => 'የእናንተ ተደጋጋሚ ክፍያዎች';

  @override
  String get googleBackup => 'Google ምትኬ';

  @override
  String get googleBackupBody => 'የተመሰጠረ፣ በራስዎ Google መለያ። በአዲስ ስልክ ይመለሳል።';

  @override
  String get googleBackupHelp =>
      'ኪሴ ቅጂውን በዚህ የይለፍ ሐረግ ያመሰጥራል። Android ከስልክዎ ምትኬ ጋር በGoogle መለያዎ ያስቀምጠዋል፣ ኪሴን በአዲስ ወይም በዳግም በተጀመረ ስልክ ሲጭኑም ይመልሰዋል። የሚከፍተው ይህ የይለፍ ሐረግ ብቻ ነው።';

  @override
  String get backupFound => 'ምትኬ ተገኝቷል';

  @override
  String backupFoundBody(String date) {
    return 'የ$date የGoogle ምትኬዎ በዚህ ስልክ አለ። ሙሉ ታሪክዎ ይመለስ?';
  }

  @override
  String get notNow => 'አሁን አይደለም';

  @override
  String get chooseFile => 'ፋይል ይምረጡ';

  @override
  String get alerts => 'የግብይት ማሳወቂያ';

  @override
  String get alertsBody => 'የባንክ መልዕክት ሲመጣ አሳውቀኝ';

  @override
  String get alertsDenied => 'በAndroid ቅንብሮች ለኪሴ ማሳወቂያን ይፍቀዱ';

  @override
  String get alertPublic => 'አዲስ ግብይት';

  @override
  String get alertChannel => 'ግብይቶች';

  @override
  String get equbIdir => 'እቁብ እና እድር';

  @override
  String get addGroup => 'ቡድን ጨምር';

  @override
  String get editGroup => 'ቡድን አስተካክል';

  @override
  String get groupsEmpty => 'የእቁብ ዙሮችንና የእድር መዋጮዎችን እዚህ ይከታተሉ።';

  @override
  String get equb => 'እቁብ';

  @override
  String get idir => 'እድር';

  @override
  String get eachPayment => 'የእያንዳንዱ ክፍያ መጠን';

  @override
  String get members => 'አባላት';

  @override
  String get firstPayment => 'የመጀመሪያ ክፍያ';

  @override
  String get myTurnOptional => 'የእኔ የመውሰጃ ተራ (አማራጭ)';

  @override
  String get roundsPaid => 'የተከፈሉ ዙሮች';

  @override
  String get paidThisRound => 'የዚህን ዙር ከፍያለሁ';

  @override
  String get potReceivedLabel => 'ድርሻዬን ተቀብያለሁ';

  @override
  String paidSoFar(String amount) {
    return 'እስካሁን $amount ተከፍሏል';
  }

  @override
  String potOn(String amount, String date) {
    return 'ድርሻ $amount በ$date';
  }

  @override
  String nextPaymentOn(String date) {
    return 'ቀጣይ ክፍያ $date';
  }

  @override
  String get loans => 'ብድሮች';

  @override
  String get addLoan => 'ብድር ጨምር';

  @override
  String get editLoan => 'ብድር አስተካክል';

  @override
  String get loansEmpty => 'ያበደሩት ወይም የተበደሩት ገንዘብ ከመመለሻ ቀኑ ጋር።';

  @override
  String get iLent => 'አበደርኩ';

  @override
  String get iBorrowed => 'ተበደርኩ';

  @override
  String get personName => 'ሰው';

  @override
  String owedToYou(String amount) {
    return 'ሊመለስልዎ $amount';
  }

  @override
  String youOwe(String amount) {
    return 'ያለብዎ $amount';
  }

  @override
  String get repaidSoFar => 'እስካሁን የተመለሰ';

  @override
  String get addRepayment => 'ተመላሽ ጨምር';

  @override
  String get dueDateOptional => 'የመመለሻ ቀን (አማራጭ)';

  @override
  String get overdue => 'ጊዜው አልፏል';

  @override
  String get settled => 'ተጠናቋል';

  @override
  String get rollover => 'ያልተጠቀሙበትን ወደ ቀጣዩ ወር አሸጋግር';

  @override
  String carriedOver(String amount) {
    return '+$amount ከባለፈው ወር';
  }

  @override
  String savedOfIncome(String pct) {
    return '$pct% ተቆጥቧል';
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
  String get monthEnd => 'የወር መጨረሻ ግምት';

  @override
  String get monthEndBody => 'የዛሬ ቀሪ፣ የተለመደ ወጪ ተቀንሶ፣ ገና የሚመጣ የተለመደ ገቢ ተደምሮ';

  @override
  String get feesThisYear => 'የዘንድሮ ክፍያዎች';

  @override
  String feesYearBody(String count) {
    return '$count ክፍያዎች';
  }

  @override
  String get backupStale => 'ባለፉት 7 ቀናት ምትኬ የለም';

  @override
  String get filters => 'ማጣሪያዎች';

  @override
  String get allAccounts => 'ሁሉም ሂሳቦች';

  @override
  String get minAmount => 'ከመጠን';

  @override
  String get maxAmount => 'እስከ መጠን';

  @override
  String get clearFilters => 'አጽዳ';

  @override
  String get summary => 'ማጠቃለያ';

  @override
  String get copyRedacted => 'የግል መረጃ ሳይኖር ቅዳ';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ንቁ',
      zero: 'እስካሁን የለም',
    );
    return '$_temp0';
  }

  @override
  String get backupWhere => 'ምትኬው የት ይቀመጥ?';

  @override
  String get backupToDrive => 'Google Drive';

  @override
  String get backupToDriveBody =>
      'የGoogle መለያዎን እና በDrive ውስጥ አቃፊ ይምረጡ። ኪሴ እዚያ አንድ የተመሰጠረ ፋይል ያዘምናል፣ የDrive መተግበሪያው ይሰቅለዋል።';

  @override
  String get backupToFolder => 'አቃፊ';

  @override
  String get backupToFolderBody =>
      'በዚህ ስልክ፣ በሚሞሪ ካርድ ወይም በሌላ የማከማቻ መተግበሪያ። የመጨረሻዎቹን 5 ቅጂዎች ይይዛል።';

  @override
  String get chooseInDrive => 'በDrive ይምረጡ';

  @override
  String get driveHint =>
      'በሚቀጥለው ገጽ ምናሌውን ይክፈቱ፣ Drive እና መለያዎን ይምረጡ፣ ከዚያ ያስቀምጡ።';

  @override
  String get alertBalance => 'ቀሪ';

  @override
  String get budgetChannel => 'በጀቶች';

  @override
  String budgetNearTitle(String name, int pct) {
    return '$name · $pct% ተጠቅመዋል';
  }

  @override
  String budgetOverTitle(String name) {
    return '$name · ከበጀት በላይ';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent ከ$limit';
  }

  @override
  String spentTodayShort(String amount) {
    return 'ዛሬ −$amount';
  }

  @override
  String get alertFrom => 'ከ';

  @override
  String get alertTo => 'ለ';

  @override
  String get alertAccount => 'ሂሳብ';

  @override
  String get alertFee => 'ክፍያ';

  @override
  String get add => 'ጨምር';

  @override
  String get accountsShort => 'ሂሳቦች';

  @override
  String get scamTitle => 'ሊሆን የሚችል የማጭበርበሪያ መልእክት';

  @override
  String get scamBody =>
      'ባንኮች ፒንዎን ወይም ኮድዎን በኤስኤምኤስ አይጠይቁም። ሊንክ አይጫኑ፣ መልስ አይስጡ።';

  @override
  String get popupOpen => 'ኪሴን ክፈት';

  @override
  String get popupStop => 'አቁም';

  @override
  String get popupCard => 'ብቅ-ባይ ካርድ';

  @override
  String get popupCardBody => 'ገንዘብ ሲንቀሳቀስ በማያ ገጹ ላይ የኪሴ ካርድ';

  @override
  String get general => 'አጠቃላይ';

  @override
  String get privacySecurity => 'ግላዊነት እና ደህንነት';

  @override
  String get alertsSection => 'ማሳወቂያዎች እና መልዕክቶች';

  @override
  String get accountsAndData => 'ሂሳቦች እና ምድቦች';

  @override
  String get aboutKise => 'ስለ ኪሴ';

  @override
  String get aboutShort => 'የግል፣ ከመስመር ውጭ፣ ክፍት ምንጭ';

  @override
  String versionLabel(String version) {
    return 'ስሪት $version';
  }

  @override
  String get appearance => 'ገጽታ';

  @override
  String get themeSystem => 'እንደ ስልኩ';

  @override
  String get themeLight => 'ብሩህ';

  @override
  String get themeDark => 'ጨለማ';

  @override
  String get stateOn => 'በርቷል';

  @override
  String get stateOff => 'ጠፍቷል';

  @override
  String get exportSection => 'ወደ ውጭ መላክ';

  @override
  String get vsLastMonth => 'ወጪ ካለፈው ወር ጋር';

  @override
  String get savedLabel => 'ተቆጥቧል';

  @override
  String get alertsStepTitle => 'የገንዘብ እንቅስቃሴን በቅጽበት ይዩ';

  @override
  String get alertsStepBody =>
      'የባንክ መልዕክት ሲመጣ ኪሴ ማሳወቂያ እና በማያ ገጹ ላይ ካርድ ያሳያል። አንድሮይድ ለኪሴ ማሳወቂያዎችን እና \"በሌሎች መተግበሪያዎች ላይ ማሳየት\"ን እንዲፈቅዱ ይጠይቃል።';

  @override
  String get turnOn => 'አብራ';

  @override
  String get popupAsk => 'ገንዘብ ሲንቀሳቀስ የኪሴ ካርድ ይታይ?';
}
