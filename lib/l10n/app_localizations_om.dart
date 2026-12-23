// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class LOm extends L {
  LOm([String locale = 'om']) : super(locale);

  @override
  String get appName => 'Kise';

  @override
  String get welcomeTitle => 'Sochii maallaqa keetii callisee kan hordofu';

  @override
  String get welcomeBody =>
      'Kiseen ergaa sochii herregaa baankii fi Telebirr sitti ergan dubbisee gara haftee herregaa, baajataa fi gabaasaatti jijjiira.';

  @override
  String get promiseNoInternet =>
      'Hayyama interneetii hin qabu. Kiseen waan tokkollee bakka kamittuu erguu hin danda\'u.';

  @override
  String get promiseNoAccount =>
      'Herrega banuun, galmaa\'uun ykn namni si hordofu hin jiru.';

  @override
  String get promiseEncrypted =>
      'Wanti hundi bilbila kee kana irratti qofa cufamee kuufama.';

  @override
  String get promiseBackups => 'Kuusaan appii irraa osoo hin bahin cufama.';

  @override
  String get getStarted => 'Haa jalqabnu';

  @override
  String get next => 'Itti aanu';

  @override
  String get back => 'Deebi\'i';

  @override
  String get protectTitle => 'Kiseen odeeffannoo kee akkamitti haa eegu?';

  @override
  String get modeDevice => 'Nageenya bilbilaa';

  @override
  String get modeDeviceBody =>
      'Furtichi qaama nageenyaa bilbila keessanii keessa kuufama. Quba ykn cufaa bilbilaatiin bana.';

  @override
  String get modePassphrase => 'Jecha icciitii';

  @override
  String get modePassphraseBody =>
      'Odeeffannoon kun jecha icciitii isin barreessitaniin qofa bana. Isa cimaa dha; garuu yoo irraanfattan odeeffannoon bilbila kana irra jiru ni bada.';

  @override
  String get passphrase => 'Jecha icciitii';

  @override
  String get confirmPassphrase => 'Jecha icciitii irra deebi\'i';

  @override
  String get passphraseTooShort => 'Yoo xiqqaate qubee 10 fayyadami.';

  @override
  String get passphraseMismatch => 'Jechoonni icciitii wal hin simne.';

  @override
  String get strengthWeak => 'Laafaa';

  @override
  String get strengthOk => 'Giddugaleessa';

  @override
  String get strengthStrong => 'Cimaa';

  @override
  String get useAppLock => 'Yeroo banamu quba ykn cufaa bilbilaa gaafadhu';

  @override
  String get smsTitle => 'Ergaa baankii dubbisuu';

  @override
  String get smsBody =>
      'Kiseen ergaa baankiiwwanii fi waalleetota qofa olkaa\'a, kan akka CBE, Telebirr, Awaash ykn Daashin. Koodiin yeroo tokkoo (OTP) ni darbama; ergaan namootaas gonkumaa hin olkaa\'amu.';

  @override
  String get allowSms => 'Ergaa akka dubbisu hayyami';

  @override
  String get skipSms => 'Amma miti, sochiilee harkaan nan galcha';

  @override
  String get smsDenied =>
      'Hayyamni ergaa hin kennamne. Booda Qindaa\'ina keessaa hayyamuu dandeessu.';

  @override
  String get settingUp => 'Furtichi qophaa\'aa jira…';

  @override
  String get unlock => 'Bani';

  @override
  String get unlockTitle => 'Kiseen cufamee jira';

  @override
  String get unlockReason => 'Maallaqa kee ilaaluuf bani';

  @override
  String get wrongPassphrase => 'Jechi icciitii sun sirrii miti.';

  @override
  String get home => 'Fuula duraa';

  @override
  String get activity => 'Sochii';

  @override
  String get plan => 'Karoora';

  @override
  String get reports => 'Gabaasa';

  @override
  String get settings => 'Qindaa\'ina';

  @override
  String get balanceUnknown => 'Hanga ammaatti haftee hin jiru';

  @override
  String get moneyIn => 'Kan gale';

  @override
  String get moneyOut => 'Kan ba\'e';

  @override
  String get fees => 'Kaffaltii';

  @override
  String get accounts => 'Herregoota';

  @override
  String get recent => 'Dhiyoo';

  @override
  String get seeAll => 'Hunda ilaali';

  @override
  String get noTransactions => 'Hanga ammaatti sochiin herregaa hin jiru';

  @override
  String get noTransactionsBody =>
      'Baankiin ykn Telebirr ergaa yeroo siif ergan asitti mul\'ata. Akkasumas baasii maallaqa harkaa mallattoo + tuquun dabaluu dandeessa.';

  @override
  String get upcoming => 'Kan dhufu';

  @override
  String dueOn(String date) {
    return '$date kaffalama';
  }

  @override
  String unrecognisedBanner(int count) {
    return 'Ergaa baankii $count dubbisuun hin danda\'amne';
  }

  @override
  String get search => 'Maqaa, yaadannoo ykn hanga barbaadi';

  @override
  String get filterAll => 'Hunda';

  @override
  String get filterIn => 'Kan gale';

  @override
  String get filterOut => 'Kan ba\'e';

  @override
  String get filterUncategorised => 'Ramaddii malee';

  @override
  String get today => 'Har\'a';

  @override
  String get yesterday => 'Kaleessa';

  @override
  String get addTransaction => 'Sochii dabali';

  @override
  String get amount => 'Hanga';

  @override
  String get spent => 'Kan baase';

  @override
  String get received => 'Kan argame';

  @override
  String get payee => 'Eenyuuf / Eenyu irraa';

  @override
  String get note => 'Yaadannoo';

  @override
  String get date => 'Guyyaa';

  @override
  String get category => 'Ramaddii';

  @override
  String get noCategory => 'Ramaddii hin qabu';

  @override
  String get save => 'Olkaa\'i';

  @override
  String get cancel => 'Dhiisi';

  @override
  String get delete => 'Haqi';

  @override
  String get deleteConfirm => 'Sochiin kun haa haqamu?';

  @override
  String get account => 'Herrega';

  @override
  String get reference => 'Lakkoofsa sochii';

  @override
  String get serviceCharge => 'Kaffaltii tajaajilaa';

  @override
  String get vat => 'VAT';

  @override
  String get balanceAfter => 'Haftee booda';

  @override
  String get originalMessage => 'Ergaa dhufe';

  @override
  String get excludeFromTotals =>
      'Ida\'ama fi baajata keessatti hin lakkaa\'amin';

  @override
  String get excludeHint =>
      'Herregoota kee gidduutti maallaqa yeroo socharsitu';

  @override
  String get budgets => 'Baajata ji\'aa';

  @override
  String get budgetsEmpty =>
      'Hangam akka hafe ilaaluuf ramaddii tokkoof daangaa ji\'aa kaa\'i.';

  @override
  String get addBudget => 'Baajata dabali';

  @override
  String get limit => 'Daangaa ji\'aa';

  @override
  String leftOf(String left, String limit) {
    return '$limit keessaa $left hafe';
  }

  @override
  String overBy(String amount) {
    return '${amount}n darbe';
  }

  @override
  String get goals => 'Kaayyoo qusannaa';

  @override
  String get goalsEmpty =>
      'Waan tokkoof qusachaa jirtaa? Kaayyoo dabaliitii asitti hordofi.';

  @override
  String get addGoal => 'Kaayyoo dabali';

  @override
  String get goalName => 'Maaliif qusachaa jirta?';

  @override
  String get target => 'Hanga barbaadamu';

  @override
  String get savedSoFar => 'Hanga ammaatti kan qusatame';

  @override
  String get addMoney => 'Maallaqa dabali';

  @override
  String get deadlineOptional => 'Guyyaa dhumaa (yoo barbaachise)';

  @override
  String get lastSixMonths => 'Ji\'oota 6 darban';

  @override
  String get byCategory => 'Baasii ramaddiin';

  @override
  String get feesByBank => 'Kaffaltii baankiidhaan';

  @override
  String get feesExplain =>
      'Kaffaltii tajaajilaa, gibiraa fi VAT baankiiwwanii fi waalleetonni muran.';

  @override
  String get recurring => 'Kaffaltii irra deddeebi\'u';

  @override
  String get recurringEmpty =>
      'Kaffaltiiwwan torbanitti ykn ji\'atti irra deddeebi\'an asitti mul\'atu.';

  @override
  String get everyWeek => 'torban torbaniin';

  @override
  String get everyMonth => 'ji\'a ji\'aan';

  @override
  String get nothingThisMonth => 'Ji\'a kana baasiin hin jiru';

  @override
  String get language => 'Afaan';

  @override
  String get security => 'Nageenya';

  @override
  String get appLock => 'Cufaa appii';

  @override
  String get appLockBody => 'Yeroo banamu quba ykn cufaa bilbilaa gaafadhu';

  @override
  String get hideContent =>
      'Appii dhiyoo keessatti dhoksi, suuraa iskiriinii dhorki';

  @override
  String get protection => 'Eegumsa';

  @override
  String get changePassphrase => 'Jecha icciitii jijjiiri';

  @override
  String get switchToPassphrase => 'Gara jecha icciitiitti jijjiiri';

  @override
  String get switchToDevice => 'Gara nageenya bilbilaatti jijjiiri';

  @override
  String get backup => 'Kuusaa';

  @override
  String get backupNow => 'Amma kuusi';

  @override
  String get backupNowBody =>
      'Kuusaa cufame bilbila keessan, Google Drive, Nextcloud ykn appii kuusaa kamiyyuu irratti olkaa\'aa';

  @override
  String get restore => 'Kuusaa irraa deebisi';

  @override
  String get restoreBody =>
      'Wanta Kise keessa jiru hunda kuusaa sanaan bakka buusa';

  @override
  String restoreConfirm(String date) {
    return 'Kuusaan $date haa deebi\'u? Wanti amma Kise keessa jiru hundi bakka bu\'ama.';
  }

  @override
  String get restored => 'Kuusaan deebi\'eera';

  @override
  String get backupSaved => 'Kuusaan olkaa\'ameera';

  @override
  String get backupPassphraseTitle => 'Jecha icciitii kuusaa';

  @override
  String get backupPassphraseBody =>
      'Kuusaan kun jecha icciitii kanaan cufama. Isa malee namni kamiyyuu, si dabalatee, banuu hin danda\'u. Bakka amansiisaatti barreessii kaa\'i.';

  @override
  String get generate => 'Kiseen naaf haa uumu';

  @override
  String get copied => 'Garagalfameera';

  @override
  String get autoBackup => 'Kuusaa ofumaan';

  @override
  String get autoBackupOff => 'Dhaameera';

  @override
  String autoBackupOn(int days, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Guyyoota $days hundaatti',
      one: 'Guyyaa guyyaan',
    );
    return '$_temp0 gara $folder';
  }

  @override
  String get chooseFolder => 'Folder filadhu';

  @override
  String get turnOff => 'Dhaami';

  @override
  String get daily => 'Guyyaa guyyaan';

  @override
  String get weekly => 'Torban torbaniin';

  @override
  String lastBackup(String date) {
    return 'Kuusaa dhumaa: $date';
  }

  @override
  String get notABackup => 'Faayilli kun kuusaa Kise miti.';

  @override
  String get backupDamaged =>
      'Kuusaan kun hin banamne. Herrega Google biraa irraa ta\'uu danda\'a, ykn faayilichi miidhameera.';

  @override
  String get backupNewer => 'Kuusaan kun Kise haaraadhaan hojjetame.';

  @override
  String get exportCsv => 'Akka gabatee (CSV) baasi';

  @override
  String get exportCsvBody =>
      'Hin cufamne. Namni faayila argate kamiyyuu dubbisuu danda\'a.';

  @override
  String get categories => 'Ramaddii fi seerota';

  @override
  String get rules => 'Seerota';

  @override
  String get rulesEmpty =>
      'Yeroo kaffaltii tokkoof ramaddii kennitu, maqaan namichaa asitti mul\'ata; kan hafan Kiseen akkasuma ramada.';

  @override
  String get newCategory => 'Ramaddii haaraa';

  @override
  String get name => 'Maqaa';

  @override
  String get income => 'Galii';

  @override
  String get manageAccounts => 'Herregoota';

  @override
  String get rename => 'Maqaa jijjiiri';

  @override
  String get hide => 'Dhoksi';

  @override
  String get show => 'Agarsiisi';

  @override
  String get unrecognised => 'Ergaa hin dubbifamne';

  @override
  String get unrecognisedEmpty => 'Ergaan baankii hundi dubbifameera.';

  @override
  String get unrecognisedHelp =>
      'Ergaan kun beeksisa baankii fakkaata, garuu Kiseen dubbisuu hin dandeenye. Harkaan dabaluu dandeessa.';

  @override
  String get addByHand => 'Harkaan dabali';

  @override
  String get dismiss => 'Dhiisi';

  @override
  String get teachKise => 'Kise barsiisi';

  @override
  String get teachKiseHelp =>
      'Ergaan kun maal akka jedhu filadhu. Kise amma booda ergaa akkasii haaluma kanaan dubbisa.';

  @override
  String get teachAmount => 'Lakkoofsi maallaqaa isa kami?';

  @override
  String get teachBalance => 'Lakkoofsi haftee isa kami? (yoo jiraate)';

  @override
  String get noneShown => 'Hin jiru';

  @override
  String get teachSaved => 'Olkaa\'ameera. Kise ergaa akkasii ni dubbisa.';

  @override
  String get inOutChart => 'Chaartii maallaqa ji\'aan seenee fi ba\'e';

  @override
  String get taughtFormats => 'Kan Kise barsiiftan';

  @override
  String taughtFormatsBody(int count) {
    return 'Gosa ergaa $count. Irraanfachiisuuf tuqi; daldalli duraan olkaa\'ame ni hafa.';
  }

  @override
  String get forgetTaughtTitle => 'Kan barsiiftan haa irraanfatu?';

  @override
  String get forgetTaughtBody =>
      'Kise gosa ergaa kanneen ofiin dubbisuu ni dhaabata. Daldalli duraan olkaa\'ame akkuma jirutti hafa.';

  @override
  String get forget => 'Irraanfadhu';

  @override
  String get rescan => 'Ergaa haaraa barbaadi';

  @override
  String rescanDone(int count) {
    return 'Sochii haaraa $count';
  }

  @override
  String get eraseAll => 'Odeeffannoo hunda haqi';

  @override
  String get eraseConfirm =>
      'Sochiiwwan, baajataa fi kaayyoowwan bilbila kana irra jiran hunda haquu? Kun deebi\'uu hin danda\'u. Yoo si barbaachise dura backup godhadhu.';

  @override
  String get erase => 'Haqi';

  @override
  String get about => 'Waa\'ee fi dhuunfaa';

  @override
  String get aboutBody =>
      'Kiseen sooftiweerii bilisaa fi madda banaa (GPL-3.0) ti. Hayyama interneetii, hordoffii fi beeksisa hin qabu. Odeeffannoon kee yoo ati ofii keetii hin baasin ykn hin kuusin bilbila kee keessaa hin ba\'u.';

  @override
  String get messageAccess => 'Hayyama ergaa';

  @override
  String get allowed => 'Hayyamameera';

  @override
  String get notAllowed => 'Hin hayyamamne';

  @override
  String error(String what) {
    return 'Rakkoon uumame: $what';
  }

  @override
  String get onlyThisOne => 'Kana qofa';

  @override
  String get restoreAction => 'Deebisi';

  @override
  String get copy => 'Garagalchi';

  @override
  String get writeItDown =>
      'Kana barreessiitii bakka nagaa kaa\'i. Kiseen irra deebi\'ee agarsiisuu hin danda\'u.';

  @override
  String get appLockNeedsScreenLock =>
      'Dura qindaa\'ina bilbilaa keessatti cufaa iskiriinii kaa\'i.';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Herrega $count',
      one: 'Herrega 1',
    );
    return '$_temp0';
  }

  @override
  String achievedCount(int count) {
    return '$count milkaa\'eera';
  }

  @override
  String get active => 'Hojii irra';

  @override
  String get addRecurring => 'Kaffaltii irra deddeebi\'u dabaluu';

  @override
  String get balanceOf => 'Haftee';

  @override
  String get calendar => 'Dhaha guyyaa';

  @override
  String get capExplain =>
      'Daangaa waan ji\'a tokkotti baastu hundaaf. Fuulli duraa har\'a hangam baasuu akka dandeessu agarsiisa.';

  @override
  String capSuggestionBody(String amount) {
    return 'Ji\'atti gara $amount baasta. Daangaa itti kaa\'i.';
  }

  @override
  String get capSuggestionNoData => 'Baasii ji\'aaf daangaa kaa\'i.';

  @override
  String get capSuggestionTitle => 'Baasii ji\'aa daangessi';

  @override
  String cashSaved(String amount) {
    return 'Hafteen maallaqa harkaa $amount ta\'eera';
  }

  @override
  String get checkMessages => 'Ergaa haaraa barbaadi';

  @override
  String get coinsAndOther => 'Saantima fi kan biraa';

  @override
  String get confirm => 'Mirkaneessi';

  @override
  String get confirmDetected =>
      'Kiseen kaffaltii irra deddeebi\'an argeera. Kanneen dhugaa gadii mirkaneessi.';

  @override
  String get countCash => 'Maallaqa harkaa lakkaa\'i';

  @override
  String get countCashBody =>
      'Maallaqa kiisii kee keessa jiru lakkaa\'i; Kiseen haftee maallaqa harkaa siif qabata.';

  @override
  String get createGoal => 'Kaayyoo uumi';

  @override
  String get day => 'Guyyaa';

  @override
  String detectedForYou(int count) {
    return 'Kan Kiseen argate ($count)';
  }

  @override
  String get dismissed => 'Kan dhiifame';

  @override
  String get dueToday => 'Har\'a kaffalama';

  @override
  String get dueTomorrow => 'Boru kaffalama';

  @override
  String get editGoal => 'Kaayyoo sirreessi';

  @override
  String get emergencyFund => 'Maallaqa rakkoo tasaa';

  @override
  String emergencySuggestion(String amount) {
    return 'Baasii ji\'a sadii, gara $amount, waalleetota kee keessatti.';
  }

  @override
  String get ethiopian => 'Itoophiyaa';

  @override
  String get everyYear => 'Waggaa waggaan';

  @override
  String get exportAction => 'Baasi';

  @override
  String get exportJson => 'JSON baasi';

  @override
  String get exportJsonBody => 'Hunda akka faayila dubbifamuutti, appii biraaf';

  @override
  String get exportJsonWarning =>
      'Faayilli kun hin cufamne. Namni argate kamiyyuu sochii fi ergaa hunda dubbisuu danda\'a. Garagalcha qabachuuf kuusaa cufame fayyadami.';

  @override
  String get goalBalance => 'Haftee waalleetii';

  @override
  String get goalBalanceBody =>
      'Guddinni haftee waalleetota ati filattu hordofa, fakkeenyaaf maallaqa rakkoo tasaa.';

  @override
  String get goalManual => 'Harkaan kan qusatamu';

  @override
  String get goalManualBody => 'Maallaqa ofii keetiin itti dabalta.';

  @override
  String get goalReached => 'Kaayyoon milkaa\'eera';

  @override
  String get gregorian => 'Faranjii';

  @override
  String get hideAmounts => 'Hanga dhoksi';

  @override
  String get hideAmountsBody =>
      'Hanga ija Fuula duraa irra jiru tuqxutti hangi hundi ni dhokata';

  @override
  String leftThisMonth(String amount) {
    return 'Ji\'a kana $amount hafe';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% wal fakkaata';
  }

  @override
  String get monthLabel => 'Ji\'a';

  @override
  String get monthly => 'Ji\'aan';

  @override
  String get monthlyCap => 'Daangaa ji\'aa';

  @override
  String monthsOfExpenses(String months) {
    return 'Gara baasii ji\'a $months';
  }

  @override
  String get mtd => 'ji\'a kana';

  @override
  String nDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'guyyaa $count',
      one: 'guyyaa 1',
    );
    return '$_temp0';
  }

  @override
  String nMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ji\'a $count',
      one: 'ji\'a 1',
    );
    return '$_temp0';
  }

  @override
  String nWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'torban $count',
      one: 'torban 1',
    );
    return '$_temp0';
  }

  @override
  String nearLimitCount(int count) {
    return '$count daangaatti dhiyaataniiru';
  }

  @override
  String get net => 'Qulqulluu';

  @override
  String get netWorth => 'Qabeenya waliigalaa';

  @override
  String get nextPayment => 'Kaffaltii itti aanu';

  @override
  String get noPeople => 'Hanga ammaatti namni hin jiru';

  @override
  String get noPeopleBody =>
      'Namoonni ati maallaqa itti ergitu ykn irraa argattu asitti mul\'atu.';

  @override
  String get nothingRecurring => 'Hanga ammaatti kan irra deddeebi\'u hin jiru';

  @override
  String get nothingRecurringBody =>
      'Kiraan, kaffaltiin ji\'aa fi kaffaltiiwwan idilee biroo yeroo irra deddeebi\'an asitti mul\'atu, ykn ofii keetii dabali.';

  @override
  String onTrackCount(int count) {
    return '$count karoora irra jiru';
  }

  @override
  String otherAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kan biraa (herrega $count)',
      one: 'Kan biraa (herrega 1)',
    );
    return '$_temp0';
  }

  @override
  String get people => 'Namoota';

  @override
  String get perMonth => 'Ji\'atti kan irra deddeebi\'u';

  @override
  String get recurringTab => 'Irra deddeebi\'u';

  @override
  String resetsIn(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date haaromfama · guyyaa $count keessatti',
      one: '$date haaromfama · guyyaa 1 keessatti',
    );
    return '$_temp0';
  }

  @override
  String get restoreItem => 'Deebisi';

  @override
  String runway(String span, String perDay) {
    return 'Guyyaatti $perDay yoo baasite $span si ga\'a';
  }

  @override
  String get saveCashBalance => 'Akka haftee maallaqa harkaa olkaa\'i';

  @override
  String get savingsWallets => 'Waalleetota qusannaa';

  @override
  String seenTimes(int count) {
    return 'Al $count mul\'ate';
  }

  @override
  String get sent => 'Kan ergame';

  @override
  String get showAmounts => 'Hanga agarsiisi';

  @override
  String showMore(int count) {
    return 'Hunda agarsiisi ($count dabalataa)';
  }

  @override
  String get spendingCap => 'Daangaa baasii ji\'aa';

  @override
  String get spentWithoutBudget => 'Ji\'a kana baajata malee kan ba\'e';

  @override
  String get stopTracking => 'Hordofuu dhaabi';

  @override
  String toGo(String amount) {
    return '$amount hafe';
  }

  @override
  String get todayYouCanSpend => 'Har\'a baasuu kan dandeessu';

  @override
  String get total => 'Waliigala';

  @override
  String get transactions => 'Sochiiwwan';

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sochiiwwan $count',
      one: 'Sochii 1',
    );
    return '$_temp0';
  }

  @override
  String get wallets => 'Waalleetota';

  @override
  String get week => 'Torban';

  @override
  String get yearly => 'Waggaan';

  @override
  String yourAverage(String amount) {
    return 'Giddugaleessi ji\'aa kee: $amount';
  }

  @override
  String get yourRecurring => 'Kaffaltiiwwan kee irra deddeebi\'an';

  @override
  String get googleBackup => 'Kuusaa Google';

  @override
  String get googleBackupBody =>
      'Cufamee, herrega Google kee keessatti olkaa\'ama. Bilbila haaraa irratti ni deebi\'a.';

  @override
  String get googleBackupHelp =>
      'Kiseen garagalcha jecha icciitii kanaan cufa. Android kuusaa bilbila kee waliin herrega Google kee keessatti qabata; yeroo Kise bilbila haaraa irratti feetu deebisa. Kan banu jecha icciitii kana qofa.';

  @override
  String get backupFound => 'Kuusaan argameera';

  @override
  String backupFoundBody(String date) {
    return 'Kuusaan Google kee kan $date bilbila kana irra jira. Seenaa kee hunda haa deebisuu?';
  }

  @override
  String get notNow => 'Amma miti';

  @override
  String get chooseFile => 'Faayila filadhu';

  @override
  String get alerts => 'Beeksisa sochii herregaa';

  @override
  String get alertsBody => 'Yeroo ergaan baankii dhufu natti himi';

  @override
  String get alertsDenied =>
      'Qindaa\'ina Androyidii keessatti Kiseef beeksisa hayyami';

  @override
  String get alertPublic => 'Sochii haaraa';

  @override
  String get alertChannel => 'Sochiiwwan';

  @override
  String get equbIdir => 'Iqubii fi Iddirii';

  @override
  String get addGroup => 'Garee dabali';

  @override
  String get editGroup => 'Garee sirreessi';

  @override
  String get groupsEmpty =>
      'Marsaa Iqubii fi kaffaltii Iddirii asitti hordofi.';

  @override
  String get equb => 'Iqubii';

  @override
  String get idir => 'Iddirii';

  @override
  String get eachPayment => 'Kaffaltii tokkoon tokkoon';

  @override
  String get members => 'Miseensota';

  @override
  String get firstPayment => 'Kaffaltii jalqabaa';

  @override
  String get myTurnOptional => 'Yeroon ani fudhadhu (yoo barbaachise)';

  @override
  String get roundsPaid => 'Marsaa kaffalame';

  @override
  String get paidThisRound => 'Marsaa kana kaffaleera';

  @override
  String get potReceivedLabel => 'Carraa koo fudhadheera';

  @override
  String paidSoFar(String amount) {
    return 'Hanga ammaatti $amount kaffalame';
  }

  @override
  String potOn(String amount, String date) {
    return 'Carraa $amount $date';
  }

  @override
  String nextPaymentOn(String date) {
    return 'Kaffaltii itti aanu $date';
  }

  @override
  String get loans => 'Liqii';

  @override
  String get addLoan => 'Liqii dabali';

  @override
  String get editLoan => 'Liqii sirreessi';

  @override
  String get loansEmpty =>
      'Maallaqa liqeessite ykn liqeeffatte, guyyaa deebii waliin asitti qabadhu.';

  @override
  String get iLent => 'Nan liqeesse';

  @override
  String get iBorrowed => 'Nan liqeeffadhe';

  @override
  String get personName => 'Nama';

  @override
  String owedToYou(String amount) {
    return 'Kan siif deebi\'u $amount';
  }

  @override
  String youOwe(String amount) {
    return 'Idaa si irra jiru $amount';
  }

  @override
  String get repaidSoFar => 'Hanga ammaatti kan deebi\'e';

  @override
  String get addRepayment => 'Deebii dabali';

  @override
  String get dueDateOptional => 'Guyyaa deebii (yoo barbaachise)';

  @override
  String get overdue => 'Yeroon darbeera';

  @override
  String get settled => 'Xumurameera';

  @override
  String get rollover => 'Maallaqa hin baane ji\'a itti aanutti dabarsi';

  @override
  String carriedOver(String amount) {
    return '+$amount ji\'a darbe irraa';
  }

  @override
  String savedOfIncome(String pct) {
    return '$pct% qusatte';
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
  String get monthEnd => 'Tilmaama dhuma ji\'aa';

  @override
  String get monthEndBody =>
      'Haftee har\'aa, baasii idilee hir\'isee, galii idilee hanga ammaa hin dhufin ida\'ee';

  @override
  String get feesThisYear => 'Kaffaltii bara kanaa';

  @override
  String feesYearBody(String count) {
    return 'Kaffaltii $count';
  }

  @override
  String get backupStale => 'Guyyoota 7 darban keessa kuusaan hin jiru';

  @override
  String get filters => 'Calaltuu';

  @override
  String get allAccounts => 'Herregoota hunda';

  @override
  String get minAmount => 'Yoo xiqqaate';

  @override
  String get maxAmount => 'Yoo baay\'ate';

  @override
  String get clearFilters => 'Qulqulleessi';

  @override
  String get summary => 'Cuunfaa';

  @override
  String get copyRedacted => 'Odeeffannoo dhuunfaa malee garagalchi';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hojii irra',
      one: '1 hojii irra',
      zero: 'Hanga ammaatti hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get backupWhere => 'Kuusaan eessa haa ta\'u?';

  @override
  String get backupToDrive => 'Google Drive';

  @override
  String get backupToDriveBody =>
      'Herrega Google kee fi folder Drive keessaa filadhu. Kiseen faayila cufame achitti haaromsa, appiin Drive immoo ol erga.';

  @override
  String get backupToFolder => 'Folder';

  @override
  String get backupToFolderBody =>
      'Bilbila kana, kaardii yaadannoo ykn appii kuusaa biraa irratti. Garagalcha 5 dhumaa qabata.';

  @override
  String get chooseInDrive => 'Drive keessaa filadhu';

  @override
  String get driveHint =>
      'Fuula itti aanu irratti baafata bani, Drive fi herrega kee filadhu, achiis Olkaa\'i tuqi.';

  @override
  String get alertBalance => 'Haftee';

  @override
  String get budgetChannel => 'Baajata';

  @override
  String budgetNearTitle(String name, int pct) {
    return '$name · $pct% fayyadamte';
  }

  @override
  String budgetOverTitle(String name) {
    return '$name · baajata darbe';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$limit keessaa $spent';
  }

  @override
  String spentTodayShort(String amount) {
    return 'Har\'a −$amount';
  }

  @override
  String get alertFrom => 'Irraa';

  @override
  String get alertTo => 'Gara';

  @override
  String get alertAccount => 'Herrega';

  @override
  String get alertFee => 'Kaffaltii';

  @override
  String get add => 'Dabali';

  @override
  String get accountsShort => 'Herregoota';

  @override
  String get scamTitle => 'Ergaa gowwoomsaa ta\'uu danda\'a';

  @override
  String get scamBody =>
      'Baankiin gonkumaa PIN ykn koodii kee ergaan hin gaafatu. Liinkii hin tuqin, deebiis hin kennin.';

  @override
  String get popupOpen => 'Kise bani';

  @override
  String get popupStop => 'Dhaabi';

  @override
  String get popupCard => 'Kaardii iskiriinii irratti ba\'u';

  @override
  String get popupCardBody =>
      'Yeroo maallaqni sochoo\'u kaardii Kise iskiriinii irratti';

  @override
  String get general => 'Waliigala';

  @override
  String get privacySecurity => 'Dhuunfaa fi nageenya';

  @override
  String get alertsSection => 'Beeksisaa fi ergaa';

  @override
  String get accountsAndData => 'Herregootaa fi ramaddii';

  @override
  String get aboutKise => 'Waa\'ee Kise';

  @override
  String get aboutShort => 'Dhuunfaa, interneetii malee, madda banaa';

  @override
  String versionLabel(String version) {
    return 'Gosa $version';
  }

  @override
  String get appearance => 'Bifa';

  @override
  String get themeSystem => 'Akka bilbilaa';

  @override
  String get themeLight => 'Ifaa';

  @override
  String get themeDark => 'Dukkana';

  @override
  String get stateOn => 'Ibsameera';

  @override
  String get stateOff => 'Dhaameera';

  @override
  String get exportSection => 'Baasuu';

  @override
  String get vsLastMonth => 'Baasii ji\'a darbe waliin';

  @override
  String get savedLabel => 'Qusatame';

  @override
  String get alertsStepTitle => 'Sochii maallaqaa battaluma beeki';

  @override
  String get alertsStepBody =>
      'Yeroo ergaan baankii dhufu, Kiseen beeksisaa fi kaardii iskiriinii irratti agarsiisa. Androyidiin beeksisaa fi \"Appii biroo irratti agarsiisi\" akka Kiseef hayyamtu si gaafata.';

  @override
  String get turnOn => 'Ibsi';

  @override
  String get popupAsk =>
      'Yeroo maallaqni sochoo\'u kaardiin Kise haa mul\'atu?';

  @override
  String get backupStepTitle =>
      'Garagalcha herrega Google kee keessatti qabadhu';

  @override
  String get backupStepBody =>
      'Bilbilli kun yoo bade ykn haaromfame, Kiseen hunda deebisa. Garagalchi appii irraa osoo hin bahin cufama, kuusaan bilbilaa Android ofii isaa qabata; Kiseen ofii isaa interneetii hin fayyadamu.';

  @override
  String get backupStepSamePass => 'Jecha icciitii amma filatteen cufame.';

  @override
  String get backupStepNewPass =>
      'Jecha icciitii kuusaa filadhuu barreessi. Bilbila haaraa irratti si barbaachisa.';

  @override
  String get syncNow => 'Amma gara Google kuusi';

  @override
  String get syncQueued =>
      'Garagalchi haaromfameera. Androyidiin kuusaa bilbilaa itti aanu waliin ol erga, yeroo baay\'ee halkan Wi-Fi irratti.';

  @override
  String get manageGoogleBackup => 'Herrega Google fi kuusaa bilbilaa';

  @override
  String get manageGoogleBackupBody =>
      'Herrega filadhu, ykn kuusaan bilbilaa ibsamuu isaa mirkaneessi';

  @override
  String get profile => 'Piroofaayilii';

  @override
  String get addYourName => 'Maqaa kee galchi';

  @override
  String get nameOnlyHere => 'Bilbila kana irratti qofa mul\'ata';

  @override
  String usingSince(String date) {
    return 'Kise $date irraa kaasee fayyadamaa jirta';
  }

  @override
  String get preferences => 'Filannoo';

  @override
  String get savedItems => 'Kan olkaa\'ame';

  @override
  String get backupStatus => 'Kuusaa';

  @override
  String get backupOffAll => 'Hanga ammaatti kuusaan hin jiru';

  @override
  String googleBackupOnAt(String date) {
    return 'Kuusaa Google ibsameera · $date';
  }

  @override
  String get googleBackupWaiting =>
      'Kuusaa Google ibsameera · garagalcha jalqabaa eegaa jira';

  @override
  String folderBackupAt(String date) {
    return 'Kuusaa folder · $date';
  }

  @override
  String get onThisPhoneOnly =>
      'Wanti hundi bilbila kana irra tura. Kiseen herregas tajaajilaa (server) hin qabu.';

  @override
  String get homePeriod => 'Fuulli duraa kan banu';

  @override
  String get pairTransfers => 'Sochii herregoota koo gidduu adda baasi';

  @override
  String get pairTransfersBody =>
      'Maallaqni herrega kee tokko irraa ergamee daqiiqaa 15 keessatti kan biraatti galu baasii fi galii keessatti hin lakkaa\'amu';

  @override
  String get help => 'Gargaarsa';

  @override
  String get helpBody => 'Deebii gaaffilee yeroo baay\'ee gaafataman';

  @override
  String get faq1Q => 'Hafteen koo maaliif kan baankii irraa adda ta\'e?';

  @override
  String get faq1A =>
      'Kiseen haftee ergaawwan dubbise irraa herrega. Ergaan tokko yoo dhabame ykn haqame garaagarummaan uumamuu danda\'a. Ergaawwan baankii baay\'een haftee haaraa waan qabaniif, Kiseen ergaa itti aanuun of sirreessa.';

  @override
  String get faq2Q => 'Sochiin tokko ramaddii dogoggoraa qaba';

  @override
  String get faq2A =>
      'Sochicha banii ramaddii sirrii filadhu. Kiseen sochiiwwan maqaa wal fakkaataa qaban hundaaf akka fayyadamu si gaafata.';

  @override
  String get faq3Q => 'Ergaan baankii koo hin mul\'atu';

  @override
  String get faq3A =>
      'Kiseen baankiiwwanii fi waalleetii beeku, akkasumas ergaa namni ati baankii kee jettee mallattoofte dubbisa. Qindaa\'ina > Baankii fi waalleetii seeni: ergitoonni bilbila kee irratti maallaqa ergan achitti mul\'atu. Kan kee tuqiitii baankicha ykn \'Baankii biraa\' filadhu. Ergaan isaa duraaniis ni dubbifama.';

  @override
  String get faq4Q => 'Beeksisni turee dhufa ykn gonkumaa hin dhufu';

  @override
  String get faq4A =>
      'Bilbilli tokko tokko (Tecno, Infinix, Itel, Xiaomi fi kan biroo) baatirii qusachuuf appiiwwan duubaan dhaabu. Qindaa\'ina > Beeksisa > Beeksisni akka hojjetu seenii Kiseedhaaf hayyami.';

  @override
  String get faq5Q => 'Bilbilli koo yoo bade, odeeffannoo koo akkamittan eega?';

  @override
  String get faq5A =>
      'Qindaa\'ina > Kuusaa keessatti Kuusaa Google banaa dhiisi. Sa\'aatii muraasa hundaan garagalcha cufame ofumaan kaa\'a. Garagalcha lammaffaaf, kuusaa ofumaan folder keessatti banadhu. Karaa lammaffaa yoo barbaadde, Qindaa\'ina > Kuusaa keessatti jecha icciitii kuusaa qopheessi.';

  @override
  String get faq6Q => 'Gara bilbila haaraatti akkamittan jijjiira?';

  @override
  String get faq6A =>
      'Bilbila haaraa irratti herrega Google wal fakkaatuun seeni; yeroo si gaafatu cufaa iskiriinii bilbila moofaa galchi, Android appiiwwan kee ni deebisa. Kise fe\'uun hunda ofumaan deebisa. Kun yoo hin taane, bilbila moofaa irratti \"Amma kuusi\", kan haaraa irratti Qindaa\'ina > Kuusaa > Kuusaa irraa deebisi fayyadami.';

  @override
  String get faq7Q => 'Namni biraa maallaqa koo arguu danda\'aa?';

  @override
  String get faq7A =>
      'Hin danda\'u. Kiseen hayyama interneetii fi herrega hin qabu. Odeeffannoon kee bilbila kana irratti cufamee jira. Kuusaan kee furtuu kuusaa bilbilaa Google kan jalqabaa hanga dhumaatti iccitiin eegamu keessa qofa deemuun cufama; kana kan banu cufaa iskiriinii kee qofa.';

  @override
  String get faq8Q => 'Jecha icciitii koo irraanfadheera';

  @override
  String get faq8A =>
      'Namni kamiyyuu deebisuu hin danda\'u, hojjetaan appichaas hin danda\'u. Kuusaan jecha icciitii hin fayyadamu, kanaaf bilbila haaraa irratti herrega Google fi cufaa iskiriinii keetiin deebi\'a. Kiseen banuuf jecha icciitii filattee yoo irraanfatte, odeeffannoon bilbila kanaa banamuu hin danda\'u, garuu kuusaa irraa deebisuu dandeessa.';

  @override
  String get reportProblem => 'Rakkoo ykn baankii hin jirre beeksisi';

  @override
  String get reportProblemBody =>
      'Fuula GitHub Kise browser keetiin bana. Lakkoofsa herregaa gonkumaa hin galchin.';

  @override
  String get shareToDeveloper => 'Hojjetaa appichaatti ergi';

  @override
  String get shareSubject => 'Kise: ergaa dubbisuu hin dandeenye';

  @override
  String get batteryTitle => 'Beeksisni akka hojjetu';

  @override
  String get batteryOff =>
      'Bilbilli kee Kise duubaan dhaabuu danda\'a. Tuqiitii Kiseedhaaf \"Allow\" ykn \"Don\'t optimise\" filadhu.';

  @override
  String get batteryOn => 'Kiseen duubaan hojjechuu danda\'a.';

  @override
  String get checkUpdates => 'Fooyya\'insa barbaadi';

  @override
  String get checkUpdatesBody => 'Fuula buufannaa browser keetiin bana';

  @override
  String get autoBackupNote =>
      'Ofumaan: Kuusaan bilbilaa Google cufaa iskiriinii keetiin cufa. Wanti yaadattu hin jiru; bilbila haaraa irratti herrega Google wal fakkaatuun seeniitii cufaa iskiriinii moofaa galchi.';

  @override
  String get bkAutoTitle => 'Ofumaan kuufameera';

  @override
  String get bkAutoBody =>
      'Wanti yaadattu hin jiru. Bilbila haaraa irratti herrega Google wal fakkaatuun seeniitii cufaa iskiriinii moofaa galchi; Kiseen hunda deebisa.';

  @override
  String get bkPassTitle => 'Jecha icciitii kuusaa keetiin cufameera';

  @override
  String get bkPassBody =>
      'Bilbila haaraa irratti Kise fe\'iitii jecha kana barreessi. Bakka nagaa qabu barreessii kaa\'i.';

  @override
  String get bkOffTitle => 'Hin kuufamne';

  @override
  String get bkOffBody =>
      'Bilbilli yoo bade galmeen maallaqaa akka hin badneef Kuusaa Google bani.';

  @override
  String get nkReceived => 'Kan galee';

  @override
  String get nkSent => 'Kan ergame';

  @override
  String get nkPaid => 'Kaffaltii';

  @override
  String get nkAirtime => 'Kaardii bilbilaa';

  @override
  String get nkCash => 'Maallaqa baasuu';

  @override
  String get nkRefund => 'Deebii';

  @override
  String get nkReason => 'Sababa';

  @override
  String get correctBalance => 'Haftee sirreessi';

  @override
  String get correctBalanceBody =>
      'Haftee appiin baankii ykn waalleetii keessanii amma agarsiisu galchaa. Ergaawwan haaraan achii itti fufu.';

  @override
  String balanceSet(String amount) {
    return 'Hafteen $amount ta\'eera';
  }

  @override
  String get secBanks => 'Baankii fi waalleetii';

  @override
  String secBanksSub(int n) {
    return '$n ni deeggaramu · kan keessan dabalaa';
  }

  @override
  String get secMessages => 'Ergaawwan';

  @override
  String get secAlerts => 'Beeksisa';

  @override
  String get secFiles => 'Faayilii fi baasuu';

  @override
  String get banksBody =>
      'Kiseen ergaa ergitoota kanneen irraa qofa dubbisa. Baankiin keessan yoo hin jirre, tarree armaan gadii irraa filadhaa ykn ergaa isaa dabalaa.';

  @override
  String get foundOnPhone => 'Bilbila keessan irratti kan argame';

  @override
  String get foundBody =>
      'Ergitoonni kun ergaa maallaqa birrii qabu erganiiru. Kan baankii keessanii tuqaa.';

  @override
  String get foundNone =>
      'Bilbila kana irratti ergitoonni ergaa maallaqaa biraa hin jiran.';

  @override
  String moneyMessages(int n) {
    return 'Ergaa maallaqa qabu $n';
  }

  @override
  String get whichBank => 'Kana kan ergu baankii kami?';

  @override
  String get otherBank => 'Baankii biraa';

  @override
  String get bankName => 'Maqaa baankii';

  @override
  String get yourSenders => 'Kan isin dabaltan';

  @override
  String get addSender => 'Ergaa maqaan dabalaa';

  @override
  String get senderHint => 'Maqaa ergaa, akkuma Ergaawwan irratti mul\'atu';

  @override
  String senderAdded(String name) {
    return 'Kiseen amma $name dubbisa';
  }

  @override
  String supportedBanks(int n) {
    return 'Baankii fi waalleetii deeggaraman ($n)';
  }

  @override
  String get removeSender => 'Haqi';

  @override
  String get countInTotal => 'Qabeenya waliigalaa keessatti lakkaa\'i';

  @override
  String get countInTotalBody =>
      'Sim nama biraa ykn herrega hin fayyadamne yoo ta\'e cufaa';

  @override
  String get notCounted => 'Hin lakkaa\'amu';

  @override
  String get findBank => 'Baankiin hin dubbifamne?';

  @override
  String get findBankBody =>
      'Ergaa sana baankii keessan jedhaatii filadhaa; Kiseen amma irraa kaasee ni dubbisa, kan duraanii illee.';

  @override
  String get feesTitle => 'Kaffaltii tajaajilaa fi VAT';

  @override
  String get feesWeek => 'Torbee';

  @override
  String get feesMonth => 'Ji\'a';

  @override
  String get feesYear => 'Waggaa';

  @override
  String get feesPaid => 'Kaffaltii tajaajilaaf kan bahe';

  @override
  String feesCount(int n) {
    return 'Daldala $n irratti';
  }

  @override
  String feesUp(String pct) {
    return 'Yeroo darbe caalaa %$pct';
  }

  @override
  String feesDown(String pct) {
    return 'Yeroo darbe gadi %$pct';
  }

  @override
  String get feesService => 'Kaffaltii tajaajilaa fi gibira';

  @override
  String get feesVat => 'VAT';

  @override
  String get feesNone => 'Yeroo kanatti kaffaltiin hin jiru.';

  @override
  String get feesBiggest => 'Kaffaltii guddaa';

  @override
  String get previous => 'Kan duraa';

  @override
  String get feesOpen =>
      'Kaffaltiin torbaniin, ji\'aan fi waggaan meeqa akka si baase ilaali';

  @override
  String get undo => 'Deebisi';

  @override
  String get movedToTrash => 'Gara kuusaa haqameetti ce\'eera';

  @override
  String get trash => 'Kuusaa haqame';

  @override
  String get emptyTrash => 'Kuusaa haqame qulqulleessi';

  @override
  String get emptyTrashBody => 'Daldalli kun guutummaatti badu.';

  @override
  String get trashEmpty => 'Kuusaan haqame duwwaa dha';

  @override
  String get trashBody =>
      'Daldalli haqame guyyaa 30f asitti tura. Tokko yoo deebifte, haftee herregaa kees ni deebi\'a.';

  @override
  String get restoreOne => 'Deebisi';

  @override
  String get txRestored => 'Daldalli deebi\'eera';

  @override
  String daysLeft(int n) {
    return 'Guyyaa $n hafe';
  }

  @override
  String trashRow(int n) {
    return '$n haqame, guyyaa 30 tura';
  }

  @override
  String get packagesTitle => 'Paakeejii bilbilaa';

  @override
  String packageEndsTitle(String name) {
    return '$name dhiyootti xumurama';
  }

  @override
  String packageEndsAt(String time) {
    return 'Sa\'aatii $time dura itti fayyadami ykn haaromsi';
  }

  @override
  String packageUntil(String date) {
    return 'Hanga $date';
  }

  @override
  String packageUsed(int pct) {
    return '%$pct itti fayyadamte';
  }

  @override
  String packageLeft(String left) {
    return '$left hafe';
  }

  @override
  String get packagesNote =>
      'Ergaa dhiyeessaa tajaajilaa keessanii irraa. Kise dubbisa malee homaa hin ergu.';

  @override
  String get readPackages => 'Paakeejii bilbilaa agarsiisi';

  @override
  String get readPackagesBody =>
      'Daataa, daqiiqaa fi SMS hafe, ergaa 994 fi Safaricom irraa';

  @override
  String get stopReadingBody =>
      'Tokko yoo dhaamsite, Kise ergaa isaa dubbisuu dhaabbata, beeksisa dabalatee. Kan duraan olkaa\'ame ni hafa.';

  @override
  String get notRead => 'Hin dubbifamu';

  @override
  String get loanChannel => 'Yaadachiisa liqii';

  @override
  String loanDueLent(String person, String amount) {
    return '$person $amount siif kaffaluu qaba';
  }

  @override
  String loanDueBorrowed(String person, String amount) {
    return '${person}f $amount kaffaluu qabda';
  }

  @override
  String loanDueIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guyyaa $n keessatti ga\'a',
      one: 'Boru ga\'a',
    );
    return '$_temp0';
  }

  @override
  String get loanDueToday => 'Har\'a ga\'a';

  @override
  String get loanOverdue => 'Guyyaan kaffaltii darbeera';

  @override
  String get splitBill => 'Hiriyoota waliin qoodi';

  @override
  String get splitBillBody =>
      'Qoodni tokkoon tokkoon isaa akka liqii siif kaffalamuuf Namoota keessatti galmaa\'a';

  @override
  String get splitNames => 'Eenyutu qooddate?';

  @override
  String get splitNamesHint => 'Maqaalee, koomaan addaan baasi';

  @override
  String get splitIncludeMe => 'Anis qooda koo kaffaleera';

  @override
  String splitEach(String amount) {
    return 'Tokkoon tokkoon $amount';
  }

  @override
  String splitDone(int n, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Namoonni $n tokkoon tokkoon $amount siif kaffaluu qabu',
      one: 'Namni 1 $amount siif kaffaluu qaba',
    );
    return '$_temp0';
  }

  @override
  String get share => 'Qoodi';

  @override
  String get lookBack => 'Duubatti ilaali';

  @override
  String get wrappedOpen => 'Waggaa kee Kise waliin';

  @override
  String get wrappedOpenBody =>
      'Maallaqni kee eessa akka deeme, kaardii muraasaan';

  @override
  String wrappedTitle(String year) {
    return '$year Kise waliin';
  }

  @override
  String get wrappedEmpty => 'Waggaa kana homtuu hin galmoofne';

  @override
  String wrappedActive(int days, int count) {
    return 'Guyyaa $days irratti daldala $count';
  }

  @override
  String wrappedKept(String amount) {
    return '$amount qusatte';
  }

  @override
  String wrappedOver(String amount) {
    return 'Kan gale caalaa $amount bahe';
  }

  @override
  String get wrappedTopCategory => 'Baay\'inaan kan itti baasite';

  @override
  String get wrappedTopPerson => 'Baay\'inaan kan kaffalte';

  @override
  String get wrappedBusiestMonth => 'Ji\'a baasiin itti baay\'ate';

  @override
  String get wrappedBiggest => 'Kaffaltii tokko guddaa';

  @override
  String get currency => 'Birrii';

  @override
  String get colDate => 'Guyyaa';

  @override
  String get colFees => 'Kaffaltii';

  @override
  String get colDetails => 'Bal\'ina';

  @override
  String get statementWhich => 'Ji\'a kami?';

  @override
  String get statementAll => 'Hunda';

  @override
  String statementTitle(String period) {
    return 'Ibsa Kise · $period';
  }

  @override
  String statementMade(String date) {
    return 'Bilbila kana irratti kan qophaa\'e, $date';
  }

  @override
  String get statementNet => 'Kaffaltii booda kan hafe';

  @override
  String get statementFooter =>
      'Ergaa baankii fi waalet keessanii irraa. Ibsa baankii seeraa miti.';

  @override
  String get exportPdf => 'Ibsa (PDF)';

  @override
  String get exportPdfBody => 'Ji\'a tokko, maxxansuuf ykn erguuf qophaa\'e';

  @override
  String get exportXlsx => 'Excel (.xlsx)';

  @override
  String get exportXlsxBody =>
      'Ji\'a tokko ykn hunda, guyyaa fi lakkoofsa dhugaa waliin';

  @override
  String get splitCategories => 'Ramaddiiwwan gidduutti qoodi';

  @override
  String get splitCategoriesHint => 'Kaffaltii waan tokkoo ol kaffaleef';

  @override
  String get splitCategoriesBody =>
      'Qaama maallaqaa gara ramaddii biraatti dabarsi. Kan hafe bakka isaa tura.';

  @override
  String get splitRest => 'Kan hafe, kaffaltii dabalatee';

  @override
  String get splitAddPart => 'Qaama dabali';

  @override
  String splitUpTo(String amount) {
    return 'Hanga $amount';
  }

  @override
  String get toCheck => 'Kan ilaalamu';

  @override
  String get checkThese => 'Kanneen ilaali';

  @override
  String get checkTheseHelp =>
      'Kise waa\'ee kanneenii guutummaatti mirkaneeffachuu hin dandeenye. Sirreessuuf bani, ykn Sirrii dha tuqi.';

  @override
  String checkTheseBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Daldala $count ilaalamuu qaban',
      one: 'Daldala 1 ilaalamuu qabu',
    );
    return '$_temp0';
  }

  @override
  String get looksRight => 'Sirrii dha';

  @override
  String get notSure => 'Kise waa\'ee kanaa mirkanaa\'aa hin turre';

  @override
  String get notSureBody =>
      'Maallaqaa fi galii moo baasii ta\'uu isaa mirkaneeffadhu.';

  @override
  String get fixAmount => 'Maallaqa sirreessi';

  @override
  String openReceipt(String site) {
    return 'Nagahee bani ($site)';
  }

  @override
  String get sharedTitle => 'Barreeffama qoodame irraa dabali';

  @override
  String get sharedBody =>
      'Kise kana barreeffama ati qoodde irraa dubbise. Mirkaneeffadhuu dabali.';

  @override
  String get addIt => 'Dabali';

  @override
  String get sharedAdded => 'Dabalameera';

  @override
  String get sharedDuplicate =>
      'Duraan Kise keessa jira, kanaaf si\'a lama hin dabalamne';

  @override
  String get sharedNotRead =>
      'Kise barreeffama sana keessaa maallaqa dubbisuu hin dandeenye. As guuti.';

  @override
  String get spanThisWeek => 'Torban kana';

  @override
  String get spanThisMonth => 'Ji\'a kana';

  @override
  String get spanLastMonth => 'Ji\'a darbe';

  @override
  String get spanThisYear => 'Bara kana';

  @override
  String get statementImport => 'Ibsa baankii galchi';

  @override
  String get statementImportShort => 'Galchuu';

  @override
  String get statementImportBody =>
      'PDF, Excel ykn CSV baankii kee irraa. Kanneen Kise keessa jiran ni darbamu.';

  @override
  String get statementNothing =>
      'Kise faayila sana keessatti daldala argachuu hin dandeenye';

  @override
  String get statementPdfUnsupported =>
      'Bilbilli kun PDF irraa barreeffama dubbisuu hin danda\'u. Qooda isaa Excel ykn CSV baankii kee gaafadhu.';

  @override
  String get statementLocked => 'Ibsi kun cufameera';

  @override
  String get statementLockedBody =>
      'Jecha icciitii baankiin kee kenne galchi. Kise faayila kana dubbisuuf qofa itti fayyadama.';

  @override
  String get statementWrongPassword =>
      'Jechi icciitii sun hin banne. Irra deebi\'ii yaali.';

  @override
  String get statementPassword => 'Jecha icciitii ibsaa';

  @override
  String get statementOpen => 'Bani';

  @override
  String statementFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Daldalli $count argame',
      one: 'Daldalli 1 argame',
    );
    return '$_temp0';
  }

  @override
  String get statementInto => 'Herrega irratti dabali';

  @override
  String statementNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count haaraa',
      one: '1 haaraa',
      zero: 'Waan haaraa hin jiru',
    );
    return '$_temp0';
  }

  @override
  String statementAlready(int count) {
    return '$count SMS kee irraa duraan Kise keessa jiru';
  }

  @override
  String get statementInKise => 'duraan Kise keessa jira';

  @override
  String statementImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count galchi',
      one: '1 galchi',
      zero: 'Kan galchamu hin jiru',
    );
    return '$_temp0';
  }

  @override
  String statementAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Daldalli $count dabalame',
      one: 'Daldalli 1 dabalame',
    );
    return '$_temp0';
  }

  @override
  String get kindBank => 'Baankota';

  @override
  String get kindMicrofinance => 'Maaykiroofaayinaansii';

  @override
  String get kindWallet => 'Maallaqa moobaayilaa';

  @override
  String get kindInsurance => 'Inshuraansii';

  @override
  String get kindGovernment => 'Mootummaa fi tajaajila uummataa';

  @override
  String get kindGateway => 'Tajaajila kaffaltii';

  @override
  String get knownPayees => 'Yeroo kaffaltaniif kan beekaman';

  @override
  String get knownPayeesBody =>
      'Inshuraansiin, waajjirri mootummaa fi tajaajilli kaffaltii maallaqa keessan hin qabatan, kanaaf herrega hin ta\'an. Kaffaltiin isaaniif goone mallattoo isaanii agarsiisa, ramaddii sirrii keessas seena.';

  @override
  String get nameFromMessages => 'Ergaa baankii keessanii irraa';

  @override
  String nameClearToUseBank(String name) {
    return 'Bilbila kana qofa irratti mul\'ata. Maqaa baankiin keessan isin ittiin waamu ($name) fayyadamuuf duwwaa dhiisaa.';
  }

  @override
  String get backupNeedsLock =>
      'Kuusaan Google bilbila kana irratti cufaa iskiriinii (PIN, pattern ykn jecha icciitii) barbaada. Google kuusaa sana ittiin cufa, kanaaf jecha icciitii yaadattan hin jiru.';

  @override
  String get setScreenLock => 'Cufaa iskiriinii qopheessaa';

  @override
  String get bkWhereTitle => 'Kuusaan keessan eessa jira';

  @override
  String get bkWhereLocal => 'Bilbila kana irra, kan icciitiin cufame';

  @override
  String get bkWhereGoogle => 'Herrega Google keessan keessa';

  @override
  String get bkWhereGoogleBody =>
      'Kuusaa bilbila keetii waliin (Settings › Google › Backup), guyyaatti al tokko naannoo Wi-Fi irratti. Kan banu cufaa iskiriinii kee qofa.';

  @override
  String get bkHowTitle => 'Amma kuusaa godhaa';

  @override
  String get bkHow1 =>
      'Olitti «Amma walsimsiisi» tuqaa. Kise garagalcha haaraa icciitiin cufame bilbila kana irratti kuusa.';

  @override
  String get bkHow2 =>
      '«Qindaa\'ina kuusaa Google» tuqaa, achiis «Amma kuusi». Android herrega Google keessaniitti erga.';

  @override
  String get bkHow3 =>
      'Achitti guyyaa jala kuusaa Google jiru ilaalaa: yeroo dhumaaf Google ga\'e agarsiisa.';

  @override
  String get bkNewPhoneTitle =>
      'Bilbila haaraa ykn kan irra deebi\'ame irratti';

  @override
  String get bkNew1 =>
      'Herrega Google wal fakkaatuun seenaa, yeroo bilbilli gaafatu kuusaa bilbilaa deebisaa.';

  @override
  String get bkNew2 =>
      'Yeroo Google gaafatu cufaa iskiriinii bilbila duraanii galchaa.';

  @override
  String get bkNew3 =>
      'Kise banaa. Kuusaa argatee waan hunda deebisa, homaa barreessuu hin barbaachisu.';

  @override
  String get bkHelpTitle => 'Akkamitti';

  @override
  String get fullGuide => 'Qajeelfama guutuu (PDF)';

  @override
  String get fullGuideBody =>
      'Fuulli hundi fakkeenyaa fi tarkaanfiidhaan ibsameera';

  @override
  String nYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'waggaa $count',
      one: 'waggaa 1',
    );
    return '$_temp0';
  }

  @override
  String get noMatches => 'Wanti walsimu hin jiru';

  @override
  String get noMatchesBody => 'Jechoota muraasa yaali, ykn calaltuu haqi.';

  @override
  String get loanPayment => 'Liqii';

  @override
  String get protectStepTitle =>
      'Odeeffannoon kee bilbila kana irratti cufamee eegama';

  @override
  String get nkLoanIn => 'Liqii argatte';

  @override
  String get nkLoanPaid => 'Liqii deebifame';

  @override
  String get nkDeposit => 'Kuusaa';

  @override
  String get cardNumber => 'Lakkoofsa herregaa';

  @override
  String get cardHolder => 'Abbaa herregaa';

  @override
  String get cardBalance => 'Haftee';

  @override
  String cardUpdated(String date) {
    return 'Kan haaromfame $date';
  }

  @override
  String get cardAddNumber => 'Lakkoofsa guutuu galchi';

  @override
  String get cardNumberBody =>
      'Ergaan baankii lakkoofsota dhumaa qofa agarsiisa. Lakkoofsa guutuu asitti kaa\'i; bilbila kana irraa hin bahu.';

  @override
  String get cardAddName => 'Maqaa kee galchi';

  @override
  String get cardBank => 'Herrega baankii';

  @override
  String get cardWallet => 'Waletii mobaayilaa';

  @override
  String get cardCash => 'Maallaqa harkaa';

  @override
  String get cardSeeTx => 'Daldala hunda';

  @override
  String get a11yClear => 'Haqi';

  @override
  String get a11yPrevMonth => 'Ji\'a darbe';

  @override
  String get a11yNextMonth => 'Ji\'a itti aanu';

  @override
  String a11yIcon(String n) {
    return 'Mallattoo $n';
  }

  @override
  String a11yColour(String n) {
    return 'Halluu $n';
  }

  @override
  String a11yCard(String bank, String kind, String number, String balance) {
    return '$bank, $kind, lakkoofsa $number, haftee $balance. Daldala isaa bana.';
  }

  @override
  String get catMoneyIn => 'Maallaqa galu';

  @override
  String afterLoans(String amount) {
    return 'Liqii kennitee fi liqii sirra jiru erga herreggeen booda $amount';
  }

  @override
  String get popupHowTo =>
      'Itti aansee Android tarree appilee bana. Achitti Kise tuqi, \"Appilee biroo irratti akka mul\'atu hayyami\" banii, booda deebi\'i.';

  @override
  String get whoseAccount => 'Herrega eenyuu';

  @override
  String get whoseMine => 'Kan koo';

  @override
  String get whoseMineBody => 'Maallaqa kee. Hunda keessatti lakkaa\'ama.';

  @override
  String get whoseJoint => 'Kan waloo';

  @override
  String get whoseJointBody =>
      'Hiriyaa gaa\'elaa ykn maatii waliin kan qooddattu. Yoo ati hin banne ida\'ama kee keessatti hin lakkaa\'amu.';

  @override
  String get whoseBusiness => 'Kan daldalaa';

  @override
  String get whoseBusinessBody =>
      'Herrega dhaabbataa ykn suuqii. Ida\'ama kee keessatti hin lakkaa\'amu.';

  @override
  String get whoseOther => 'Kan nama biraa';

  @override
  String get whoseOtherBody =>
      'Maallaqa warraaf, gareef ykn iddiriif eegdu. Ida\'ama kee keessatti hin lakkaa\'amu.';

  @override
  String get apartBusiness =>
      'Herrega daldalaa waan ta\'eef ida\'ama kee keessatti hin lakkaa\'amu';

  @override
  String get apartOther =>
      'Herrega nama biraa waan ta\'eef ida\'ama kee keessatti hin lakkaa\'amu';

  @override
  String get whoseAuto => 'Ergaa baankii irraa kan murtaa\'e';

  @override
  String get receiptTitle => 'Odeeffannoo nagahee dabali';

  @override
  String get receiptBody =>
      'Kiseen daddabarsa nagaheen kun kan isaa ta\'e argateera. Waan ergaan hin ibsine ni dabala.';

  @override
  String get receiptAdd => 'Dabali';

  @override
  String get receiptYourAccount => 'Herrega kee';

  @override
  String get receiptAdded => 'Odeeffannoon nagahee dabalameera';

  @override
  String get receiptNothingNew =>
      'Daddabarsi kun waan nagahee irra jiru hunda duraanuu qaba';

  @override
  String get receiptNoMatch =>
      'Daddabarsi nagahee kanaan walsimu hin jiru, kanaaf akka galmee haaraatti banameera';

  @override
  String get receiptUnreadable => 'Kiseen nagahee kana dubbisuu hin dandeenye';

  @override
  String get done => 'Xumure';

  @override
  String get safetyTitle => 'Kiseen amanamaadhaa?';

  @override
  String get safetyBody =>
      'Waan Kiseen bilbila kana irratti danda\'uu fi hin dandeenye';

  @override
  String get safeNet => 'Kiseen interneetii fayyadamuu hin danda\'u';

  @override
  String get safeNetBody =>
      'Amma Android irraa mirkanaa\'e: appiin kun hayyama interneetii hin qabu. Kanaaf odeeffannoo kee eenyuttuu, hojjetaa appichaattis, erguu hin danda\'u.';

  @override
  String get safeNetBad => 'Koppiin kun interneetii fayyadamuu danda\'a';

  @override
  String get safeNetBadBody =>
      'Kiseen dhugaa interneetii gonkumaa hin gaafatu. Koppii kana balleessiitii Kisee fuula GitHub isaa irraa buufadhu.';

  @override
  String get safeCodes => 'Koodiin yeroo tokkoo (OTP) ni darbama';

  @override
  String get safeCodesBody =>
      'Ergaan OTP, PIN ykn jecha icciitii qabu yeroo dhufu, Kiseen hin olkaa\'u, hin agarsiisu, backup hin godhu. Koodiin ergaa kaffaltii keessa jirus ni haguugama.';

  @override
  String get safePeople => 'Ergaan dhuunfaa dhuunfaadhuma ta\'ee hafa';

  @override
  String get safePeopleBody =>
      'Kiseen ergaa baankii fi waalleetii qofa olkaa\'a. Gowwoomsaa irraa si akeekkachiisuuf ergaa haaraa yeroo ga\'u ni ilaala; achii booda waan tokkollee hin qabatu.';

  @override
  String get safePin => 'Kiseen PIN baankii kee gonkumaa hin gaafatu';

  @override
  String get safePinBody =>
      'Herrega baankii kee seenuus ta\'e maallaqa sochoosuu hin danda\'u. Namni maqaa Kiseetiin PIN kee si gaafatu gowwoomsaadha.';

  @override
  String get safeStore => 'Galmeen kee bilbila kana irra tura';

  @override
  String get safeStoreBody =>
      'Asitti iccitiidhaan eegama. Koppiin kan ba\'u yeroo backup gootu, faayila baaftu ykn qooddu qofa. Backup\'nis ni iccitaa\'a; faayiloonni PDF, Excel, CSV fi JSON baaftu garuu hin iccitaa\'an.';

  @override
  String get safeNotBank => 'Kiseen baankii miti';

  @override
  String get safeNotBankBody =>
      'Galmee herregaa of danda\'eedha; qaama baankii kamiiyyuu, Ethio telecom ykn Baankii Biyyoolessaa miti. Maallaqa hin qabatu, waraqaa eenyummaa ykn lakkoofsa Faayidaa hin gaafatu.';

  @override
  String get safeCheck => 'Ofuma keetiin mirkaneessi';

  @override
  String get safePerms => 'Hayyama Kisee Android keessatti ilaali';

  @override
  String get safePermsBody =>
      'Fuula Android mataa isaati. Permissions tuqiitii waan Kiseef hayyamame ilaali ykn haqi.';

  @override
  String get safeSigner => 'Mallattoo koppii kanaa';

  @override
  String get safeSignerBody =>
      'Kan fuula GitHub Kisee irra jiruun tokko ta\'uu qaba. Yoo ta\'uu baate, namni biraa appicha jijjiireera. Waraabuuf tuqi.';

  @override
  String get fakePayTitle => 'Ergaa kaffaltii sobaa ta\'uu danda\'a';

  @override
  String get fakePayBody =>
      'Ergaa baankii fakkaata, garuu lakkoofsa nama dhuunfaa irraa dhufe. Osoo hin amanin dura appii baankii ykn waalleetii kee ilaali.';

  @override
  String get payCheck => 'Kaffaltiin kun dhugaadhaa?';

  @override
  String get payCheckHint => 'Waan ergaawwan kee agarsiisan ilaali';

  @override
  String get payOk => 'Haftee herregaa wal sima';

  @override
  String get payOkBody =>
      'Ergaa isa kana dura dhufe waliin wal sima. Mallattoo gaariidha, garuu ragaa miti.';

  @override
  String get payOff => 'Hafteen herregaa wal hin simu';

  @override
  String get payOffBody =>
      'Ergaa isa kana dura dhufe waliin wal hin simu. Ergaan hin geenye jiraachuu danda\'a, ykn kun soba ta\'uu danda\'a.';

  @override
  String get payUnknown => 'Kiseen beekuu hin dandeenye';

  @override
  String get payUnknownBody =>
      'Ergaa kana ykn kanneen isa dura keessatti hafteen wal bira qabamu hin jiru.';

  @override
  String get payShared => 'Kun SMS baankii irraa hin dhufne';

  @override
  String get paySharedBody =>
      'Barreeffama Kiseetti qoodame irraa dabalame. Barreeffama akkasii namni kamiyyuu barreessuu danda\'a.';

  @override
  String get payAdvice =>
      'Meeshaa ykn maallaqa osoo hin kennin dura appii baankii ykn waalleetii kee banuun maallaqni galuu isaa mirkaneeffadhu. Suuraan iskiriinii ykn ergaan dabarfame ragaa miti.';

  @override
  String get linkUnknown => 'Kiseen marsariitii kana hin beeku';

  @override
  String linkUnknownBody(String site) {
    return '$site tarree marsariitii baankii Kiseen beeku keessa hin jiru. Achitti PIN ykn jecha icciitii kee gonkumaa hin galchin.';
  }

  @override
  String get linkOpen => 'Haa ta\'u bani';

  @override
  String get recTitle => 'Kiseen galmee kee banuu hin dandeenye';

  @override
  String get recBody =>
      'Furtuun isa banu bilbila kana irra hin jiru. Kun suphaa ykn sirna haaromsuu booda uumamuu danda\'a. Kiseen ergaa baankii kee irra deebi\'ee dubbisuu danda\'a; kan hafe immoo backup irraa deebisuu dandeessa.';

  @override
  String get recBodyRetry =>
      'Yeroo banamu rakkoon uumame. Wanti haqame hin jiru. Irra deebi\'ii yaali, ykn dura bilbila kee dhaamsiitii kaasi.';

  @override
  String get recRetry => 'Irra deebi\'ii yaali';

  @override
  String get recFresh => 'Haaraa jalqabi';

  @override
  String get recConfirm =>
      'Galmeen bilbila kana irra jiru kan banamuu hin dandeenye ni haqama, sana booda Kiseen haaraa qophaa\'a. Backup Google yoo jiraate, qophii booda Kiseen siif dhiyeessa.';

  @override
  String get bkPw => 'Jecha icciitii backup';

  @override
  String get bkPwOff =>
      'Filannoo. Backup kee bilbila kamirrattiyyuu banuuf karaa lammaffaa';

  @override
  String get bkPwOn => 'Banaadha. Jijjiiruuf tuqi';

  @override
  String get bkPwBody =>
      'Backup Google waan yaadattu malee ofumaan hojjechuu itti fufa. Koppiin Google yoo deebi\'uu baate, jechi icciitii kun faayila backup kee bana. Yoo irraanfatte, yeroo barbaaddetti asitti haaraa baasi.';

  @override
  String get bkPwAsk => 'Jecha icciitii backup ykn furtuu deebisaa galchi.';

  @override
  String get bkPwWrong =>
      'Jechi icciitii ykn furtuun deebisaa kun backup kana hin banu.';

  @override
  String get bkKeyTitle => 'Furtuu deebisaa kee';

  @override
  String get bkKeyBody =>
      'Yoo jecha icciitii irraanfatte backup kee bana. Barreessiitii bilbila irraa adda olkaa\'i. Kiseen al tokko qofa agarsiisa.';

  @override
  String get bkKeySaved => 'Barreesseera';

  @override
  String get bkWho => 'Backup koo eenyutu banuu danda\'a?';

  @override
  String get bkWho1 =>
      'Faayilichi Kisee keessaa osoo hin ba\'in dura ni iccitaa\'a. Namni argate, Google dabalatee, waan hin dubbifamne qofa arga.';

  @override
  String get bkWho2 =>
      'Ati herrega Google wal fakkaataa fi cufaa iskiriinii bilbila kee duraaniitiin banta; ykn yoo qopheessite jecha icciitii backup ykn furtuu deebisaatiin.';

  @override
  String get bkWho3 =>
      'Yoo isaan kun hundi badan, namni kamiyyuu banuu hin danda\'u, hojjetaan appichaas.';

  @override
  String get faqCodesQ => 'Kiseen OTP, PIN ykn ergaa dhuunfaa koo ni dubbisaa?';

  @override
  String get faqCodesA =>
      'Hayyamni ergaa Android ergaa hunda hammata; kanaaf Kiseen of daangessa. Ergaa baankii fi waalleetii qofa olkaa\'a, koodii yeroo tokkoo ni darba, PIN kee gonkumaa hin gaafatu. Akeekkachiisni gowwoomsaa yoo banaa ta\'e, ergaa haaraa yeroo ga\'u ilaala, waan tokkollee garuu hin qabatu. Hayyama interneetii waan hin qabneef, waan arge alatti erguu hin danda\'u.';

  @override
  String get faqWhoQ =>
      'Kiseen kan baankii koo, Ethio telecom ykn Baankii Biyyoolessaatii?';

  @override
  String get faqWhoA =>
      'Miti. Kiseen appii of danda\'e, koodiin isaa hundaaf banaa ta\'e kan galmee kee qabuudha. Maallaqa hin qabatu, hin dabarsu; isaan irraa hayyama ykn deeggarsa hin qabu. Asxaan isaanii galmeen baankii kamii akka ta\'e qofa agarsiisa.';

  @override
  String get faqFakeQ =>
      'Kiseen ergaan kaffaltii soba ta\'uu adda baasuu danda\'aa?';

  @override
  String get faqFakeA =>
      'Si akeekkachiisuu danda\'a, mirkaneessuu garuu hin danda\'u. Lakkoofsi dhuunfaa ergaa baankii fakkaatu yeroo ergu Kiseen ni akeekkachiisa; \"Kaffaltiin kun dhugaadhaa?\" immoo hafteen wal simuu isaa ilaala. Maallaqni galuu isaa kan mirkaneessu appii baankii ykn waalleetii kee qofa.';

  @override
  String get faqInstallQ =>
      'Kisee yeroo fe\'u Android maaliif na akeekkachiisa?';

  @override
  String get faqInstallA =>
      'Android akeekkachiisa kana appii Play Store irraa hin dhufne hundaaf agarsiisa. Kisee fuula GitHub isaa qofa irraa buufadhu, faayila Telegram\'n ergame irraa miti. Koppii kee mirkaneessuuf mallattoo Qindaa\'ina > Kiseen amanamaadhaa? keessa jiru kan GitHub irra jiruun wal bira qabi.';

  @override
  String get faqCostQ => 'Kiseen ni kaffalchiisaa? Daataa ni fayyadamaa?';

  @override
  String get faqCostA =>
      'Lakki. Kiseen bilisa; beeksisa, kaffaltii ykn galmee hin qabu, guutummaatti interneetii malee hojjeta. Backup Google kan Android Wi-Fi ykn daataa xiqqoo fayyadamuu danda\'a; kana qindaa\'ina backup bilbilaa keessatti to\'atta.';

  @override
  String get faqNoSmsQ =>
      'Hayyama ergaa osoo hin kennin Kisee fayyadamuu nan danda\'aa?';

  @override
  String get faqNoSmsA =>
      'Eeyyee. Maallaqa callaa fi kaffaltii harkaan galchi, ykn faayila istaatimantii baankii galchi. Qindaa\'ina > Baankii fi waalleetii keessatti ergaa baankii tokkoo akka hin dubbifne gochuu, ykn hayyamicha yeroo barbaaddetti Android irraa haquu dandeessa.';

  @override
  String get faqWipeQ => 'Waan hunda akkamitti haqa?';

  @override
  String get faqWipeA =>
      'Qindaa\'ina > Waa\'ee Kisee > Odeeffannoo hunda haqi waan Kiseen bilbila kana irratti olkaa\'e hunda haqa. Faayila kuusaa Drive ykn galmee keessa olkeesse fi faayila baafte achitti ofii kee haqi. Ergaan SMS kee bilbila keessa tura.';

  @override
  String get exLockTitle => 'Faayila kana ni cufnaa?';

  @override
  String get exLockBody =>
      'Faayila hin cufamne namni argate kaffaltii keessa jiru hunda dubbisuu danda\'a. Faayilli cufame garuu ni iccitaa\'a; jecha icciitii ati filatte qofaan banama.';

  @override
  String get exLockYes => 'Jecha icciitiin cufi';

  @override
  String get exLockNo => 'Osoo hin cufin olkaa\'i';

  @override
  String get exPw => 'Jecha icciitii faayilaa';

  @override
  String get exPwBody =>
      'Kiseen jecha icciitii kana hin olkaa\'u; isa malee namni faayila kana banu hin jiru. Faayilicha yoo ergite, jecha icciitii karaa biraa, fakkeenyaaf bilbilaan, himi.';

  @override
  String get exPwZip =>
      'Akka zip cufameetti olkaa\'ama. Kompiitara irratti 7-Zip ykn WinRAR, bilbila irratti immoo ZArchiver\'n bani.';

  @override
  String get exSaved => 'Faayilli olkaa\'ameera';

  @override
  String get exFailed =>
      'Kiseen faayilicha cufuu hin dandeenye, kanaaf wanti olkaa\'ame hin jiru. Irra deebi\'ii yaali.';

  @override
  String pwMinLength(int n) {
    return 'Yoo xiqqaate qubee $n fayyadami.';
  }

  @override
  String get pwTooEasy =>
      'Salphaatti tilmaamama. Jechoota wal hin qabanne afur ykn shan fayyadami, ykn Kiseen siif haa uumu.';

  @override
  String get pwEnglishOnly =>
      'Faayilichi sagantaa hunda keessatti akka banamuuf qubee Ingiliffaa, lakkoofsaa fi mallattoo fayyadami.';

  @override
  String get bkNewKey => 'Furtuu deebisaa haaraa uumi';

  @override
  String get bkNewKeyBody =>
      'Yoo namni biraa isa duraa argeera jettee shakkite';

  @override
  String get bkNewKeyAsk =>
      'Jecha icciitii kuusaa kee galchi. Kuusaan kana booda hojjetamu furtuu duraatiin hin banamu. Koppiin namni biraa duraan qabu garuu ammas ni banama; kanaaf faayila kuusaa duraa kan hin barbaanne haqi.';

  @override
  String get faqLostQ =>
      'Bilbilli koo bade ykn na jalaa hatame. Maal gochuu qaba?';

  @override
  String get faqLostA =>
      '1. Bilbila ykn kompiitara kamiyyuu irratti google.com/android/find banii herrega Google keetiin seeni. Bilbilicha fagootti cufuu ykn haquu dandeessa.\n2. Siim kaardichi akka cufamu dhaabbata bilbilaa kee gaafadhu; baankii fi waalleetii keettis himi.\n3. Odeeffannoon Kisee bilbila bade irratti akka iccitaa\'etti hafa; cufaan appii yoo hojjechaa jiraate, ashaaraa qubaa ykn cufaa iskiriinii gaafata.\n4. Bilbila haaraa irratti herrega Google sanaan seeni, Kisee fe\'iitii kuusaa kee deebisi.';

  @override
  String get smsDisclosure =>
      'Kiseen ergaa baankii fi waalleetii kee argachuuf SMS bilbila kana irra jiru ni dubbisa; achiis gara haftee herregaa, baajataa fi gabaasaatti jijjiira. Beeksisa maallaqaa fi akeekkachiisa gowwoomsaa agarsiisuuf, yeroo Kiseen cufamee jirutti illee ergaa haaraa yeroo ga\'u ni ilaala. Wanti bilbila kee keessaa gara alaatti ergamu hin jiru.';

  @override
  String get checkUpdatesPlay => 'Kisee Google Play irratti bana';

  @override
  String get privacyPolicy => 'Imaammata dhuunfaa';

  @override
  String get privacyPolicyBody =>
      'Kiseen maal akka dubbisuu fi eessa akka taa\'u. Browser keetiin banama';

  @override
  String get smsAgree => 'Waliin gala, itti fufi';

  @override
  String get countJointBody =>
      'Yoo banamu: maallaqni fi kaffaltiin isaa qabeenya waliigalaa, baajataa fi gabaasa keessatti akka kan keetiitti lakkaa\'ama.';

  @override
  String get apartJoint =>
      'Herrega waloo hin lakkaa\'amne irra waan jiruuf ida\'ama kee keessatti hin lakkaa\'amu';

  @override
  String get unnamedBody =>
      'Ergaan kun herregni kan eenyuu akka ta\'e hin ibsu. Kan kee hin taane yoo jiraate tuqi.';

  @override
  String get unnamedWhich => 'Kamtu kan kee qofa miti?';

  @override
  String get myShare => 'Qooda koo';

  @override
  String get myShareBody =>
      'Hafteen kana keessaa qabeenya waliigalaa kee keessatti kan lakkaa\'amu';

  @override
  String get dropAccount => 'Balleessiitii dubbisuu dhaabi';

  @override
  String get dropAccountBody =>
      'Iccitii nama biraatiif: Kiseen herrega kana ni irraanfata';

  @override
  String get dropAccountAsk =>
      'Kiseen herrega kana fi kaffaltii isaa hunda haqa, kana booda ergaa isaa ni darba. Ergaawwan bilbila kee keessa turu. Irra deebi\'ee dubbisuuf: Qindaa\'ina > Herregoota.';

  @override
  String get droppedTitle => 'Herregoota Kiseen hin dubbifne';

  @override
  String get readAgain => 'Irra deebi\'ii dubbisi';

  @override
  String get exOthers => 'Herregoota kan koo hin taanes dabali';

  @override
  String whoseGreets(String name) {
    return 'Ergaan isaa $name jedhee waama. Ida\'ama kee keessatti hin lakkaa\'amu.';
  }

  @override
  String get gapTitle => 'Garaagarummaa haftee';

  @override
  String get gapHelp =>
      'Hafteen baankii ergaawwan Kiseen dubbise caalaa jijjiirameera. Hafteen ati argitu ammas kan baankichaati; kan hanqate galmee sochii maallaqaa qofa.';

  @override
  String gapBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Garaagarummaan haftee $count jiru',
      one: 'Garaagarummaan haftee 1 jira',
    );
    return '$_temp0';
  }

  @override
  String gapOut(String amount) {
    return '$amount ergaa malee ba\'eera';
  }

  @override
  String gapIn(String amount) {
    return '$amount ergaa malee galeera';
  }

  @override
  String gapBetween(String from, String to) {
    return '$from fi $to gidduutti';
  }

  @override
  String get gapWhyCash =>
      'Maallaqa callaa ATM irraa ba\'e ykn kaffaltii kaardii ta\'uu hin oolu.';

  @override
  String get gapWhyUnread =>
      'Guyyoota kana ergaan Kiseen dubbisuu dadhabe jira; isa ta\'uu danda\'a.';

  @override
  String gapWhyOwn(String account) {
    return 'Hammi wal fakkaatu herrega $account kee irratti socho\'eera.';
  }

  @override
  String gapWhyDoubled(String amount) {
    return '$amount Kiseen lakkaa\'e haftee baankii hin jijjiirre; yeroo lama lakkaa\'amuu danda\'a.';
  }

  @override
  String gapWhyTurned(String amount) {
    return '$amount galiin akka baasiitti, ykn baasiin akka galiitti galmaa\'e fakkaata.';
  }

  @override
  String get gapWhyOther =>
      'Ergaan bilbila kana hin geenye jiraachuu danda\'a.';

  @override
  String get gapCash => 'Maallaqa callaadha';

  @override
  String get gapFee => 'Kaffaltii baankiiti';

  @override
  String get gapSpent => 'Waan ani kaffaledha';

  @override
  String get gapGot => 'Maallaqa ani argadhedha';

  @override
  String get gapInterest => 'Dhala ykn bu\'aadha';

  @override
  String get gapOwn => 'Herrega koo gidduutti';

  @override
  String get gapRead => 'Ergicha ilaali';

  @override
  String get gapSee => 'Ilaali';

  @override
  String get gapRemove => 'Haqi';

  @override
  String get gapTurn => 'Sirreessi';

  @override
  String get gapOther => 'Waan biraati';

  @override
  String get gapLeave => 'Akkasumatti dhiisi';

  @override
  String get gapAdded =>
      'Dabalameera. Ergaan dhugaa booda yoo dhufe Kiseen isaan bakka buusa.';

  @override
  String get gapFixed => 'Sirreeffameera';

  @override
  String gapCharges(String amount) {
    return 'Kaffaltii baankii fakkaata: $amount';
  }

  @override
  String gapInterests(String amount) {
    return 'Dhala ykn bu\'aa fakkaata: $amount';
  }

  @override
  String gapSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hammoota xixiqqoo ergaan hin ibsine $count',
      one: 'Hamma xiqqaa ergaan hin ibsine 1',
    );
    return '$_temp0';
  }

  @override
  String get gapAddAll => 'Hunda dabali';

  @override
  String get balMatches => 'Baankii waliin wal sima';

  @override
  String balMatchesOn(String date) {
    return 'Dhuma irratti ergaa $date waliin wal bira qabame';
  }

  @override
  String balDiffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Baankii waliin garaagarummaa $count qaba',
      one: 'Baankii waliin garaagarummaa 1 qaba',
    );
    return '$_temp0';
  }

  @override
  String get balDiffersBody => 'Hafteen kan baankichaati. Kan hanqate ilaali.';

  @override
  String get balStated => 'Haftee baankii ofii isaa';

  @override
  String balStatedOn(String date) {
    return 'Ergaa $date irraa';
  }

  @override
  String get balWorkedOut => 'Kiseen shallagame';

  @override
  String get balWorkedOutBody =>
      'Ergaawwan kun haftee hin ibsan. Darbee darbee appii baankii ykn waalleetii keetii ilaaliitii waan inni agarsiisu galchi.';

  @override
  String get balConfirm => 'Haftee kana mirkaneessuun yeroon isaa ga\'eera';

  @override
  String get payRefBody =>
      'Lakkoofsi galmee kaffaltichaa guyyaa ergaa kanaa waliin wal hin simu. Ergaa duraanii ykn soba ta\'uu danda\'a.';

  @override
  String get fileTitle => 'Kun maaliif kaffalaman?';

  @override
  String get fileHelp =>
      'Nama ykn suuqii tokkoof al tokko deebisi; kan darbes kan dhufus Kiseen ofumaan ramada.';

  @override
  String fileBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaffaltiiwwan ramaddii hin qabne $count jiru',
      one: 'Kaffaltiin ramaddii hin qabne 1 jira',
    );
    return '$_temp0';
  }

  @override
  String fileMonthly(String amount) {
    return 'Ji\'a ji\'aan $amount. Kiraa dhaa?';
  }

  @override
  String filePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaffaltiiwwan $count',
      one: 'Kaffaltii 1',
    );
    return '$_temp0';
  }

  @override
  String get fileOther => 'Kan biraa';

  @override
  String get fileLeave => 'Akkuma jirutti dhiisi';

  @override
  String get fileDone => 'Hundi ramaddii qaba';

  @override
  String get fileNoName => 'Kaffaltii maqaa hin qabne';

  @override
  String fileAlso(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaffaltiiwwan $name $count kan biroos ramadamaniiru',
      one: 'Kaffaltiin $name 1 kan biraas ramadameera',
      zero: 'Kana booda kaffaltiin $name akkasitti ramadama',
    );
    return '$_temp0';
  }
}
