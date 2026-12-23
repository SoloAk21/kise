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
  String get welcomeTitle => 'ወጪና ገቢዎን በጸጥታ የሚከታተል';

  @override
  String get welcomeBody =>
      'ኪሴ ባንክዎና ቴሌብር የሚልኩልዎትን የግብይት የጽሑፍ መልዕክቶች በማንበብ ወጪዎን፣ ቀሪ ሂሳብዎንና በጀትዎን በግልጽ ያሳውቅዎታል።';

  @override
  String get promiseNoInternet =>
      'ኢንተርኔት የመጠቀም ፈቃድ የለውም። ኪሴ ምንም ነገር ወደ ውጭ መላክ አይችልም።';

  @override
  String get promiseNoAccount => 'መለያ መክፈትም ሆነ መመዝገብ አያስፈልግም፤ ማንም አይከታተልዎትም።';

  @override
  String get promiseEncrypted => 'ማንኛውም መረጃ በዚህ ስልክዎ ላይ ብቻ በሚስጥር ተቆልፎ ይቀመጣል።';

  @override
  String get promiseBackups => 'ባክአፖች ከመተግበሪያው ከመውጣታቸው በፊት ይቆለፋሉ።';

  @override
  String get getStarted => 'እንጀምር';

  @override
  String get next => 'ቀጣይ';

  @override
  String get back => 'ይመለሱ';

  @override
  String get protectTitle => 'ኪሴ መረጃዎን እንዴት እንዲጠብቅልዎት ይፈልጋሉ?';

  @override
  String get modeDevice => 'የስልክ መቆለፊያ (ባዮሜትሪክ)';

  @override
  String get modeDeviceBody =>
      'የመክፈቻው ቁልፍ በስልክዎ የደህንነት ቺፕ ውስጥ ይቀመጣል። በአሻራ፣ በጣት ወይም በስክሪን መቆለፊያ ይከፈታል።';

  @override
  String get modePassphrase => 'የይለፍ ሐረግ';

  @override
  String get modePassphraseBody =>
      'መረጃው እርስዎ በሚመርጡት የይለፍ ሐረግ ብቻ ይከፈታል። በጣም አስተማማኝ ነው፤ ነገር ግን ቢረሱት በዚህ ስልክ ላይ ያለው መረጃ ሊመለስ አይችልም።';

  @override
  String get passphrase => 'የይለፍ ሐረግ';

  @override
  String get confirmPassphrase => 'የይለፍ ሐረጉን ይድገሙ';

  @override
  String get passphraseTooShort => 'እባክዎን ቢያንስ 10 ፊደላት ይጠቀሙ።';

  @override
  String get passphraseMismatch => 'ያስገቧቸው የይለፍ ሐረጎች አልተመሳሰሉም።';

  @override
  String get strengthWeak => 'ደካማ';

  @override
  String get strengthOk => 'መካከለኛ';

  @override
  String get strengthStrong => 'ጠንካራ';

  @override
  String get useAppLock => 'መተግበሪያው ሲከፈት አሻራ ወይም የስክሪን መቆለፊያ ይጠይቅ';

  @override
  String get smsTitle => 'የባንክ የጽሑፍ መልዕክቶች';

  @override
  String get smsBody =>
      'ኪሴ የሚያስቀምጠው እንደ ንግድ ባንክ፣ ቴሌብር፣ አዋሽ ወይም ዳሽን ካሉ ባንኮችና ዋሌቶች የሚመጡ መልዕክቶችን ብቻ ነው። የአንድ ጊዜ ኮዶች (OTP) ይታለፋሉ፤ ከሰዎች የሚላኩ መልዕክቶችም በፍጹም አይቀመጡም።';

  @override
  String get allowSms => 'መልዕክቶችን እንዲያነብ ይፍቀዱ';

  @override
  String get skipSms => 'ለጊዜው ይቆየኝ፤ ግብይቶችን በእጄ አስገባለሁ';

  @override
  String get smsDenied => 'የመልዕክት ፈቃድ አልተሰጠም። በኋላ ላይ ከቅንብሮች ውስጥ መፍቀድ ይችላሉ።';

  @override
  String get settingUp => 'የምስጠራ ቁልፉ እየተዘጋጀ ነው…';

  @override
  String get unlock => 'ይክፈቱ';

  @override
  String get unlockTitle => 'ኪሴ ተቆልፏል';

  @override
  String get unlockReason => 'የሂሳብዎን እንቅስቃሴ ለማየት ይክፈቱ';

  @override
  String get wrongPassphrase => 'የይለፍ ሐረጉ ትክክል አይደለም።';

  @override
  String get home => 'መነሻ';

  @override
  String get activity => 'የሂሳብ እንቅስቃሴ';

  @override
  String get plan => 'ዕቅድ';

  @override
  String get reports => 'ሪፖርቶች';

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get balanceUnknown => 'እስካሁን የታወቀ ቀሪ ሂሳብ የለም';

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
  String get seeAll => 'ሁሉንም ይዩ';

  @override
  String get noTransactions => 'እስካሁን ምንም የሂሳብ እንቅስቃሴ የለም';

  @override
  String get noTransactionsBody =>
      'ከባንክዎ የግብይት መልዕክት ሲደርስዎ እዚህ ዝርዝሩ ይታያል። እንዲሁም የጥሬ ገንዘብ ወጪዎችዎን በ + ቁልፍ ማስገባት ይችላሉ።';

  @override
  String get upcoming => 'የሚመጡ';

  @override
  String dueOn(String date) {
    return '$date ይከፈላል';
  }

  @override
  String unrecognisedBanner(int count) {
    return '$count የባንክ መልዕክቶችን ለይቶ ማንበብ አልተቻለም';
  }

  @override
  String get search => 'በስም፣ በማስታወሻ ወይም በብር መጠን ይፈልጉ';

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
  String get addTransaction => 'ግብይት ይጨምሩ';

  @override
  String get amount => 'መጠን';

  @override
  String get spent => 'ወጪ';

  @override
  String get received => 'ገቢ';

  @override
  String get payee => 'ለማን ተከፈለ / ከማን ተላከ';

  @override
  String get note => 'ማስታወሻ';

  @override
  String get date => 'ቀን';

  @override
  String get category => 'ምድብ';

  @override
  String get noCategory => 'ምድብ የለም';

  @override
  String get save => 'ያስቀምጡ';

  @override
  String get cancel => 'ይቅር';

  @override
  String get delete => 'ይሰርዙ';

  @override
  String get deleteConfirm => 'ይህ ግብይት ይሰረዝ?';

  @override
  String get account => 'ሂሳብ';

  @override
  String get reference => 'የግብይት መለያ ቁጥር (Txn ID)';

  @override
  String get serviceCharge => 'የአገልግሎት ክፍያ';

  @override
  String get vat => 'ቫት';

  @override
  String get balanceAfter => 'ከግብይቱ በኋላ የቀረ ሂሳብ';

  @override
  String get originalMessage => 'የደረሰው የባንክ መልዕክት';

  @override
  String get excludeFromTotals => 'በወጪና ገቢ ድምር እንዲሁም በበጀት ውስጥ አይካተት';

  @override
  String get excludeHint => 'በራስዎ የተለያዩ የባንክ ሂሳቦች መካከል ለተደረገ ዝውውር';

  @override
  String get budgets => 'ወርሃዊ በጀቶች';

  @override
  String get budgetsEmpty => 'የወር ወጪዎን ለመቆጣጠር ለአንድ ምድብ ወርሃዊ የገንዘብ ገደብ ያስቀምጡ።';

  @override
  String get addBudget => 'በጀት ይጨምሩ';

  @override
  String get limit => 'ወርሃዊ ገደብ';

  @override
  String leftOf(String left, String limit) {
    return 'ከ$limit $left ቀርቷል';
  }

  @override
  String overBy(String amount) {
    return 'በ$amount በልጧል';
  }

  @override
  String get goals => 'የቁጠባ ዕቅዶች';

  @override
  String get goalsEmpty => 'ለአንድ ጉዳይ ገንዘብ እያጠራቀሙ ነው? የቁጠባ ግብ አስቀምጠው እዚህ ይከታተሉ።';

  @override
  String get addGoal => 'የቁጠባ ግብ ይጨምሩ';

  @override
  String get goalName => 'ገንዘቡን ለምን ጉዳይ ነው የሚቆጥቡት?';

  @override
  String get target => 'የሚፈለገው ጠቅላላ መጠን';

  @override
  String get savedSoFar => 'እስካሁን የተቆጠበ';

  @override
  String get addMoney => 'ገንዘብ ይጨምሩ';

  @override
  String get deadlineOptional => 'የመጨረሻ ቀን (ካስፈለገ)';

  @override
  String get lastSixMonths => 'ያለፉት 6 ወራት';

  @override
  String get byCategory => 'ወጪ በምድብ';

  @override
  String get feesByBank => 'ክፍያዎች በባንክ';

  @override
  String get feesExplain => 'ባንኮችና ቴሌብር የቆረጧቸው የአገልግሎት ክፍያዎች፣ ቀረጥና ቫት።';

  @override
  String get recurring => 'ቋሚ/ተደጋጋሚ ክፍያዎች';

  @override
  String get recurringEmpty =>
      'በየሳምንቱ ወይም በየወሩ የሚከፈሉ መደበኛ ክፍያዎች እዚህ ዝርዝራቸው ይቀመጣል።';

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
  String get appLockBody => 'መተግበሪያው ሲከፈት አሻራ ወይም የስክሪን መቆለፊያ ይጠይቅ';

  @override
  String get hideContent => 'ከቅርብ መተግበሪያዎች ዝርዝር ይደብቁ፤ ስክሪንሾት ይከልክሉ';

  @override
  String get protection => 'ጥበቃ';

  @override
  String get changePassphrase => 'የይለፍ ሐረግ ይቀይሩ';

  @override
  String get switchToPassphrase => 'ወደ ይለፍ ሐረግ ይቀይሩ';

  @override
  String get switchToDevice => 'ወደ ስልክ ደህንነት ይቀይሩ';

  @override
  String get backup => 'ባክአፕ';

  @override
  String get backupNow => 'አሁን ባክአፕ ያድርጉ';

  @override
  String get backupNowBody =>
      'የተቆለፈ የባክአፕ ቅጂ በስልክዎ፣ በGoogle Drive ወይም በሌላ ፋይል ማከማቻ ያስቀምጡ';

  @override
  String get restore => 'ከባክአፕ ይመልሱ';

  @override
  String get restoreBody => 'በኪሴ ውስጥ ያለውን መረጃ በሙሉ በባክአፕ ቅጂው ይተካዋል';

  @override
  String restoreConfirm(String date) {
    return 'የ$date ባክአፕ ይመለስ? አሁን በስልክዎ ያለው የኪሴ መረጃ በሙሉ በባክአፑ ይተካል።';
  }

  @override
  String get restored => 'ባክአፑ ተመልሷል';

  @override
  String get backupSaved => 'ባክአፑ ተቀምጧል';

  @override
  String get backupPassphraseTitle => 'የባክአፕ ይለፍ ሐረግ';

  @override
  String get backupPassphraseBody =>
      'ይህ የባክአፕ ቅጂ በዚህ የይለፍ ሐረግ ብቻ ነው የሚቆለፈው። ያለዚህ ሐረግ እርስዎም ሆኑ ማንም ሰው ሊከፍተው አይችልም። እባክዎን የሆነ ቦታ ጽፈው ያስቀምጡት።';

  @override
  String get generate => 'ኪሴ በራሱ ይፍጠርልኝ';

  @override
  String get copied => 'ተቀድቷል';

  @override
  String get autoBackup => 'ራስ-ሰር ባክአፕ';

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
  String get chooseFolder => 'ፎልደር ይምረጡ';

  @override
  String get turnOff => 'ያጥፉ';

  @override
  String get daily => 'በየቀኑ';

  @override
  String get weekly => 'በየሳምንቱ';

  @override
  String lastBackup(String date) {
    return 'የመጨረሻ ባክአፕ፦ $date';
  }

  @override
  String get notABackup => 'ይህ ፋይል የኪሴ ባክአፕ አይደለም።';

  @override
  String get backupDamaged =>
      'ይህ ባክአፕ አልተከፈተም። ከሌላ የጉግል መለያ ሊሆን ይችላል፣ ወይም ፋይሉ ተበላሽቷል።';

  @override
  String get backupNewer => 'ይህ ባክአፕ የተሰራው በአዲስ የኪሴ ስሪት ነው።';

  @override
  String get exportCsv => 'በኤክሴል ሰንጠረዥ መልክ (CSV) ያውጡ';

  @override
  String get exportCsvBody =>
      'ይህ ፋይል ሚስጥሩ ያልተቆለፈ በመሆኑ ማንኛውም ፋይሉን ያገኘ ሰው ሊያነበው ይችላል።';

  @override
  String get categories => 'ምድቦችና ደንቦች';

  @override
  String get rules => 'ደንቦች';

  @override
  String get rulesEmpty =>
      'አንድ ክፍያ ምድብ ሲሰጡት ተከፋዩ እዚህ ይታያል፤ ቀሪዎቹንም ኪሴ በዚያው ይመድባል።';

  @override
  String get newCategory => 'አዲስ ምድብ';

  @override
  String get name => 'ስም';

  @override
  String get income => 'ገቢ';

  @override
  String get manageAccounts => 'ሂሳቦች';

  @override
  String get rename => 'ስም ይቀይሩ';

  @override
  String get hide => 'ይደብቁ';

  @override
  String get show => 'ያሳዩ';

  @override
  String get unrecognised => 'ያልተለዩ መልዕክቶች';

  @override
  String get unrecognisedEmpty => 'ሁሉም የባንክ መልዕክቶች ተነብበዋል።';

  @override
  String get unrecognisedHelp =>
      'እነዚህ መልዕክቶች የባንክ ማሳወቂያዎች ይመስላሉ፤ ነገር ግን ኪሴ በደንብ ሊያነባቸው አልቻለም። በእጅዎ መመዝገብ ይችላሉ።';

  @override
  String get addByHand => 'በእጅ ይጨምሩ';

  @override
  String get dismiss => 'ይተዉ';

  @override
  String get teachKise => 'ለKise ያስተምሩ';

  @override
  String get teachKiseHelp =>
      'መልዕክቱ የሚለውን ይምረጡ። Kise ከአሁን በኋላ እንዲህ ያሉ መልዕክቶችን በተመሳሳይ መንገድ ያነባል።';

  @override
  String get teachAmount => 'የገንዘቡ መጠን የትኛው ቁጥር ነው?';

  @override
  String get teachBalance => 'ቀሪ ሂሳቡ የትኛው ቁጥር ነው? (ካለ)';

  @override
  String get noneShown => 'የለም';

  @override
  String get teachSaved => 'ተቀምጧል። Kise እንዲህ ያሉ መልዕክቶችን ያነባል።';

  @override
  String get inOutChart => 'በየወሩ የገባና የወጣ ገንዘብ ገበታ';

  @override
  String get taughtFormats => 'ለKise ያስተማሩት';

  @override
  String taughtFormatsBody(int count) {
    return '$count የመልዕክት ዓይነቶች። ለመርሳት ይንኩ፤ የተቀመጡ ግብይቶች አይነኩም።';
  }

  @override
  String get forgetTaughtTitle => 'ያስተማሩትን ይርሳ?';

  @override
  String get forgetTaughtBody =>
      'Kise እነዚህን የመልዕክት ዓይነቶች በራሱ ማንበብ ያቆማል። የተቀመጡ ግብይቶች እንዳሉ ይቆያሉ።';

  @override
  String get forget => 'ይርሳ';

  @override
  String get rescan => 'አዲስ የባንክ መልዕክቶችን ይፈልጉ';

  @override
  String rescanDone(int count) {
    return '$count አዲስ ግብይቶች';
  }

  @override
  String get eraseAll => 'ሁሉንም መረጃ ያጥፉ';

  @override
  String get eraseConfirm =>
      'በዚህ ስልክ ላይ ያሉ ሁሉም ግብይቶች፣ በጀቶችና የቁጠባ ግቦች ይሰረዙ? ይህ እርምጃ ፈጽሞ አይመለስም። አስፈላጊ ከሆነ አስቀድመው ባክአፕ ያድርጉ።';

  @override
  String get erase => 'ያጥፉ';

  @override
  String get about => 'ስለ ኪሴና ግላዊነት';

  @override
  String get aboutBody =>
      'ኪሴ ነፃና ክፍት ምንጭ ሶፍትዌር ነው (GPL-3.0)። የኢንተርኔት ፈቃድ፣ ክትትል ወይም ማስታወቂያ የለውም። እርስዎ ራስዎ ካልላኩት ወይም ባክአፕ ካላደረጉት በስተቀር መረጃዎ ከስልክዎ አይወጣም።';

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
  String get restoreAction => 'ይመልሱ';

  @override
  String get copy => 'ይቅዱ';

  @override
  String get writeItDown => 'ይህንን ጽፈው አስተማማኝ ቦታ ያስቀምጡት። ኪሴ ዳግመኛ ሊያሳየዎት አይችልም።';

  @override
  String get appLockNeedsScreenLock => 'መጀመሪያ በስልክዎ ቅንብሮች ውስጥ የስክሪን መቆለፊያ ያብሩ።';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሂሳቦች',
      one: '1 ሂሳብ',
    );
    return '$_temp0';
  }

  @override
  String achievedCount(int count) {
    return '$count ተሳክተዋል';
  }

  @override
  String get active => 'በሥራ ላይ';

  @override
  String get addRecurring => 'ተደጋጋሚ ክፍያ ይጨምሩ';

  @override
  String get balanceOf => 'የሂሳብ ቀሪ፦';

  @override
  String get calendar => 'የዘመን አቆጣጠር';

  @override
  String get capExplain =>
      'በአንድ ወር ውስጥ ለማውጣት የሚፈልጉት ጠቅላላ የወጪ ገደብ። መነሻ ገጹ ዛሬ ምን ያህል ማውጣት እንደሚችሉ ያሰላልዎታል።';

  @override
  String capSuggestionBody(String amount) {
    return 'በወር በአማካይ ወደ $amount ያወጣሉ። ገደብ ቢያስቀምጡለት ይሻላል።';
  }

  @override
  String get capSuggestionNoData => 'ለወር ወጪ ገደብ ያስቀምጡ።';

  @override
  String get capSuggestionTitle => 'የወር ወጪ ገደብ';

  @override
  String cashSaved(String amount) {
    return 'የጥሬ ገንዘብ ቀሪ $amount ሆኗል';
  }

  @override
  String get checkMessages => 'አዲስ መልዕክቶችን ፈልግ';

  @override
  String get coinsAndOther => 'ሳንቲምና ሌሎች';

  @override
  String get confirm => 'አረጋግጥ';

  @override
  String get confirmDetected => 'ኪሴ የሚደጋገሙ ክፍያዎችን አግኝቷል። ትክክለኞቹን ከታች ያረጋግጡ።';

  @override
  String get countCash => 'የኪስ ጥሬ ገንዘብ ይቁጠሩ';

  @override
  String get countCashBody =>
      'በኪስዎ ያለውን ጥሬ ብር ይቁጠሩ፤ ኪሴ የቀረውን የጥሬ ገንዘብ ሂሳብ ይይዝልዎታል።';

  @override
  String get createGoal => 'የቁጠባ ግብ ይፍጠሩ';

  @override
  String get day => 'ቀን';

  @override
  String detectedForYou(int count) {
    return 'ኪሴ ያገኛቸው ($count)';
  }

  @override
  String get dismissed => 'የተተዉ';

  @override
  String get dueToday => 'ዛሬ የሚከፈል';

  @override
  String get dueTomorrow => 'ነገ የሚከፈል';

  @override
  String get editGoal => 'ግብ ያስተካክሉ';

  @override
  String get emergencyFund => 'የአደጋ ጊዜ መጠባበቂያ';

  @override
  String emergencySuggestion(String amount) {
    return 'የ3 ወር መደበኛ ወጪዎ (ወደ $amount ገደማ) በመጠባበቂያ ሂሳብዎ ውስጥ ቢቀመጥ ይመረጣል።';
  }

  @override
  String get ethiopian => 'የኢትዮጵያ';

  @override
  String get everyYear => 'በየዓመቱ';

  @override
  String get exportAction => 'ያውጡ';

  @override
  String get exportJson => 'እንደ JSON ያውጡ';

  @override
  String get exportJsonBody => 'ሁሉም መረጃ ሊነበብ በሚችል ፋይል፣ ለሌሎች መተግበሪያዎች';

  @override
  String get exportJsonWarning =>
      'ይህ ፋይል አልተቆለፈም። ያገኘው ሁሉ እያንዳንዱን ግብይትና መልዕክት ማንበብ ይችላል። ቅጂ ለማስቀመጥ የተቆለፈ ባክአፕ ይጠቀሙ።';

  @override
  String get goalBalance => 'የሂሳብ ቀሪ';

  @override
  String get goalBalanceBody =>
      'እድገቱ የመረጧቸውን ሂሳቦች ቀሪ ይከተላል፤ ለምሳሌ ለአደጋ ጊዜ ገንዘብ።';

  @override
  String get goalManual => 'በእጅ የሚቆጠብ';

  @override
  String get goalManualBody => 'ገንዘቡን ራስዎ ይጨምራሉ።';

  @override
  String get goalReached => 'ግቡ ተሳክቷል';

  @override
  String get gregorian => 'የፈረንጆች';

  @override
  String get hideAmounts => 'መጠኖችን ይደብቁ';

  @override
  String get hideAmountsBody => 'በመነሻ ገጹ ዓይኑን እስኪነኩ ድረስ መጠኖች ይደበቃሉ';

  @override
  String leftThisMonth(String amount) {
    return 'በዚህ ወር $amount ቀርቷል';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% ይመሳሰላል';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ቀናት',
      one: '1 ቀን',
    );
    return '$_temp0';
  }

  @override
  String nMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ወራት',
      one: '1 ወር',
    );
    return '$_temp0';
  }

  @override
  String nWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ሳምንታት',
      one: '1 ሳምንት',
    );
    return '$_temp0';
  }

  @override
  String nearLimitCount(int count) {
    return '$count ወደ ገደቡ ተጠግተዋል';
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
  String get noPeopleBody => 'ገንዘብ የላኩላቸው ወይም የላኩልዎ ሰዎች እዚህ ይታያሉ።';

  @override
  String get nothingRecurring => 'እስካሁን ተደጋጋሚ የለም';

  @override
  String get nothingRecurringBody =>
      'ኪራይ፣ የወር ክፍያዎችና ሌሎች መደበኛ ክፍያዎች ሲደጋገሙ እዚህ ይታያሉ፤ ወይም ራስዎ ይጨምሩ።';

  @override
  String onTrackCount(int count) {
    return '$count በዕቅዱ መሠረት';
  }

  @override
  String otherAccounts(int count) {
    return 'ሌሎች ($count ሂሳብ)';
  }

  @override
  String get people => 'ሰዎች';

  @override
  String get perMonth => 'በወር የሚደጋገም';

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
    return 'በቀን $perDay ቢያወጡ $span ይበቃል';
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
  String get showAmounts => 'መጠኖችን ያሳዩ';

  @override
  String showMore(int count) {
    return 'ሁሉንም አሳይ ($count ተጨማሪ)';
  }

  @override
  String get spendingCap => 'የወር ወጪ ገደብ';

  @override
  String get spentWithoutBudget => 'በዚህ ወር ያለ በጀት የወጣ';

  @override
  String get stopTracking => 'መከታተል ያቁሙ';

  @override
  String toGo(String amount) {
    return '$amount ይቀራል';
  }

  @override
  String get todayYouCanSpend => 'ዛሬ ማውጣት የሚችሉት';

  @override
  String get total => 'ድምር';

  @override
  String get transactions => 'ግብይቶች';

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ግብይቶች',
      one: '1 ግብይት',
    );
    return '$_temp0';
  }

  @override
  String get wallets => 'ሂሳቦች';

  @override
  String get week => 'ሳምንት';

  @override
  String get yearly => 'ዓመታዊ';

  @override
  String yourAverage(String amount) {
    return 'የወር አማካይዎ፦ $amount';
  }

  @override
  String get yourRecurring => 'የእርስዎ ተደጋጋሚ ክፍያዎች';

  @override
  String get googleBackup => 'የጉግል ባክአፕ';

  @override
  String get googleBackupBody => 'ተቆልፎ፣ በራስዎ የጉግል መለያ። አዲስ ስልክ ላይ ይመለሳል።';

  @override
  String get googleBackupHelp =>
      'ኪሴ ቅጂውን በዚህ የይለፍ ሐረግ ይቆልፋል። አንድሮይድ ከስልክዎ ባክአፕ ጋር በጉግል መለያዎ ያስቀምጠዋል፤ ኪሴን በአዲስ ወይም ዳግም በተጀመረ ስልክ ሲጭኑ ይመልሰዋል። የሚከፍተው ይህ የይለፍ ሐረግ ብቻ ነው።';

  @override
  String get backupFound => 'ባክአፕ ተገኝቷል';

  @override
  String backupFoundBody(String date) {
    return 'የ$date የጉግል ባክአፕዎ በዚህ ስልክ ላይ አለ። ሙሉ ታሪክዎ ይመለስ?';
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
  String get alertsDenied => 'በአንድሮይድ ቅንብሮች ለኪሴ ማሳወቂያ ይፍቀዱ';

  @override
  String get alertPublic => 'አዲስ ግብይት';

  @override
  String get alertChannel => 'ግብይቶች';

  @override
  String get equbIdir => 'እቁብ እና እድር';

  @override
  String get addGroup => 'ማህበር/ቡድን ይጨምሩ';

  @override
  String get editGroup => 'ማህበር ያስተካክሉ';

  @override
  String get groupsEmpty => 'የእቁብ ዙርያዎችንና የእድር መዋጮዎችን እዚህ ይከታተሉ።';

  @override
  String get equb => 'እቁብ';

  @override
  String get idir => 'እድር';

  @override
  String get eachPayment => 'በየተራው የሚከፈል መጠን';

  @override
  String get members => 'አባላት';

  @override
  String get firstPayment => 'የመጀመሪያ ክፍያ';

  @override
  String get myTurnOptional => 'የእኔ የዕጣ መውሰጃ ተራ (አማራጭ)';

  @override
  String get roundsPaid => 'የተከፈሉ ዙሮች';

  @override
  String get paidThisRound => 'የዚህን ዙር ከፍያለሁ';

  @override
  String get potReceivedLabel => 'ዕጣዬን ወስጃለሁ';

  @override
  String paidSoFar(String amount) {
    return 'እስካሁን $amount ተከፍሏል';
  }

  @override
  String potOn(String amount, String date) {
    return 'ዕጣ $amount በ$date';
  }

  @override
  String nextPaymentOn(String date) {
    return 'ቀጣይ ክፍያ $date';
  }

  @override
  String get loans => 'ብድሮች';

  @override
  String get addLoan => 'የብድር መዝገብ ይጨምሩ';

  @override
  String get editLoan => 'ብድር ያስተካክሉ';

  @override
  String get loansEmpty => 'ያበደሩት ወይም የተበደሩት ገንዘብ ከመመለሻ ቀኑ ጋር እዚህ ይመዘገባል።';

  @override
  String get iLent => 'ያበደርኩት';

  @override
  String get iBorrowed => 'የተበደርኩት';

  @override
  String get personName => 'ሰው';

  @override
  String owedToYou(String amount) {
    return 'የሚመለስልዎ $amount';
  }

  @override
  String youOwe(String amount) {
    return 'ያለብዎ ዕዳ $amount';
  }

  @override
  String get repaidSoFar => 'እስካሁን የተመለሰ';

  @override
  String get addRepayment => 'የተመለሰ ገንዘብ ይመዝግቡ';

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
    return '+$amount ካለፈው ወር የተሸጋገረ';
  }

  @override
  String savedOfIncome(String pct) {
    return '$pct% ቆጥበዋል';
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
  String get backupStale => 'ባለፉት 7 ቀናት ባክአፕ አልተደረገም';

  @override
  String get filters => 'ማጣሪያዎች';

  @override
  String get allAccounts => 'ሁሉም ሂሳቦች';

  @override
  String get minAmount => 'ቢያንስ';

  @override
  String get maxAmount => 'ቢበዛ';

  @override
  String get clearFilters => 'ሁሉንም አጽዳ';

  @override
  String get summary => 'ማጠቃለያ';

  @override
  String get copyRedacted => 'የግል መረጃ ሳይኖር ቅዳ';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count በሥራ ላይ',
      zero: 'እስካሁን የለም',
    );
    return '$_temp0';
  }

  @override
  String get backupWhere => 'ባክአፑ የት ይቀመጥ?';

  @override
  String get backupToDrive => 'ጉግል ድራይቭ';

  @override
  String get backupToDriveBody =>
      'የጉግል መለያዎንና በድራይቭ ውስጥ ፎልደር ይምረጡ። ኪሴ እዚያ አንድ የተቆለፈ ፋይል ያድሳል፤ የድራይቭ መተግበሪያው ይጭነዋል።';

  @override
  String get backupToFolder => 'ፎልደር';

  @override
  String get backupToFolderBody =>
      'በዚህ ስልክ፣ በሚሞሪ ካርድ ወይም በሌላ ማከማቻ። የመጨረሻዎቹን 5 ቅጂዎች ያስቀምጣል።';

  @override
  String get chooseInDrive => 'በድራይቭ ይምረጡ';

  @override
  String get driveHint => 'በሚቀጥለው ገጽ ምናሌውን ከፍተው ድራይቭንና መለያዎን ይምረጡ፣ ከዚያ ሴቭ ይጫኑ።';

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
  String get scamTitle => 'የማጭበርበር መልዕክት ሊሆን ይችላል';

  @override
  String get scamBody => 'ባንኮች ፒን ወይም ኮድ በኤስኤምኤስ አይጠይቁም። ሊንክ አይጫኑ፤ መልስም አይስጡ።';

  @override
  String get popupOpen => 'ኪሴን ክፈት';

  @override
  String get popupStop => 'አቁም';

  @override
  String get popupCard => 'ብቅ የሚል ፈጣን ማስታወቂያ (Pop-up)';

  @override
  String get popupCardBody => 'ገንዘብ ወጪ ወይም ገቢ ሲሆን የስክሪኑ ላይ ፈጣን የኪሴ ማስታወቂያ ይውጣ';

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
  String get aboutShort => 'የግል፣ ያለ ኢንተርኔት፣ ክፍት ምንጭ';

  @override
  String versionLabel(String version) {
    return 'ስሪት $version';
  }

  @override
  String get appearance => 'ገጽታ';

  @override
  String get themeSystem => 'እንደ ስልኩ';

  @override
  String get themeLight => 'ነጭ';

  @override
  String get themeDark => 'ጥቁር';

  @override
  String get stateOn => 'በርቷል';

  @override
  String get stateOff => 'ጠፍቷል';

  @override
  String get exportSection => 'ወደ ውጭ ማውጣት';

  @override
  String get vsLastMonth => 'ወጪ ካለፈው ወር ጋር';

  @override
  String get savedLabel => 'ተቆጥቧል';

  @override
  String get alertsStepTitle => 'የገንዘብ እንቅስቃሴን ወዲያው ይወቁ';

  @override
  String get alertsStepBody =>
      'የባንክ መልዕክት ሲመጣ ኪሴ ማሳወቂያና በስክሪኑ ላይ ካርድ ያሳያል። አንድሮይድ ለኪሴ ማሳወቂያና \"በሌሎች መተግበሪያዎች ላይ አሳይ\" እንዲፈቅዱ ይጠይቅዎታል።';

  @override
  String get turnOn => 'ያብሩ';

  @override
  String get popupAsk => 'ገንዘብ ሲንቀሳቀስ የኪሴ ካርድ ይውጣ?';

  @override
  String get backupStepTitle => 'ቅጂ በጉግል መለያዎ ያስቀምጡ';

  @override
  String get backupStepBody =>
      'ይህ ስልክ ቢጠፋ ወይም ቢጀመር ኪሴ ሁሉንም ይመልሳል። ቅጂው ከመተግበሪያው ከመውጣቱ በፊት ይቆለፋል፤ የሚያስቀምጠውም የአንድሮይድ የራሱ የስልክ ባክአፕ ነው። ኪሴ ራሱ ኢንተርኔት አይጠቀምም።';

  @override
  String get backupStepSamePass => 'አሁን በመረጡት የይለፍ ሐረግ ተቆልፏል።';

  @override
  String get backupStepNewPass =>
      'የባክአፕ የይለፍ ሐረግ ይምረጡና ይጻፉት። አዲስ ስልክ ላይ ያስፈልግዎታል።';

  @override
  String get syncNow => 'አሁን ወደ ጉግል ባክአፕ ያድርጉ';

  @override
  String get syncQueued =>
      'ቅጂው ታድሷል። አንድሮይድ በሚቀጥለው የስልክ ባክአፕ ይልከዋል፤ ብዙ ጊዜ ማታ በዋይፋይ።';

  @override
  String get manageGoogleBackup => 'የጉግል መለያ እና የስልክ ባክአፕ';

  @override
  String get manageGoogleBackupBody => 'መለያውን ይምረጡ ወይም የስልክ ባክአፕ መብራቱን ያረጋግጡ';

  @override
  String get profile => 'መገለጫ';

  @override
  String get addYourName => 'ስምዎን ያስገቡ';

  @override
  String get nameOnlyHere => 'የሚታየው በዚህ ስልክ ላይ ብቻ ነው';

  @override
  String usingSince(String date) {
    return 'ከ$date ጀምሮ ኪሴን እየተጠቀሙ ነው';
  }

  @override
  String get preferences => 'ምርጫዎች';

  @override
  String get savedItems => 'የተቀመጡ';

  @override
  String get backupStatus => 'ባክአፕ';

  @override
  String get backupOffAll => 'እስካሁን ባክአፕ የለም';

  @override
  String googleBackupOnAt(String date) {
    return 'የጉግል ባክአፕ በርቷል · $date';
  }

  @override
  String get googleBackupWaiting => 'የጉግል ባክአፕ በርቷል · የመጀመሪያው ቅጂ እየተጠበቀ ነው';

  @override
  String folderBackupAt(String date) {
    return 'የፎልደር ባክአፕ · $date';
  }

  @override
  String get onThisPhoneOnly => 'ሁሉም ነገር እዚሁ ስልክ ላይ ይቀራል። ኪሴ መለያም ሰርቨርም የለውም።';

  @override
  String get homePeriod => 'መነሻ ገጹ የሚያሳየው';

  @override
  String get pairTransfers => 'በሂሳቦቼ መካከል የሚደረጉ ዝውውሮችን ለይ';

  @override
  String get pairTransfersBody =>
      'ከአንዱ ሂሳብዎ ተልኮ በ15 ደቂቃ ውስጥ ወደ ሌላው የገዛ ሂሳብዎ የገባ ገንዘብ እንደ አላስፈላጊ ወጪ ወይም ገቢ እንዳይቆጠር ይደረጋል';

  @override
  String get help => 'እገዛ';

  @override
  String get helpBody => 'ለተለመዱ ጥያቄዎች መልሶች';

  @override
  String get faq1Q => 'ቀሪ ሂሳቤ ከባንኩ ጋር ለምን አይመሳሰልም?';

  @override
  String get faq1A =>
      'ኪሴ ቀሪ ሂሳብን የሚያሰላው ካነበባቸው መልዕክቶች ነው። አንድ መልዕክት ከጠፋ ወይም ከተሰረዘ ልዩነት ሊፈጠር ይችላል። አብዛኞቹ የባንክ መልዕክቶች አዲሱን ቀሪ ሂሳብ ስለሚይዙ ኪሴ በሚቀጥለው መልዕክት ራሱን ያስተካክላል።';

  @override
  String get faq2Q => 'አንድ ግብይት የተሳሳተ ምድብ ይዟል';

  @override
  String get faq2A =>
      'ግብይቱን ከፍተው ትክክለኛውን ምድብ ይምረጡ። ኪሴ ከተመሳሳይ ስም ለሚመጡ ግብይቶች ሁሉ እንዲጠቀምበት ይጠይቅዎታል።';

  @override
  String get faq3Q => 'የባንኬ መልዕክቶች አይታዩም';

  @override
  String get faq3A =>
      'ኪሴ የሚያውቃቸውን ባንኮችና ዋሌቶች፣ እንዲሁም እርስዎ ባንኬ ያሉትን ማንኛውንም ላኪ ያነባል። ቅንብሮች > ባንኮችና ዋሌቶች ውስጥ ይግቡ፤ በስልክዎ ላይ የገንዘብ መልዕክት የላኩ ላኪዎች እዚያ ይታያሉ። የእርስዎን ነክተው ባንኩን ወይም «ሌላ ባንክ» ይምረጡ። የቆዩ መልዕክቶቹም ይነበባሉ።';

  @override
  String get faq4Q => 'ማሳወቂያዎች ዘግይተው ወይም ጭራሽ አይመጡም';

  @override
  String get faq4A =>
      'አንዳንድ ስልኮች (ቴክኖ፣ ኢንፊኒክስ፣ አይቴል፣ ሻዎሚ እና ሌሎች) ባትሪ ለመቆጠብ መተግበሪያዎችን ከጀርባ ያቆማሉ። ቅንብሮች > ማሳወቂያዎች > ማሳወቂያዎች እንዲሠሩ ውስጥ ገብተው ለኪሴ ይፍቀዱ።';

  @override
  String get faq5Q => 'ስልኬ ቢጠፋ መረጃዬን እንዴት እጠብቃለሁ?';

  @override
  String get faq5A =>
      'ቅንብሮች > ባክአፕ ውስጥ የጉግል ባክአፕን አብርተው ይተዉት። በየጥቂት ሰዓቱ ራሱ የተቆለፈ ቅጂ ያስቀምጣል። ለተጨማሪ ቅጂ ወደ ፎልደር የሚደረግ ራስ-ሰር ባክአፕን ያብሩ። ተጨማሪ መክፈቻ ከፈለጉ በቅንብሮች > ባክአፕ ውስጥ የባክአፕ ፓስወርድ ያዘጋጁ።';

  @override
  String get faq6Q => 'ወደ አዲስ ስልክ እንዴት እዛወራለሁ?';

  @override
  String get faq6A =>
      'በአዲሱ ስልክ በዚያው የጉግል መለያ ይግቡ፤ ሲጠየቁም የድሮውን ስልክ የስክሪን መቆለፊያ ያስገቡ፣ አንድሮይድ መተግበሪያዎችዎን ይመልሳል። ኪሴን ሲጭኑ ሁሉንም ራሱ ይመልሳል። ይህ ካልሆነ በድሮው ስልክ \"አሁን ባክአፕ ያድርጉ\"፣ በአዲሱ ደግሞ ቅንብሮች > ባክአፕ > ከባክአፕ ይመልሱ ይጠቀሙ።';

  @override
  String get faq7Q => 'የገንዘብ መረጃዬን ሌላ ሰው ማየት ይችላል?';

  @override
  String get faq7A =>
      'አይችልም። ኪሴ የኢንተርኔት ፈቃድም ሆነ መለያ የለውም። መረጃዎ በዚህ ስልክ ላይ ተቆልፎ ይቀመጣል። ባክአፕዎ የሚቆለፈው በጉግል ከጫፍ እስከ ጫፍ በተመሰጠረ የስልክ ባክአፕ ውስጥ ብቻ በሚሄድ ቁልፍ ነው፤ ይህንንም የሚከፍተው የስልክዎ መቆለፊያ ብቻ ነው።';

  @override
  String get faq8Q => 'የይለፍ ሐረጌን ረሳሁ';

  @override
  String get faq8A =>
      'ማንም ሊመልሰው አይችልም፤ ገንቢውም ጭምር። ባክአፖች የይለፍ ሐረግ አይጠቀሙም፤ ስለዚህ በአዲስ ስልክ በጉግል መለያዎና በስክሪን መቆለፊያዎ ይመለሳሉ። ኪሴን ለመክፈት የይለፍ ሐረግ መርጠው ከረሱት በዚህ ስልክ ያለው መረጃ አይከፈትም፤ ነገር ግን ከባክአፕ መመለስ ይችላሉ።';

  @override
  String get reportProblem => 'ችግር ወይም የጎደለ ባንክ ያሳውቁ';

  @override
  String get reportProblemBody =>
      'የኪሴን የGitHub ገጽ በብራውዘርዎ ይከፍታል። የሂሳብ ቁጥሮችን በፍጹም አያካትቱ።';

  @override
  String get shareToDeveloper => 'ለገንቢው ይላኩ';

  @override
  String get shareSubject => 'ኪሴ ማንበብ ያልቻለው መልዕክት';

  @override
  String get batteryTitle => 'ማሳወቂያዎች እንዲሠሩ';

  @override
  String get batteryOff =>
      'ስልክዎ ኪሴን ከጀርባ ሊያቆመው ይችላል። ይጫኑና ለኪሴ \"ፍቀድ\" ወይም \"አታመቻች\" ይምረጡ።';

  @override
  String get batteryOn => 'ኪሴ ከጀርባ መሥራት ይችላል።';

  @override
  String get checkUpdates => 'አዲስ ስሪት ይፈልጉ';

  @override
  String get checkUpdatesBody => 'የማውረጃ ገጹን በብራውዘርዎ ይከፍታል';

  @override
  String get autoBackupNote =>
      'ራስ-ሰር፦ የጉግል የስልክ ባክአፕ በስክሪን መቆለፊያዎ ይቆልፈዋል። የሚያስታውሱት ነገር የለም፤ በአዲስ ስልክ በዚያው የጉግል መለያ ገብተው የድሮውን የስክሪን መቆለፊያ ያስገቡ።';

  @override
  String get bkAutoTitle => 'በራስ-ሰር ባክአፕ ተደርጓል';

  @override
  String get bkAutoBody =>
      'የሚያስታውሱት ነገር የለም። በአዲስ ስልክ በዚያው የጉግል መለያ ገብተው የድሮውን የስክሪን መቆለፊያ ያስገቡ፤ ኪሴ ሁሉንም ይመልሳል።';

  @override
  String get bkPassTitle => 'በባክአፕ የይለፍ ሐረግዎ ተቆልፏል';

  @override
  String get bkPassBody =>
      'በአዲስ ስልክ ኪሴን ጭነው ይህንን ሐረግ ያስገቡ። ደህንነቱ በተጠበቀ ቦታ ጽፈው ያስቀምጡት።';

  @override
  String get bkOffTitle => 'ባክአፕ አልተደረገም';

  @override
  String get bkOffBody => 'ስልክዎ ቢጠፋ የገንዘብ መዝገብዎ እንዳይጠፋ የጉግል ባክአፕን ያብሩ።';

  @override
  String get nkReceived => 'ገቢ';

  @override
  String get nkSent => 'የተላከ';

  @override
  String get nkPaid => 'ክፍያ';

  @override
  String get nkAirtime => 'የአየር ሰዓት';

  @override
  String get nkCash => 'ጥሬ ገንዘብ ማውጣት';

  @override
  String get nkRefund => 'ተመላሽ';

  @override
  String get nkReason => 'ምክንያት';

  @override
  String get correctBalance => 'ቀሪ ሂሳብ ያስተካክሉ';

  @override
  String get correctBalanceBody =>
      'የባንክዎ ወይም የዋሌትዎ መተግበሪያ አሁን የሚያሳየውን ቀሪ ሂሳብ ያስገቡ። አዳዲስ መልዕክቶች ከዚህ ይቀጥላሉ።';

  @override
  String balanceSet(String amount) {
    return 'ቀሪ ሂሳብ $amount ሆኗል';
  }

  @override
  String get secBanks => 'ባንኮችና ዋሌቶች';

  @override
  String secBanksSub(int n) {
    return '$n የሚደገፉ · የእርስዎን ያክሉ';
  }

  @override
  String get secMessages => 'መልዕክቶች';

  @override
  String get secAlerts => 'ማሳወቂያዎች';

  @override
  String get secFiles => 'ፋይሎችና ማውጫ';

  @override
  String get banksBody =>
      'ኪሴ የሚያነበው ከእነዚህ ላኪዎች የሚመጡ መልዕክቶችን ብቻ ነው። ባንክዎ ከሌለ ከታች ካለው ዝርዝር ይምረጡ ወይም ላኪውን ያክሉ።';

  @override
  String get foundOnPhone => 'በስልክዎ ላይ የተገኙ';

  @override
  String get foundBody => 'እነዚህ ላኪዎች የብር መጠን ያለው መልዕክት ልከዋል። ባንክዎ የሆነውን ይንኩ።';

  @override
  String get foundNone => 'በዚህ ስልክ ላይ ሌላ የገንዘብ መልዕክት የላከ የለም።';

  @override
  String moneyMessages(int n) {
    return 'መጠን ያላቸው $n መልዕክቶች';
  }

  @override
  String get whichBank => 'እነዚህን የሚልከው የትኛው ባንክ ነው?';

  @override
  String get otherBank => 'ሌላ ባንክ';

  @override
  String get bankName => 'የባንኩ ስም';

  @override
  String get yourSenders => 'እርስዎ ያከሏቸው';

  @override
  String get addSender => 'ላኪን በስም ያክሉ';

  @override
  String get senderHint => 'የላኪው ስም፣ መልዕክቶች ላይ እንደሚታየው';

  @override
  String senderAdded(String name) {
    return 'ኪሴ አሁን $nameን ያነባል';
  }

  @override
  String supportedBanks(int n) {
    return 'የሚደገፉ ባንኮችና ዋሌቶች ($n)';
  }

  @override
  String get removeSender => 'አስወግድ';

  @override
  String get countInTotal => 'በጠቅላላ ሀብት ውስጥ ይቆጠር';

  @override
  String get countInTotalBody => 'የሌላ ሰው ሲም ወይም የማይጠቀሙበት ሂሳብ ከሆነ ያጥፉት';

  @override
  String get notCounted => 'አይቆጠርም';

  @override
  String get findBank => 'ባንክዎ አልተነበበም?';

  @override
  String get findBankBody =>
      'ላኪውን ባንክዎ ብለው ይምረጡ፤ ኪሴ ከአሁን ጀምሮ ያነበዋል፣ የቆዩትንም ጭምር።';

  @override
  String get feesTitle => 'ክፍያዎችና ተ.እ.ታ';

  @override
  String get feesWeek => 'ሳምንት';

  @override
  String get feesMonth => 'ወር';

  @override
  String get feesYear => 'ዓመት';

  @override
  String get feesPaid => 'ለክፍያ የወጣ';

  @override
  String feesCount(int n) {
    return 'በ$n ግብይቶች ላይ';
  }

  @override
  String feesUp(String pct) {
    return 'ካለፈው ጊዜ $pct% ይበልጣል';
  }

  @override
  String feesDown(String pct) {
    return 'ካለፈው ጊዜ $pct% ያነሰ';
  }

  @override
  String get feesService => 'የአገልግሎት ክፍያና ቀረጥ';

  @override
  String get feesVat => 'ተ.እ.ታ';

  @override
  String get feesNone => 'በዚህ ጊዜ ምንም ክፍያ የለም።';

  @override
  String get feesBiggest => 'ትልልቅ ክፍያዎች';

  @override
  String get previous => 'ያለፈው';

  @override
  String get feesOpen => 'ክፍያዎች በሳምንት፣ በወርና በዓመት ምን ያህል እንዳስወጡዎት ይመልከቱ';

  @override
  String get undo => 'መልስ';

  @override
  String get movedToTrash => 'ወደ መጣያ ተዛውሯል';

  @override
  String get trash => 'መጣያ';

  @override
  String get emptyTrash => 'መጣያውን ባዶ ያድርጉ';

  @override
  String get emptyTrashBody => 'እነዚህ ግብይቶች ለዘለቄታው ይጠፋሉ።';

  @override
  String get trashEmpty => 'መጣያው ባዶ ነው';

  @override
  String get trashBody =>
      'የተሰረዙ ግብይቶች እዚህ ለ30 ቀናት ይቆያሉ። አንዱን ሲመልሱ ቀሪ ሂሳብዎም አብሮ ይመለሳል።';

  @override
  String get restoreOne => 'መልስ';

  @override
  String get txRestored => 'ግብይቱ ተመልሷል';

  @override
  String daysLeft(int n) {
    return '$n ቀናት ቀርተዋል';
  }

  @override
  String trashRow(int n) {
    return '$n የተሰረዙ፣ ለ30 ቀናት ይቆያሉ';
  }

  @override
  String get packagesTitle => 'የስልክ ጥቅሎች';

  @override
  String packageEndsTitle(String name) {
    return '$name ሊያልቅ ነው';
  }

  @override
  String packageEndsAt(String time) {
    return 'ከ$time በፊት ይጠቀሙበት ወይም ያድሱት';
  }

  @override
  String packageUntil(String date) {
    return 'እስከ $date';
  }

  @override
  String packageUsed(int pct) {
    return '$pct% ተጠቅመዋል';
  }

  @override
  String packageLeft(String left) {
    return '$left ቀርቷል';
  }

  @override
  String get packagesNote => 'ከኦፕሬተርዎ መልዕክቶች የተወሰደ። ኪሴ ያነባቸዋል እንጂ ምንም አይልክም።';

  @override
  String get readPackages => 'የስልክ ጥቅሎችን አሳይ';

  @override
  String get readPackagesBody => 'የቀረ ዳታ፣ ደቂቃና መልዕክት ከ994 እና ከሳፋሪኮም መልዕክቶች';

  @override
  String get stopReadingBody =>
      'አንዱን ሲያጠፉ ኪሴ መልዕክቶቹን ማንበብ ያቆማል፣ ማሳወቂያዎችንም ጨምሮ። የተቀመጠው ግን ይቆያል።';

  @override
  String get notRead => 'አይነበብም';

  @override
  String get loanChannel => 'የብድር ማስታወሻዎች';

  @override
  String loanDueLent(String person, String amount) {
    return '$person $amount ይከፍልዎታል';
  }

  @override
  String loanDueBorrowed(String person, String amount) {
    return 'ለ$person $amount ይከፍላሉ';
  }

  @override
  String loanDueIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'በ$n ቀናት ይደርሳል',
      one: 'ነገ ይደርሳል',
    );
    return '$_temp0';
  }

  @override
  String get loanDueToday => 'ዛሬ ይደርሳል';

  @override
  String get loanOverdue => 'የመክፈያ ቀኑ አልፏል';

  @override
  String get splitBill => 'ከጓደኞች ጋር ይካፈሉ';

  @override
  String get splitBillBody => 'የእያንዳንዱ ድርሻ እንደ ዕዳ በሰዎች ገጽ ይመዘገባል';

  @override
  String get splitNames => 'ማን ተካፈለ?';

  @override
  String get splitNamesHint => 'ስሞች፣ በኮማ ይለያዩ';

  @override
  String get splitIncludeMe => 'እኔም ድርሻዬን ከፍያለሁ';

  @override
  String splitEach(String amount) {
    return 'እያንዳንዱ $amount';
  }

  @override
  String splitDone(int n, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ሰዎች እያንዳንዳቸው $amount ይከፍሉዎታል',
      one: '1 ሰው $amount ይከፍልዎታል',
    );
    return '$_temp0';
  }

  @override
  String get share => 'አጋራ';

  @override
  String get lookBack => 'ወደኋላ ይመልከቱ';

  @override
  String get wrappedOpen => 'ዓመትዎ ከኪሴ ጋር';

  @override
  String get wrappedOpenBody => 'ገንዘብዎ የት እንደሄደ፣ በጥቂት ካርዶች';

  @override
  String wrappedTitle(String year) {
    return '$year ከኪሴ ጋር';
  }

  @override
  String get wrappedEmpty => 'በዚህ ዓመት ምንም አልተመዘገበም';

  @override
  String wrappedActive(int days, int count) {
    return 'በ$days ቀናት $count ግብይቶች';
  }

  @override
  String wrappedKept(String amount) {
    return '$amount አስቀምጠዋል';
  }

  @override
  String wrappedOver(String amount) {
    return 'ከገባው $amount የበለጠ ወጥቷል';
  }

  @override
  String get wrappedTopCategory => 'ብዙ ወጪ የሆነበት';

  @override
  String get wrappedTopPerson => 'ብዙ የከፈሉት ለ';

  @override
  String get wrappedBusiestMonth => 'ብዙ ወጪ የነበረበት ወር';

  @override
  String get wrappedBiggest => 'ትልቁ ነጠላ ክፍያ';

  @override
  String get currency => 'ብር';

  @override
  String get colDate => 'ቀን';

  @override
  String get colFees => 'ክፍያዎች';

  @override
  String get colDetails => 'ዝርዝር';

  @override
  String get statementWhich => 'የትኛው ወር?';

  @override
  String get statementAll => 'ሁሉንም';

  @override
  String statementTitle(String period) {
    return 'የኪሴ መግለጫ · $period';
  }

  @override
  String statementMade(String date) {
    return 'በዚህ ስልክ የተዘጋጀ፣ $date';
  }

  @override
  String get statementNet => 'ከክፍያ በኋላ የቀረ';

  @override
  String get statementFooter =>
      'ከባንክና ከዋሌት መልዕክቶችዎ የተወሰደ። ይፋዊ የባንክ መግለጫ አይደለም።';

  @override
  String get exportPdf => 'መግለጫ (PDF)';

  @override
  String get exportPdfBody => 'አንድ ወር፣ ለማተም ወይም ለመላክ ዝግጁ';

  @override
  String get exportXlsx => 'ኤክሴል (.xlsx)';

  @override
  String get exportXlsxBody => 'አንድ ወር ወይም ሁሉንም፣ በትክክለኛ ቀንና ቁጥር';

  @override
  String get splitCategories => 'በምድቦች ይከፋፍሉ';

  @override
  String get splitCategoriesHint => 'ከአንድ በላይ ነገር ለሸፈነ ክፍያ';

  @override
  String get splitCategoriesBody =>
      'ከገንዘቡ ከፊሉን ወደ ሌላ ምድብ ያዛውሩ። የቀረው ባለበት ይቆያል።';

  @override
  String get splitRest => 'የቀረው፣ ክፍያዎችን ጨምሮ';

  @override
  String get splitAddPart => 'ክፍል ያክሉ';

  @override
  String splitUpTo(String amount) {
    return 'እስከ $amount';
  }

  @override
  String get toCheck => 'የሚታዩ';

  @override
  String get checkThese => 'እነዚህን ይመልከቱ';

  @override
  String get checkTheseHelp =>
      'Kise ስለነዚህ ሙሉ በሙሉ እርግጠኛ አልነበረም። ለማስተካከል ይክፈቱት፣ ወይም ትክክል ነው የሚለውን ይንኩ።';

  @override
  String checkTheseBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የሚታዩ ግብይቶች',
      one: '1 የሚታይ ግብይት',
    );
    return '$_temp0';
  }

  @override
  String get looksRight => 'ትክክል ነው';

  @override
  String get notSure => 'Kise ስለዚህ እርግጠኛ አልነበረም';

  @override
  String get notSureBody => 'ገንዘቡን እና ገቢ ወይም ወጪ መሆኑን ያረጋግጡ።';

  @override
  String get fixAmount => 'ገንዘቡን ያስተካክሉ';

  @override
  String openReceipt(String site) {
    return 'ደረሰኙን ይክፈቱ ($site)';
  }

  @override
  String get sharedTitle => 'ከተጋራ ጽሑፍ ያክሉ';

  @override
  String get sharedBody => 'Kise ይህን ካጋሩት ጽሑፍ አንብቧል። አረጋግጠው ያክሉት።';

  @override
  String get addIt => 'ያክሉ';

  @override
  String get sharedAdded => 'ታክሏል';

  @override
  String get sharedDuplicate => 'አስቀድሞ Kise ውስጥ አለ፣ ስለዚህ ሁለት ጊዜ አልታከለም';

  @override
  String get sharedNotRead => 'Kise በዚያ ጽሑፍ ውስጥ ገንዘብ ማንበብ አልቻለም። እዚህ ይሙሉት።';

  @override
  String get spanThisWeek => 'በዚህ ሳምንት';

  @override
  String get spanThisMonth => 'በዚህ ወር';

  @override
  String get spanLastMonth => 'ባለፈው ወር';

  @override
  String get spanThisYear => 'በዚህ ዓመት';

  @override
  String get statementImport => 'የባንክ መግለጫ ያስገቡ';

  @override
  String get statementImportShort => 'ማስገባት';

  @override
  String get statementImportBody =>
      'PDF፣ Excel ወይም CSV ከባንክዎ። Kise ውስጥ ያሉት ይዘለላሉ።';

  @override
  String get statementNothing => 'Kise በዚያ ፋይል ውስጥ ግብይቶችን ማግኘት አልቻለም';

  @override
  String get statementPdfUnsupported =>
      'ይህ ስልክ ከPDF ጽሑፍ ማንበብ አይችልም። በምትኩ Excel ወይም CSV ባንክዎን ይጠይቁ።';

  @override
  String get statementLocked => 'ይህ መግለጫ ተቆልፏል';

  @override
  String get statementLockedBody =>
      'ባንክዎ የሰጠውን የይለፍ ቃል ያስገቡ። Kise ይህን ፋይል ለማንበብ ብቻ ይጠቀምበታል።';

  @override
  String get statementWrongPassword => 'ያ የይለፍ ቃል አልከፈተውም። እንደገና ይሞክሩ።';

  @override
  String get statementPassword => 'የመግለጫው የይለፍ ቃል';

  @override
  String get statementOpen => 'ክፈት';

  @override
  String statementFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ግብይቶች ተገኝተዋል',
      one: '1 ግብይት ተገኝቷል',
    );
    return '$_temp0';
  }

  @override
  String get statementInto => 'ወደ ሂሳብ ያክሉ';

  @override
  String statementNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አዲስ',
      one: '1 አዲስ',
      zero: 'አዲስ የለም',
    );
    return '$_temp0';
  }

  @override
  String statementAlready(int count) {
    return '$count ከኤስኤምኤስዎ አስቀድመው Kise ውስጥ አሉ';
  }

  @override
  String get statementInKise => 'አስቀድሞ Kise ውስጥ አለ';

  @override
  String statementImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ያስገቡ',
      one: '1 ያስገቡ',
      zero: 'የሚገባ የለም',
    );
    return '$_temp0';
  }

  @override
  String statementAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ግብይቶች ታክለዋል',
      one: '1 ግብይት ታክሏል',
    );
    return '$_temp0';
  }

  @override
  String get kindBank => 'ባንኮች';

  @override
  String get kindMicrofinance => 'አነስተኛ የፋይናንስ ተቋማት';

  @override
  String get kindWallet => 'የሞባይል ገንዘብ';

  @override
  String get kindInsurance => 'ኢንሹራንስ';

  @override
  String get kindGovernment => 'መንግሥታዊና ሕዝባዊ ተቋማት';

  @override
  String get kindGateway => 'የክፍያ አገልግሎቶች';

  @override
  String get knownPayees => 'ሲከፍሏቸው የሚታወቁ';

  @override
  String get knownPayeesBody =>
      'ኢንሹራንሶች፣ የመንግሥት ቢሮዎችና የክፍያ አገልግሎቶች ገንዘብዎን ስለማይይዙ ሂሳብ አይሆኑም። ለእነሱ የከፈሉት ክፍያ አርማቸውን ያሳያል፣ በትክክለኛው ምድብም ይገባል።';

  @override
  String get nameFromMessages => 'ከባንክ መልዕክቶችዎ የተወሰደ';

  @override
  String nameClearToUseBank(String name) {
    return 'በዚህ ስልክ ላይ ብቻ ይታያል። ባንክዎ የሚጠራዎትን ስም ($name) ለመጠቀም ባዶ ይተዉት።';
  }

  @override
  String get backupNeedsLock =>
      'የGoogle ምትኬ በዚህ ስልክ ላይ የማያ ገጽ መቆለፊያ (ፒን፣ ፓተርን ወይም የይለፍ ቃል) ይፈልጋል። Google ምትኬውን በዚያ ይቆልፋል፣ ስለዚህ የሚያስታውሱት የይለፍ ሐረግ የለም።';

  @override
  String get setScreenLock => 'የማያ ገጽ መቆለፊያ ያዘጋጁ';

  @override
  String get bkWhereTitle => 'ምትኬዎ የት ነው';

  @override
  String get bkWhereLocal => 'በዚህ ስልክ ላይ፣ ተመስጥሮ';

  @override
  String get bkWhereGoogle => 'በGoogle መለያዎ ውስጥ';

  @override
  String get bkWhereGoogleBody =>
      'ከስልክዎ ባክአፕ ጋር (Settings › Google › Backup)፣ በቀን አንድ ጊዜ ገደማ በWi-Fi። የሚከፍተው የስክሪን መቆለፊያዎ ብቻ ነው።';

  @override
  String get bkHowTitle => 'አሁን ምትኬ ያስቀምጡ';

  @override
  String get bkHow1 => 'ከላይ «አሁን አመሳስል»ን ይንኩ። ኪሴ አዲስ የተመሰጠረ ቅጂ በዚህ ስልክ ያስቀምጣል።';

  @override
  String get bkHow2 =>
      '«የGoogle ምትኬ ቅንብሮች»ን ከዚያም «አሁን ምትኬ አስቀምጥ»ን ይንኩ። Android ወደ Google መለያዎ ይልከዋል።';

  @override
  String get bkHow3 =>
      'እዚያ ከGoogle ምትኬ ስር ያለውን ቀን ይመልከቱ፤ መጨረሻ ወደ Google የደረሰበትን ጊዜ ያሳያል።';

  @override
  String get bkNewPhoneTitle => 'በአዲስ ወይም ዳግም በተጀመረ ስልክ';

  @override
  String get bkNew1 => 'በተመሳሳይ የGoogle መለያ ይግቡና ስልኩ ሲጠይቅ የስልክ ምትኬዎን ይመልሱ።';

  @override
  String get bkNew2 => 'Google ሲጠይቅ የቀድሞ ስልክዎን የማያ ገጽ መቆለፊያ ያስገቡ።';

  @override
  String get bkNew3 => 'ኪሴን ይክፈቱ። ምትኬውን አግኝቶ ሁሉንም ይመልሳል፤ ምንም መተየብ አያስፈልግም።';

  @override
  String get bkHelpTitle => 'እንዴት';

  @override
  String get fullGuide => 'ሙሉ መመሪያ (PDF)';

  @override
  String get fullGuideBody => 'እያንዳንዱ ገጽ በምሳሌና በደረጃዎች ተብራርቷል';

  @override
  String nYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ዓመታት',
      one: '1 ዓመት',
    );
    return '$_temp0';
  }

  @override
  String get noMatches => 'የሚዛመድ ነገር የለም';

  @override
  String get noMatchesBody => 'ያነሱ ቃላት ይሞክሩ፣ ወይም ማጣሪያዎቹን ያጽዱ።';

  @override
  String get loanPayment => 'ብድር';

  @override
  String get protectStepTitle => 'መረጃዎ በዚህ ስልክ ላይ ተቆልፎ ይቀመጣል';

  @override
  String get nkLoanIn => 'የተቀበሉት ብድር';

  @override
  String get nkLoanPaid => 'የተከፈለ ብድር';

  @override
  String get nkDeposit => 'ተቀማጭ';

  @override
  String get cardNumber => 'የሂሳብ ቁጥር';

  @override
  String get cardHolder => 'የሂሳብ ባለቤት';

  @override
  String get cardBalance => 'ቀሪ ሂሳብ';

  @override
  String cardUpdated(String date) {
    return 'የተዘመነው $date';
  }

  @override
  String get cardAddNumber => 'ሙሉ ቁጥሩን ያስገቡ';

  @override
  String get cardNumberBody =>
      'የባንክ መልእክቶች የሚያሳዩት የመጨረሻ አሃዞችን ብቻ ነው። ሙሉ ቁጥሩን እዚህ ያስቀምጡ፤ ከዚህ ስልክ አይወጣም።';

  @override
  String get cardAddName => 'ስምዎን ያስገቡ';

  @override
  String get cardBank => 'የባንክ ሂሳብ';

  @override
  String get cardWallet => 'የሞባይል ዋሌት';

  @override
  String get cardCash => 'በእጅ ያለ ጥሬ ገንዘብ';

  @override
  String get cardSeeTx => 'ሁሉም ግብይቶች';

  @override
  String get a11yClear => 'ያጽዱ';

  @override
  String get a11yPrevMonth => 'ያለፈው ወር';

  @override
  String get a11yNextMonth => 'የሚቀጥለው ወር';

  @override
  String a11yIcon(String n) {
    return 'ምልክት $n';
  }

  @override
  String a11yColour(String n) {
    return 'ቀለም $n';
  }

  @override
  String a11yCard(String bank, String kind, String number, String balance) {
    return '$bank፣ $kind፣ ቁጥር $number፣ ቀሪ ሂሳብ $balance። ግብይቶቹን ይከፍታል።';
  }

  @override
  String get catMoneyIn => 'የሚገባ ገንዘብ';

  @override
  String afterLoans(String amount) {
    return 'የሰጡትንና ያለብዎትን ብድር ሲያሰሉ $amount';
  }

  @override
  String get popupHowTo =>
      'ቀጥሎ አንድሮይድ የመተግበሪያዎች ዝርዝር ይከፍታል። እዚያ ኪሴን ይንኩ፣ \"በሌሎች መተግበሪያዎች ላይ እንዲታይ ፍቀድ\" የሚለውን ያብሩ፣ ከዚያ ይመለሱ።';

  @override
  String get whoseAccount => 'የማን ሂሳብ ነው';

  @override
  String get whoseMine => 'የእኔ';

  @override
  String get whoseMineBody => 'የራስዎ ገንዘብ። በሁሉም ይቆጠራል።';

  @override
  String get whoseJoint => 'የጋራ';

  @override
  String get whoseJointBody =>
      'ከትዳር አጋርዎ ወይም ከቤተሰብ ጋር የሚጋሩት። እርስዎ ካላበሩት በድምርዎ ውስጥ አይቆጠርም።';

  @override
  String get whoseBusiness => 'የድርጅት';

  @override
  String get whoseBusinessBody => 'የኩባንያ ወይም የሱቅ ሂሳብ። ከግል ድምርዎ ውጭ ይሆናል።';

  @override
  String get whoseOther => 'የሌላ ሰው';

  @override
  String get whoseOtherBody =>
      'ለወላጅ፣ ለቡድን ወይም ለዕድር የሚይዙት ገንዘብ። ከግል ድምርዎ ውጭ ይሆናል።';

  @override
  String get apartBusiness => 'የድርጅት ሂሳብ ስለሆነ ከግል ድምርዎ ውጭ ነው';

  @override
  String get apartOther => 'የሌላ ሰው ሂሳብ ስለሆነ ከግል ድምርዎ ውጭ ነው';

  @override
  String get whoseAuto => 'ከባንኩ መልእክቶች የተወሰነ';

  @override
  String get receiptTitle => 'የደረሰኙን ዝርዝር ይጨምሩ';

  @override
  String get receiptBody =>
      'ኪሴ ይህ ደረሰኝ የሆነለትን ግብይት አግኝቷል። መልዕክቱ ያልገለጸውን ይጨምራል።';

  @override
  String get receiptAdd => 'ዝርዝሩን ጨምር';

  @override
  String get receiptYourAccount => 'የእርስዎ ሂሳብ';

  @override
  String get receiptAdded => 'የደረሰኙ ዝርዝር ተጨምሯል';

  @override
  String get receiptNothingNew => 'ይህ ግብይት በደረሰኙ ላይ ያለውን ሁሉ አስቀድሞ ይዟል';

  @override
  String get receiptNoMatch =>
      'ከዚህ ደረሰኝ ጋር የሚዛመድ ግብይት ገና የለም፤ ስለዚህ እንደ አዲስ ምዝገባ ተከፍቷል';

  @override
  String get receiptUnreadable => 'ኪሴ ይህን ደረሰኝ ማንበብ አልቻለም';

  @override
  String get done => 'ጨርሻለሁ';

  @override
  String get safetyTitle => 'ኪሴ ደህንነቱ የተጠበቀ ነው?';

  @override
  String get safetyBody => 'ኪሴ በዚህ ስልክ ላይ የሚችለውና የማይችለው';

  @override
  String get safeNet => 'ኪሴ ኢንተርኔት መጠቀም አይችልም';

  @override
  String get safeNetBody =>
      'አሁን ከአንድሮይድ ተረጋግጧል፦ ይህ መተግበሪያ የኢንተርኔት ፈቃድ የለውም። ስለዚህ መረጃዎን ለማንም፣ ለገንቢውም ጭምር፣ መላክ አይችልም።';

  @override
  String get safeNetBad => 'ይህ ቅጂ ኢንተርኔት መጠቀም ይችላል';

  @override
  String get safeNetBadBody =>
      'እውነተኛው ኪሴ የኢንተርኔት ፈቃድ በፍጹም አይጠይቅም። ይህን ያጥፉና ኪሴን ከGitHub ገጹ ያውርዱ።';

  @override
  String get safeCodes => 'የአንድ ጊዜ ኮዶች (OTP) ይታለፋሉ';

  @override
  String get safeCodesBody =>
      'OTP፣ ፒን ወይም የይለፍ ቃል የያዘ መልዕክት ሲመጣ ኪሴ አያስቀምጠውም፣ አያሳየውም፣ ባክአፕም አያደርገውም። በክፍያ መልዕክት ውስጥ ያለ ኮድም ይሸፈናል።';

  @override
  String get safePeople => 'የግል መልዕክቶች የግል ሆነው ይቆያሉ';

  @override
  String get safePeopleBody =>
      'ኪሴ የሚያስቀምጠው የባንክና የዋሌት መልዕክቶችን ብቻ ነው። ከማጭበርበር ሊያስጠነቅቅዎ አዲስ መልዕክት ሲደርስ ያየዋል፤ ከዚያ ምንም አያስቀርም።';

  @override
  String get safePin => 'ኪሴ የባንክ ፒንዎን በፍጹም አይጠይቅም';

  @override
  String get safePinBody =>
      'ወደ ባንክ ሂሳብዎ መግባትም ሆነ ገንዘብ ማንቀሳቀስ አይችልም። በኪሴ ስም ፒንዎን የሚጠይቅ ሰው አጭበርባሪ ነው።';

  @override
  String get safeStore => 'መረጃዎ በዚህ ስልክ ላይ ይቆያል';

  @override
  String get safeStoreBody =>
      'እዚህ ተመስጥሮ ይቀመጣል። ቅጂ የሚወጣው ባክአፕ ሲያደርጉ፣ ፋይል ሲያወጡ ወይም ሲያጋሩ ብቻ ነው። ባክአፕም ይመሰጠራል፤ የሚያወጧቸው PDF፣ Excel፣ CSV እና JSON ፋይሎች ግን አይመሰጠሩም።';

  @override
  String get safeNotBank => 'ኪሴ ባንክ አይደለም';

  @override
  String get safeNotBankBody =>
      'ራሱን የቻለ የሂሳብ መዝገብ ነው፤ የየትኛውም ባንክ፣ የኢትዮ ቴሌኮም ወይም የብሔራዊ ባንክ አካል አይደለም። ገንዘብ አይይዝም፤ መታወቂያም ሆነ የፋይዳ ቁጥር አይጠይቅም።';

  @override
  String get safeCheck => 'ራስዎ ያረጋግጡ';

  @override
  String get safePerms => 'የኪሴን ፈቃዶች በአንድሮይድ ላይ ይመልከቱ';

  @override
  String get safePermsBody =>
      'ይህ የአንድሮይድ የራሱ ገጽ ነው። Permissions የሚለውን ሲነኩ ኪሴ የተፈቀደለትን ያያሉ፤ መከልከልም ይችላሉ።';

  @override
  String get safeSigner => 'የዚህ ቅጂ ፊርማ';

  @override
  String get safeSignerBody =>
      'በኪሴ የGitHub ገጽ ላይ ካለው ጋር አንድ መሆን አለበት። ካልሆነ መተግበሪያው በሌላ ሰው ተቀይሯል ማለት ነው። ለመቅዳት ይንኩ።';

  @override
  String get fakePayTitle => 'የሐሰት የክፍያ መልዕክት ሊሆን ይችላል';

  @override
  String get fakePayBody =>
      'የባንክ መልዕክት ይመስላል፤ የተላከው ግን ከግለሰብ ስልክ ቁጥር ነው። ከማመንዎ በፊት የባንክ ወይም የዋሌት መተግበሪያዎን ያረጋግጡ።';

  @override
  String get payCheck => 'ይህ ክፍያ እውነተኛ ነው?';

  @override
  String get payCheckHint => 'መልዕክቶችዎ የሚያሳዩትን ይመልከቱ';

  @override
  String get payOk => 'ቀሪ ሂሳቡ ይገጥማል';

  @override
  String get payOkBody =>
      'ከዚህ በፊት ከመጣው መልዕክት ጋር ይስማማል። ጥሩ ምልክት ነው፤ ማረጋገጫ ግን አይደለም።';

  @override
  String get payOff => 'ቀሪ ሂሳቡ አይገጥምም';

  @override
  String get payOffBody =>
      'ከዚህ በፊት ከመጣው መልዕክት ጋር አይስማማም። ያልደረሰ መልዕክት ሊኖር ይችላል፤ ወይም ይህ የሐሰት ሊሆን ይችላል።';

  @override
  String get payUnknown => 'ኪሴ ማወቅ አልቻለም';

  @override
  String get payUnknownBody =>
      'በዚህም ሆነ ከዚህ በፊት በመጡት መልዕክቶች ላይ የሚነጻጸር ቀሪ ሂሳብ የለም።';

  @override
  String get payShared => 'ይህ ከባንክ SMS የመጣ አይደለም';

  @override
  String get paySharedBody =>
      'ወደ ኪሴ ከተጋራ ጽሑፍ የተጨመረ ነው። እንዲህ ያለ ጽሑፍ ማንም ሰው ሊጽፍ ይችላል።';

  @override
  String get payAdvice =>
      'ዕቃ ወይም ገንዘብ ከመስጠትዎ በፊት የራስዎን የባንክ ወይም የዋሌት መተግበሪያ ከፍተው ገንዘቡ መግባቱን ያረጋግጡ። ስክሪንሾት ወይም የተላለፈ መልዕክት ማረጋገጫ አይደለም።';

  @override
  String get linkUnknown => 'ኪሴ ይህን ድረ-ገጽ አያውቀውም';

  @override
  String linkUnknownBody(String site) {
    return '$site ኪሴ በሚያውቃቸው የባንክ ድረ-ገጾች ዝርዝር ውስጥ የለም። እዚያ ፒንዎን ወይም የይለፍ ቃልዎን በፍጹም አይጻፉ።';
  }

  @override
  String get linkOpen => 'ሆኖም ክፈት';

  @override
  String get recTitle => 'ኪሴ መዝገብዎን መክፈት አልቻለም';

  @override
  String get recBody =>
      'የሚከፍተው ቁልፍ በዚህ ስልክ ላይ የለም። ይህ ከጥገና ወይም ሲስተሙ ዳግም ከተስተካከለ በኋላ ሊያጋጥም ይችላል። ኪሴ የባንክ መልዕክቶችዎን እንደገና ማንበብ ይችላል፤ የቀረውንም ከባክአፕ መመለስ ይችላሉ።';

  @override
  String get recBodyRetry =>
      'ሲከፈት ችግር አጋጥሟል። ምንም አልተሰረዘም። እንደገና ይሞክሩ፤ ወይም መጀመሪያ ስልኩን ያስነሱ።';

  @override
  String get recRetry => 'እንደገና ሞክር';

  @override
  String get recFresh => 'እንደ አዲስ ጀምር';

  @override
  String get recConfirm =>
      'በዚህ ስልክ ላይ ያለው የማይከፈት መዝገብ ይሰረዝና ኪሴ እንደ አዲስ ይዘጋጃል። የGoogle ባክአፕ ካለ ከዝግጅቱ በኋላ ኪሴ ያቀርብልዎታል።';

  @override
  String get bkPw => 'የባክአፕ ፓስወርድ';

  @override
  String get bkPwOff => 'በፍላጎት የሚጨመር። ባክአፕዎን በማንኛውም ስልክ ለመክፈት ሁለተኛ መንገድ';

  @override
  String get bkPwOn => 'በርቷል። ለመቀየር ይንኩ';

  @override
  String get bkPwBody =>
      'የGoogle ባክአፕ ምንም ማስታወስ ሳያስፈልግ በራሱ መስራቱን ይቀጥላል። የGoogle ቅጂው ካልተመለሰ ይህ ፓስወርድ የባክአፕ ፋይልዎን ይከፍታል። ቢረሱት እዚህ በማንኛውም ጊዜ አዲስ ማውጣት ይችላሉ።';

  @override
  String get bkPwAsk => 'የባክአፕ ፓስወርዱን ወይም የመመለሻ ቁልፉን ያስገቡ።';

  @override
  String get bkPwWrong => 'ይህ ፓስወርድ ወይም የመመለሻ ቁልፍ ባክአፑን አይከፍትም።';

  @override
  String get bkKeyTitle => 'የመመለሻ ቁልፍዎ';

  @override
  String get bkKeyBody =>
      'ፓስወርዱን ቢረሱ ባክአፕዎን ይከፍታል። ይጻፉትና ከስልኩ ውጭ ያስቀምጡት። ኪሴ የሚያሳየው አንድ ጊዜ ብቻ ነው።';

  @override
  String get bkKeySaved => 'ጽፌ አስቀምጫለሁ';

  @override
  String get bkWho => 'ባክአፔን ማን ሊከፍተው ይችላል?';

  @override
  String get bkWho1 =>
      'ፋይሉ ከኪሴ ከመውጣቱ በፊት ይመሰጠራል። ያገኘው ሰው፣ Google ጭምር፣ የሚያየው የማይነበብ ነገር ብቻ ነው።';

  @override
  String get bkWho2 =>
      'እርስዎ በተመሳሳይ የGoogle መለያና በቀድሞው ስልክ የስክሪን መቆለፊያ ይከፍቱታል፤ ወይም ካዘጋጁ በባክአፕ ፓስወርዱ ወይም በመመለሻ ቁልፉ።';

  @override
  String get bkWho3 => 'እነዚህ ሁሉ ከጠፉ ማንም ሊከፍተው አይችልም፤ ገንቢውም ጭምር።';

  @override
  String get faqCodesQ => 'ኪሴ OTP፣ ፒን ወይም የግል መልዕክቶቼን ያነባል?';

  @override
  String get faqCodesA =>
      'የአንድሮይድ የመልዕክት ፈቃድ ሁሉንም መልዕክቶች ያካትታል፤ ስለዚህ ኪሴ ራሱን ይገድባል። የሚያስቀምጠው የባንክና የዋሌት መልዕክቶችን ብቻ ነው፤ የአንድ ጊዜ ኮዶችን ያልፋል፤ ፒንዎንም በፍጹም አይጠይቅም። የማጭበርበር ማስጠንቀቂያ ከበራ አዲስ መልዕክት ሲደርስ ያየዋል፤ ምንም ግን አያስቀርም። የኢንተርኔት ፈቃድ ስለሌለው ያየውን ወደ ውጭ መላክ አይችልም።';

  @override
  String get faqWhoQ => 'ኪሴ የባንኬ፣ የኢትዮ ቴሌኮም ወይም የብሔራዊ ባንክ ነው?';

  @override
  String get faqWhoA =>
      'አይደለም። ኪሴ ራሱን የቻለ፣ ኮዱ ለሁሉም ክፍት የሆነ የሂሳብ መዝገብ መተግበሪያ ነው። ገንዘብ አይይዝም፣ አያስተላልፍም፤ ከእነሱ ፈቃድም ሆነ ድጋፍ የተሰጠው አይደለም። አርማዎቻቸው የሚያሳዩት መዝገቡ ከየትኛው ባንክ እንደሆነ ብቻ ነው።';

  @override
  String get faqFakeQ => 'ኪሴ የሐሰት የክፍያ መልዕክትን መለየት ይችላል?';

  @override
  String get faqFakeA =>
      'ሊያስጠነቅቅዎ ይችላል፤ ማረጋገጥ ግን አይችልም። ከግለሰብ ቁጥር የባንክ የሚመስል መልዕክት ሲመጣ ኪሴ ያስጠነቅቃል፤ በግብይቱ ገጽ ላይ ያለው «ይህ ክፍያ እውነተኛ ነው?» ደግሞ ቀሪ ሂሳቡ መግጠሙን ያያል። ገንዘብ መግባቱን የሚያረጋግጠው የራስዎ የባንክ ወይም የዋሌት መተግበሪያ ብቻ ነው።';

  @override
  String get faqInstallQ => 'ኪሴን ስጭን አንድሮይድ ለምን ያስጠነቅቀኛል?';

  @override
  String get faqInstallA =>
      'አንድሮይድ ይህን ማስጠንቀቂያ የሚያሳየው ከPlay Store ላልመጣ መተግበሪያ ሁሉ ነው። ኪሴን ከGitHub ገጹ ብቻ ያውርዱ፤ በቴሌግራም ከተላከ ፋይል አይጫኑ። ቅጂዎን ለማረጋገጥ በቅንብሮች > ኪሴ ደህንነቱ የተጠበቀ ነው? ውስጥ ያለውን ፊርማ GitHub ላይ ካለው ጋር ያነጻጽሩ።';

  @override
  String get faqCostQ => 'ኪሴ ያስከፍላል? ዳታስ ይጠቀማል?';

  @override
  String get faqCostA =>
      'አይ። ኪሴ ነጻ ነው፤ ማስታወቂያ፣ ክፍያ ወይም ምዝገባ የለውም፤ ሙሉ በሙሉ ያለ ኢንተርኔት ይሰራል። የአንድሮይድ የGoogle ባክአፕ ጥቂት Wi-Fi ወይም ዳታ ሊጠቀም ይችላል፤ ይህንንም በስልኩ የባክአፕ ቅንብር ይቆጣጠራሉ።';

  @override
  String get faqNoSmsQ => 'የመልዕክት ፈቃድ ሳልሰጥ ኪሴን መጠቀም እችላለሁ?';

  @override
  String get faqNoSmsA =>
      'አዎ። ጥሬ ገንዘብና ክፍያዎችን በእጅ ማስገባት ወይም የባንክ ስቴትመንት ፋይል ማስገባት ይችላሉ። በቅንብሮች > ባንኮችና ዋሌቶች ውስጥ የአንድን ባንክ መልዕክት እንዳያነብ ማድረግ፣ ወይም ፈቃዱን በማንኛውም ጊዜ ከአንድሮይድ መከልከል ይችላሉ።';

  @override
  String get faqWipeQ => 'ሁሉንም መረጃ እንዴት ማጥፋት እችላለሁ?';

  @override
  String get faqWipeA =>
      'ቅንብሮች > ስለ ኪሴ > ሁሉንም መረጃ ያጥፉ የሚለው ኪሴ በዚህ ስልክ ላይ ያስቀመጠውን ሁሉ ያጠፋል። በDrive ወይም በፎልደር ያስቀመጧቸውን የባክአፕና የወጡ ፋይሎች እዚያው ራስዎ ያጥፉ። SMS መልዕክቶችዎ በስልኩ ውስጥ ይቆያሉ።';

  @override
  String get exLockTitle => 'ይህን ፋይል በፓስወርድ ይቆልፉት?';

  @override
  String get exLockBody =>
      'ያልተቆለፈ ፋይል ሌላ ሰው እጅ ከገባ በውስጡ ያለውን ክፍያ ሁሉ ማንበብ ይችላል። የተቆለፈ ፋይል ግን ኢንክሪፕት ስለሚደረግ የሚከፈተው እርስዎ በመረጡት ፓስወርድ ብቻ ነው።';

  @override
  String get exLockYes => 'በፓስወርድ ቆልፍ';

  @override
  String get exLockNo => 'ሳይቆለፍ አስቀምጥ';

  @override
  String get exPw => 'የፋይሉ ፓስወርድ';

  @override
  String get exPwBody =>
      'ኪሴ ይህን ፓስወርድ አያስቀምጥም፤ ያለ እሱም ፋይሉን ማንም ሊከፍተው አይችልም። ፋይሉን ለሌላ ሰው ከላኩ ፓስወርዱን በሌላ መንገድ፣ ለምሳሌ በስልክ ደውለው፣ ይንገሩት።';

  @override
  String get exPwZip =>
      'ፋይሉ በተቆለፈ zip ይቀመጣል። በኮምፒውተር በ7-Zip ወይም በWinRAR፣ በስልክ ደግሞ በZArchiver ይከፈታል።';

  @override
  String get exSaved => 'ፋይሉ ተቀምጧል';

  @override
  String get exFailed => 'ኪሴ ፋይሉን መቆለፍ ስላልቻለ ምንም አልተቀመጠም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String pwMinLength(int n) {
    return 'እባክዎ ቢያንስ $n ፊደላት ይጠቀሙ።';
  }

  @override
  String get pwTooEasy =>
      'በቀላሉ ሊገመት ይችላል። አራት ወይም አምስት የማይገናኙ ቃላት ይጠቀሙ፣ ወይም ኪሴ ይፍጠርልዎ።';

  @override
  String get pwEnglishOnly =>
      'ፋይሉ በሁሉም ፕሮግራም እንዲከፈት በእንግሊዝኛ ፊደላት፣ ቁጥሮችና ምልክቶች ይጻፉ።';

  @override
  String get bkNewKey => 'አዲስ የመመለሻ ቁልፍ ይፍጠሩ';

  @override
  String get bkNewKeyBody => 'የድሮውን ሌላ ሰው አይቶት ሊሆን ይችላል ብለው ካሰቡ';

  @override
  String get bkNewKeyAsk =>
      'የባክአፕ ፓስወርድዎን ያስገቡ። ከአሁን በኋላ የሚሰሩ ባክአፖች በድሮው ቁልፍ አይከፈቱም። ሌላ ሰው አስቀድሞ የያዘው ቅጂ ግን በድሮው ቁልፍ ይከፈታል፤ ስለዚህ የማይፈልጓቸውን የድሮ ባክአፕ ፋይሎች ያጥፉ።';

  @override
  String get faqLostQ => 'ስልኬ ጠፋብኝ ወይም ተሰረቀብኝ። ምን ላድርግ?';

  @override
  String get faqLostA =>
      '1. በማንኛውም ስልክ ወይም ኮምፒውተር google.com/android/find ይክፈቱና በGoogle አካውንትዎ ይግቡ። ስልኩን ከርቀት መቆለፍ ወይም በውስጡ ያለውን ማጥፋት ይችላሉ።\n2. ሲም ካርዱን እንዲዘጋ ለቴሌኮም ድርጅትዎ፣ እንዲሁም ለባንክዎና ለዋሌትዎ ያሳውቁ።\n3. በጠፋው ስልክ ላይ ያለው የኪሴ መረጃ እንደተቆለፈ ይቆያል፤ የመተግበሪያ መቆለፊያ ከበራ ኪሴ የጣት አሻራ ወይም የስልክ መቆለፊያ ይጠይቃል።\n4. በአዲሱ ስልክ በዚያው የGoogle አካውንት ይግቡ፣ ኪሴን ይጫኑና ባክአፕዎን ይመልሱ።';

  @override
  String get smsDisclosure =>
      'ኪሴ የባንክና የዋሌት መልዕክቶችዎን ለማግኘት በዚህ ስልክ ላይ ያሉትን የጽሑፍ መልዕክቶች (SMS) ያነባል፤ ከዚያም ወደ ቀሪ ሂሳብ፣ በጀትና ሪፖርት ይቀይራቸዋል። የገንዘብ ማሳወቂያና የማጭበርበር ማስጠንቀቂያ ለማሳየትም፣ ኪሴ ተዘግቶ ቢሆን እንኳ አዲስ መልዕክት ሲደርስ ያየዋል። ከስልክዎ ወደ ውጭ የሚላክ ምንም ነገር የለም።';

  @override
  String get checkUpdatesPlay => 'ኪሴን በGoogle Play ላይ ይከፍታል';

  @override
  String get privacyPolicy => 'የግላዊነት ፖሊሲ';

  @override
  String get privacyPolicyBody => 'ኪሴ ምን እንደሚያነብና የት እንደሚቀመጥ። በብራውዘርዎ ይከፈታል';

  @override
  String get smsAgree => 'ተስማምቻለሁ፣ ቀጥል';

  @override
  String get countJointBody =>
      'ሲበራ፦ ገንዘቡና ክፍያዎቹ በጠቅላላ ሀብት፣ በበጀትና በሪፖርት ውስጥ እንደ እርስዎ ይቆጠራሉ።';

  @override
  String get apartJoint => 'በማይቆጠር የጋራ ሂሳብ ላይ ስለሆነ ከግል ድምርዎ ውጭ ነው';

  @override
  String get unnamedBody => 'መልእክቶቹ የማን ሂሳብ እንደሆነ አይገልጹም። የእርስዎ ያልሆነ ካለ ይንኩ።';

  @override
  String get unnamedWhich => 'የትኛው ነው የእርስዎ ብቻ ያልሆነው?';

  @override
  String get myShare => 'የእኔ ድርሻ';

  @override
  String get myShareBody => 'ከዚህ ቀሪ ሂሳብ በጠቅላላ ሀብትዎ ውስጥ የሚቆጠረው';

  @override
  String get dropAccount => 'ያስወግዱና ማንበብ ያቁሙ';

  @override
  String get dropAccountBody => 'ለሌላው ሰው ግላዊነት ሲባል ኪሴ ይህን ሂሳብ ይረሳዋል';

  @override
  String get dropAccountAsk =>
      'ኪሴ ይህን ሂሳብና ክፍያዎቹን በሙሉ ያጠፋል፤ ከአሁን በኋላም መልዕክቶቹን ይዘላል። መልዕክቶቹ በስልክዎ ውስጥ ይቆያሉ። እንደገና ለማንበብ፦ ቅንብሮች > ሂሳቦች።';

  @override
  String get droppedTitle => 'ኪሴ የማያነባቸው ሂሳቦች';

  @override
  String get readAgain => 'እንደገና ያንብብ';

  @override
  String get exOthers => 'የእኔ ያልሆኑ ሂሳቦችም ይካተቱ';

  @override
  String whoseGreets(String name) {
    return 'መልእክቶቹ የሚጠሩት $name ብለው ነው። በድምርዎ ውስጥ አይቆጠርም።';
  }

  @override
  String get gapTitle => 'የሂሳብ ልዩነቶች';

  @override
  String get gapHelp =>
      'የባንኩ ቀሪ ሂሳብ ኪሴ ካነበባቸው መልዕክቶች በላይ ተለውጧል። የሚያዩት ቀሪ ሂሳብ አሁንም የባንኩ ነው፤ የጎደለው ግብይቱ ብቻ ነው።';

  @override
  String gapBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count የሂሳብ ልዩነቶች አሉ',
      one: '1 የሂሳብ ልዩነት አለ',
    );
    return '$_temp0';
  }

  @override
  String gapOut(String amount) {
    return '$amount ያለ መልዕክት ወጥቷል';
  }

  @override
  String gapIn(String amount) {
    return '$amount ያለ መልዕክት ገብቷል';
  }

  @override
  String gapBetween(String from, String to) {
    return 'ከ$from እስከ $to ባለው ጊዜ';
  }

  @override
  String get gapWhyCash => 'ምናልባት ከATM የወጣ ጥሬ ገንዘብ ወይም በካርድ የተከፈለ ነው።';

  @override
  String get gapWhyUnread => 'በእነዚህ ቀናት ኪሴ ያላነበበው መልዕክት አለ፤ ምናልባት እሱ ሊሆን ይችላል።';

  @override
  String gapWhyOwn(String account) {
    return 'ተመሳሳይ መጠን በ$account ሂሳብዎ ላይ ተንቀሳቅሷል።';
  }

  @override
  String gapWhyDoubled(String amount) {
    return 'ኪሴ የቆጠረው $amount የባንኩን ቀሪ ሂሳብ አልቀየረም፤ ሁለት ጊዜ ተቆጥሮ ሊሆን ይችላል።';
  }

  @override
  String gapWhyTurned(String amount) {
    return '$amount ገቢው እንደ ወጪ፣ ወይም ወጪው እንደ ገቢ ተመዝግቦ ይመስላል።';
  }

  @override
  String get gapWhyOther => 'ወደዚህ ስልክ ያልደረሰ መልዕክት ሊኖር ይችላል።';

  @override
  String get gapCash => 'ጥሬ ገንዘብ ነው';

  @override
  String get gapFee => 'የባንክ ክፍያ ነው';

  @override
  String get gapSpent => 'የከፈልኩት ነው';

  @override
  String get gapGot => 'የተቀበልኩት ነው';

  @override
  String get gapInterest => 'ወለድ ወይም ትርፍ ነው';

  @override
  String get gapOwn => 'በራሴ ሂሳቦች መካከል ነው';

  @override
  String get gapRead => 'መልዕክቱን ያሳዩኝ';

  @override
  String get gapSee => 'ይመልከቱት';

  @override
  String get gapRemove => 'ያስወግዱት';

  @override
  String get gapTurn => 'ያስተካክሉት';

  @override
  String get gapOther => 'ሌላ ነገር ነው';

  @override
  String get gapLeave => 'ይተዉት';

  @override
  String get gapAdded => 'ተጨምሯል። እውነተኛው መልዕክት በኋላ ከደረሰ ኪሴ በእሱ ይተካዋል።';

  @override
  String get gapFixed => 'ተስተካክሏል';

  @override
  String gapCharges(String amount) {
    return 'የባንክ ክፍያ የሚመስል፦ $amount';
  }

  @override
  String gapInterests(String amount) {
    return 'ወለድ ወይም ትርፍ የሚመስል፦ $amount';
  }

  @override
  String gapSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'መልዕክት ያልመጣባቸው $count አነስተኛ መጠኖች',
      one: 'መልዕክት ያልመጣበት 1 አነስተኛ መጠን',
    );
    return '$_temp0';
  }

  @override
  String get gapAddAll => 'ሁሉንም ይጨምሩ';

  @override
  String get balMatches => 'ከባንኩ ጋር ይገጥማል';

  @override
  String balMatchesOn(String date) {
    return 'በመጨረሻ የተመሳከረው፦ የ$date መልዕክት';
  }

  @override
  String balDiffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከባንኩ ጋር $count ልዩነቶች አሉ',
      one: 'ከባንኩ ጋር 1 ልዩነት አለ',
    );
    return '$_temp0';
  }

  @override
  String get balDiffersBody => 'ቀሪ ሂሳቡ የባንኩ ነው። የጎደለውን ይመልከቱ።';

  @override
  String get balStated => 'የባንኩ ቀሪ ሂሳብ';

  @override
  String balStatedOn(String date) {
    return 'ከ$date መልዕክት የተወሰደ';
  }

  @override
  String get balWorkedOut => 'ኪሴ ያሰላው ሂሳብ';

  @override
  String get balWorkedOutBody =>
      'የዚህ ተቋም መልዕክቶች ቀሪ ሂሳብ አይነግሩም። አልፎ አልፎ የባንክዎን ወይም የዋሌትዎን መተግበሪያ አይተው የሚያሳየውን ያስገቡ።';

  @override
  String get balConfirm => 'ይህን ቀሪ ሂሳብ የማመሳከሪያ ጊዜ ነው';

  @override
  String get payRefBody =>
      'የግብይት ቁጥሩ ከመልዕክቱ ቀን ጋር አይገጥምም። የቆየ ወይም የሐሰት መልዕክት ሊሆን ይችላል።';

  @override
  String get fileTitle => 'ለምን የተከፈሉ ናቸው?';

  @override
  String get fileHelp =>
      'ለአንድ ሰው ወይም ሱቅ አንድ ጊዜ ይመልሱ፤ ያለፉትንም የሚመጡትንም ኪሴ ራሱ ይመድባል።';

  @override
  String fileBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ምድብ ያልተሰጣቸው $count ክፍያዎች አሉ',
      one: 'ምድብ ያልተሰጠው 1 ክፍያ አለ',
    );
    return '$_temp0';
  }

  @override
  String fileMonthly(String amount) {
    return 'በየወሩ $amount ይከፈላል። ኪራይ ነው?';
  }

  @override
  String filePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ክፍያዎች',
      one: '1 ክፍያ',
    );
    return '$_temp0';
  }

  @override
  String get fileOther => 'ሌላ ምድብ';

  @override
  String get fileLeave => 'እንዳለ ይቆይ';

  @override
  String get fileDone => 'ሁሉም ምድብ ተሰጥቷቸዋል';

  @override
  String get fileNoName => 'ስም የሌለው ክፍያ';

  @override
  String fileAlso(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ሌሎች $count የ$name ክፍያዎችም ተመድበዋል',
      one: 'ሌላው 1 የ$name ክፍያም ተመድቧል',
      zero: 'ከአሁን በኋላ የ$name ክፍያዎች በዚህ ምድብ ይገባሉ',
    );
    return '$_temp0';
  }
}
