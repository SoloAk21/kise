// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class LSo extends L {
  LSo([String locale = 'so']) : super(locale);

  @override
  String get appName => 'Kise';

  @override
  String get welcomeTitle => 'La-socodka dakhliga iyo kharashkaaga si aamusan';

  @override
  String get welcomeBody =>
      'Kise wuxuu akhriyaa fariimaha dhaqdhaqaaqa lacagta ee bangigaaga iyo Telebirr kuu soo diraan, wuxuuna kuu beddelaa haraa, miisaaniyad iyo warbixinno cad.';

  @override
  String get promiseNoInternet =>
      'Ma laha ogolaansho internet. Kise meelna waxba uma diri karo.';

  @override
  String get promiseNoAccount =>
      'Akoon furasho, isdiiwaangelin iyo raad-raac midna uma baahna.';

  @override
  String get promiseEncrypted =>
      'Wax walba waxay ku kaydsan yihiin taleefankan iyagoo qufulan.';

  @override
  String get promiseBackups =>
      'Kaydadka waa la qufulaa ka hor inta aysan app-ka ka bixin.';

  @override
  String get getStarted => 'Bilow';

  @override
  String get next => 'Xiga';

  @override
  String get back => 'Dib u noqo';

  @override
  String get protectTitle => 'Kise sidee buu u ilaaliyaa xogtaada?';

  @override
  String get modeDevice => 'Amniga taleefanka';

  @override
  String get modeDeviceBody =>
      'Furaha waxaa haya qaybta amniga ee taleefankaaga. Waxaa lagu furaa faraha ama quful-shaashadda.';

  @override
  String get modePassphrase => 'Erey sir ah';

  @override
  String get modePassphraseBody =>
      'Xogta waxaa lagu furi karaa oo keliya ereyga sirta ah ee aad qorto. Waa tan ugu adag, laakiin haddii aad illowdo xogta taleefankan way lumaysaa.';

  @override
  String get passphrase => 'Erey sir ah';

  @override
  String get confirmPassphrase => 'Ku celi ereyga sirta ah';

  @override
  String get passphraseTooShort => 'Isticmaal ugu yaraan 10 xaraf.';

  @override
  String get passphraseMismatch => 'Ereyada sirta ahi isma laha.';

  @override
  String get strengthWeak => 'Daciif';

  @override
  String get strengthOk => 'Dhexdhexaad';

  @override
  String get strengthStrong => 'Adag';

  @override
  String get useAppLock => 'Marka la furayo weydii faraha ama quful-shaashadda';

  @override
  String get smsTitle => 'Akhri fariimaha bangiga';

  @override
  String get smsBody =>
      'Kise wuxuu kaydiyaa oo keliya fariimaha bangiyada iyo boorsooyinka, sida CBE, Telebirr, Awash ama Dashen. Koodhadhka hal mar (OTP) waa laga boodaa, fariimaha dadkana marnaba lama kaydiyo.';

  @override
  String get allowSms => 'U ogolow inuu akhriyo fariimaha';

  @override
  String get skipSms => 'Hadda maya, anigaa gacanta ku gelinaya';

  @override
  String get smsDenied =>
      'Ogolaanshaha fariimaha lama bixin. Hadhow waxaad ka ogolaan kartaa Dejinta.';

  @override
  String get settingUp => 'Furaha waa la diyaarinayaa…';

  @override
  String get unlock => 'Fur';

  @override
  String get unlockTitle => 'Kise waa xiran yahay';

  @override
  String get unlockReason => 'Fur si aad lacagtaada u aragto';

  @override
  String get wrongPassphrase => 'Ereyga sirta ah ma saxna.';

  @override
  String get home => 'Hoyga';

  @override
  String get activity => 'Dhaqdhaqaaq';

  @override
  String get plan => 'Qorshe';

  @override
  String get reports => 'Warbixin';

  @override
  String get settings => 'Dejinta';

  @override
  String get balanceUnknown => 'Weli haraa ma jiro';

  @override
  String get moneyIn => 'Soo galay';

  @override
  String get moneyOut => 'Ka baxay';

  @override
  String get fees => 'Khidmado';

  @override
  String get accounts => 'Akoonno';

  @override
  String get recent => 'Dhowaan';

  @override
  String get seeAll => 'Dhammaan arag';

  @override
  String get noTransactions => 'Weli dhaqdhaqaaq ma jiro';

  @override
  String get noTransactionsBody =>
      'Marka bangigaaga ama Telebirr fariin kuu soo diraan halkan ayay ka muuqanayaan. Sidoo kale kharashka lacagta caddaanka ah waxaad ku dari kartaa badhanka +.';

  @override
  String get upcoming => 'Soo socda';

  @override
  String dueOn(String date) {
    return 'La bixinayaa $date';
  }

  @override
  String unrecognisedBanner(int count) {
    return '$count fariimaha bangiga ah lama fahmin';
  }

  @override
  String get search => 'Raadi magac, qoraal ama qadar';

  @override
  String get filterAll => 'Dhammaan';

  @override
  String get filterIn => 'Soo galay';

  @override
  String get filterOut => 'Ka baxay';

  @override
  String get filterUncategorised => 'Qayb la\'aan';

  @override
  String get today => 'Maanta';

  @override
  String get yesterday => 'Shalay';

  @override
  String get addTransaction => 'Ku dar dhaqdhaqaaq';

  @override
  String get amount => 'Qadar';

  @override
  String get spent => 'La kharash gareeyay';

  @override
  String get received => 'La helay';

  @override
  String get payee => 'Yaa loo bixiyay / yaa laga helay';

  @override
  String get note => 'Qoraal';

  @override
  String get date => 'Taariikh';

  @override
  String get category => 'Qayb';

  @override
  String get noCategory => 'Qayb la\'aan';

  @override
  String get save => 'Kaydi';

  @override
  String get cancel => 'Jooji';

  @override
  String get delete => 'Tirtir';

  @override
  String get deleteConfirm => 'Dhaqdhaqaaqan ma la tirtiraa?';

  @override
  String get account => 'Akoon';

  @override
  String get reference => 'Lambarka dhaqdhaqaaqa';

  @override
  String get serviceCharge => 'Khidmadda adeegga';

  @override
  String get vat => 'VAT';

  @override
  String get balanceAfter => 'Haraaga kadib';

  @override
  String get originalMessage => 'Fariintii timid';

  @override
  String get excludeFromTotals => 'Ha lagu xisaabin wadarta iyo miisaaniyadda';

  @override
  String get excludeHint => 'Marka lacag aad dhex dhigto akoonnadaada';

  @override
  String get budgets => 'Miisaaniyadda bisha';

  @override
  String get budgetsEmpty =>
      'Qayb u dhig xad bille ah si aad u aragto inta hartay.';

  @override
  String get addBudget => 'Ku dar miisaaniyad';

  @override
  String get limit => 'Xadka bisha';

  @override
  String leftOf(String left, String limit) {
    return '$left ayaa ka hartay $limit';
  }

  @override
  String overBy(String amount) {
    return 'Waa la dhaafay $amount';
  }

  @override
  String get goals => 'Yoolalka kaydka';

  @override
  String get goalsEmpty =>
      'Wax ma u kaydsanaysaa? Ku dar yool oo halkan kala soco.';

  @override
  String get addGoal => 'Ku dar yool';

  @override
  String get goalName => 'Maxaad u kaydsanaysaa?';

  @override
  String get target => 'Qadarka la rabo';

  @override
  String get savedSoFar => 'Inta hadda la kaydiyay';

  @override
  String get addMoney => 'Ku dar lacag';

  @override
  String get deadlineOptional => 'Taariikhda ugu dambeysa (ikhtiyaari)';

  @override
  String get lastSixMonths => '6dii bilood ee la soo dhaafay';

  @override
  String get byCategory => 'Kharashka qayb ahaan';

  @override
  String get feesByBank => 'Khidmadaha bangi ahaan';

  @override
  String get feesExplain =>
      'Khidmadaha adeegga, canshuuraha iyo VAT-ka ay goosteen bangiyada iyo boorsooyinku.';

  @override
  String get recurring => 'Lacag-bixinno soo noqnoqda';

  @override
  String get recurringEmpty =>
      'Lacag-bixinnada toddobaad ama bil kasta soo noqnoqda halkan ayay ka muuqdaan.';

  @override
  String get everyWeek => 'toddobaad kasta';

  @override
  String get everyMonth => 'bil kasta';

  @override
  String get nothingThisMonth => 'Bishan wax kharash ah ma jiro';

  @override
  String get language => 'Luqad';

  @override
  String get security => 'Amni';

  @override
  String get appLock => 'Quful app';

  @override
  String get appLockBody =>
      'Marka la furayo weydii faraha ama quful-shaashadda';

  @override
  String get hideContent =>
      'Ku qari app-yada dhowaan la isticmaalay, xannib sawir-shaashadeed';

  @override
  String get protection => 'Ilaalin';

  @override
  String get changePassphrase => 'Beddel ereyga sirta ah';

  @override
  String get switchToPassphrase => 'U beddel erey sir ah';

  @override
  String get switchToDevice => 'U beddel amniga taleefanka';

  @override
  String get backup => 'Kayd';

  @override
  String get backupNow => 'Hadda kaydi';

  @override
  String get backupNowBody =>
      'Kayd qufulan ku kaydi taleefankaaga, Google Drive ama app kasta oo kaydin ah';

  @override
  String get restore => 'Kayd ka soo celi';

  @override
  String get restoreBody => 'Wax walba oo Kise ku jira waxaa beddelaya kaydka';

  @override
  String restoreConfirm(String date) {
    return 'Ma la soo celiyaa kaydka $date? Wax walba oo hadda Kise ku jira waa la beddelayaa.';
  }

  @override
  String get restored => 'Kaydka waa la soo celiyay';

  @override
  String get backupSaved => 'Kaydka waa la keydiyay';

  @override
  String get backupPassphraseTitle => 'Ereyga sirta ah ee kaydka';

  @override
  String get backupPassphraseBody =>
      'Kaydka waxaa lagu xiraa ereygan sirta ah. La\'aantiis qofna, adiga ay ku jirto, ma furi karo. Qoro oo meel dhig.';

  @override
  String get generate => 'Kise ha ii sameeyo';

  @override
  String get copied => 'Waa la koobiyay';

  @override
  String get autoBackup => 'Kayd iskiis ah';

  @override
  String get autoBackupOff => 'Dansan';

  @override
  String autoBackupOn(int days, String folder) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-kii maalmoodba',
      one: 'Maalin kasta',
    );
    return '$_temp0 galka $folder';
  }

  @override
  String get chooseFolder => 'Dooro gal';

  @override
  String get turnOff => 'Dami';

  @override
  String get daily => 'Maalin kasta';

  @override
  String get weekly => 'Toddobaad kasta';

  @override
  String lastBackup(String date) {
    return 'Kaydkii ugu dambeeyay: $date';
  }

  @override
  String get notABackup => 'Faylkani ma aha kayd Kise.';

  @override
  String get backupDamaged =>
      'Kaydkan ma furmin. Waxa laga yaabaa inuu ka yimid akoon Google oo kale, ama faylku waa xumaaday.';

  @override
  String get backupNewer => 'Kaydkan waxaa sameeyay nooc ka cusub oo Kise ah.';

  @override
  String get exportCsv => 'U dhoofi xaashi (CSV)';

  @override
  String get exportCsvBody =>
      'Ma xirna. Qof kasta oo faylka hela wuu akhriyi karaa.';

  @override
  String get categories => 'Qaybaha iyo xeerarka';

  @override
  String get rules => 'Xeerar';

  @override
  String get rulesEmpty =>
      'Markaad lacag-bixin qayb geliso, magaca qofka ayaa halkan ka muuqda, Kise-na inta kale sidaas oo kale ayay u kala saartaa.';

  @override
  String get newCategory => 'Qayb cusub';

  @override
  String get name => 'Magac';

  @override
  String get income => 'Dakhli';

  @override
  String get manageAccounts => 'Akoonno';

  @override
  String get rename => 'Magac beddel';

  @override
  String get hide => 'Qari';

  @override
  String get show => 'Muuji';

  @override
  String get unrecognised => 'Fariimo aan la akhriyin';

  @override
  String get unrecognisedEmpty => 'Fariin kasta oo bangi waa la fahmay.';

  @override
  String get unrecognisedHelp =>
      'Fariimahan waxay u eg yihiin ogeysiisyo bangi, laakiin Kise ma akhriyi karin. Gacanta ayaad ku dari kartaa.';

  @override
  String get addByHand => 'Gacanta ku dar';

  @override
  String get dismiss => 'Iska daa';

  @override
  String get teachKise => 'Bar Kise';

  @override
  String get teachKiseHelp =>
      'Dooro waxa fariintani sheegayso. Hadda kadib Kise fariimaha sidan oo kale ah si isku mid ah ayuu u akhrin doonaa.';

  @override
  String get teachAmount => 'Tirada lacagtu waa kee?';

  @override
  String get teachBalance => 'Haraagu waa kee? (haddii uu muuqdo)';

  @override
  String get noneShown => 'Ma jiro';

  @override
  String get teachSaved =>
      'Waa la keydiyay. Kise wuu akhrin doonaa fariimaha sidan oo kale ah.';

  @override
  String get inOutChart => 'Shaxda lacagta soo gashay iyo tan baxday bil kasta';

  @override
  String get taughtFormats => 'Waxaad Kise bartay';

  @override
  String taughtFormatsBody(int count) {
    return '$count nooc oo fariimo ah. Taabo si loo illoobo; dhaqdhaqaaqyadii hore loo keydiyay way sii jirayaan.';
  }

  @override
  String get forgetTaughtTitle => 'Ma la illoobaa waxaad bartay?';

  @override
  String get forgetTaughtBody =>
      'Kise wuu joojin doonaa inuu iskiis u akhriyo noocyadan fariimaha. Dhaqdhaqaaqyadii hore loo keydiyay sidooda ayay ku jirayaan.';

  @override
  String get forget => 'Illoow';

  @override
  String get rescan => 'Raadi fariimo cusub';

  @override
  String rescanDone(int count) {
    return '$count dhaqdhaqaaq oo cusub';
  }

  @override
  String get eraseAll => 'Tirtir xogta oo dhan';

  @override
  String get eraseConfirm =>
      'Ma la tirtiraa dhammaan dhaqdhaqaaqa, miisaaniyadaha iyo yoolalka taleefankan? Dib looma soo celin karo. Hore u kaydi haddii aad u baahan karto.';

  @override
  String get erase => 'Tirtir';

  @override
  String get about => 'Ku saabsan iyo arrimaha gaarka ah';

  @override
  String get aboutBody =>
      'Kise waa barnaamij bilaash ah oo il furan (GPL-3.0). Ma laha ogolaansho internet, raad-raac iyo xayeysiis. Xogtaadu taleefankaaga kama baxdo ilaa adigu aad dhoofiso ama kaydiso mooyee.';

  @override
  String get messageAccess => 'Ogolaanshaha fariimaha';

  @override
  String get allowed => 'Waa la ogolaaday';

  @override
  String get notAllowed => 'Lama ogolaan';

  @override
  String error(String what) {
    return 'Wax baa khaldamay: $what';
  }

  @override
  String get onlyThisOne => 'Kan oo keliya';

  @override
  String get restoreAction => 'Soo celi';

  @override
  String get copy => 'Koobi';

  @override
  String get writeItDown =>
      'Tan qoro oo meel ammaan ah dhig. Kise mar dambe ma tusi karo.';

  @override
  String get appLockNeedsScreenLock =>
      'Marka hore quful-shaashad ka deji dejinta taleefanka.';

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count akoonno',
      one: '1 akoon',
    );
    return '$_temp0';
  }

  @override
  String achievedCount(int count) {
    return '$count la gaaray';
  }

  @override
  String get active => 'Shaqeynaya';

  @override
  String get addRecurring => 'Ku dar lacag-bixin soo noqnoqota';

  @override
  String get balanceOf => 'Haraaga';

  @override
  String get calendar => 'Jadwalka taariikhda';

  @override
  String get capExplain =>
      'Xadka guud ee waxa aad bil ku bixin karto. Kadib Hoyga wuxuu ku tusayaa inta aad maanta bixin karto.';

  @override
  String capSuggestionBody(String amount) {
    return 'Bishii waxaad bixisaa qiyaas $amount. U dhig xad.';
  }

  @override
  String get capSuggestionNoData => 'U dhig xad kharashka bisha.';

  @override
  String get capSuggestionTitle => 'Xaddid kharashka bisha';

  @override
  String cashSaved(String amount) {
    return 'Haraaga lacagta caddaanka ah waa $amount';
  }

  @override
  String get checkMessages => 'Raadi fariimo cusub';

  @override
  String get coinsAndOther => 'Shilin iyo kuwo kale';

  @override
  String get confirm => 'Xaqiiji';

  @override
  String get confirmDetected =>
      'Kise wuxuu helay lacag-bixinno soo noqnoqda. Hoos ka xaqiiji kuwa dhabta ah.';

  @override
  String get countCash => 'Tiri lacagta caddaanka ah ee jeebkaaga';

  @override
  String get countCashBody =>
      'Tiri lacagta caddaanka ah ee jeebkaaga ku jirta; Kise ayaa kuu xisaabinaya haraaga lacagtaada caddaanka ah.';

  @override
  String get createGoal => 'Samee yool';

  @override
  String get day => 'Maalin';

  @override
  String detectedForYou(int count) {
    return 'Waxa Kise helay ($count)';
  }

  @override
  String get dismissed => 'La iska daayay';

  @override
  String get dueToday => 'Maanta la bixinayaa';

  @override
  String get dueTomorrow => 'Berri la bixinayaa';

  @override
  String get editGoal => 'Wax ka beddel yoolka';

  @override
  String get emergencyFund => 'Lacag xaalad degdeg ah';

  @override
  String emergencySuggestion(String amount) {
    return 'Kharashka saddex bilood, qiyaas $amount, ee boorsooyinkaaga.';
  }

  @override
  String get ethiopian => 'Itoobiyaan';

  @override
  String get everyYear => 'Sannad kasta';

  @override
  String get exportAction => 'Dhoofi';

  @override
  String get exportJson => 'Dhoofi JSON';

  @override
  String get exportJsonBody =>
      'Wax walba fayl la akhriyi karo ah, loogu talagalay app-yada kale';

  @override
  String get exportJsonWarning =>
      'Faylkani ma xirna. Qof kasta oo hela wuu akhriyi karaa dhaqdhaqaaq kasta iyo fariin kasta. Si aad koobi u haysato isticmaal kayd quful.';

  @override
  String get goalBalance => 'Haraaga boorsada';

  @override
  String get goalBalanceBody =>
      'Horumarku wuxuu raacaa haraaga boorsooyinka aad doorato, tusaale lacag xaalad degdeg ah.';

  @override
  String get goalManual => 'Gacanta lagu kaydiyo';

  @override
  String get goalManualBody => 'Lacagta adigaa ku dara.';

  @override
  String get goalReached => 'Yoolka waa la gaaray';

  @override
  String get gregorian => 'Miilaadi';

  @override
  String get hideAmounts => 'Qari qadarrada';

  @override
  String get hideAmountsBody =>
      'Qadar kasta wuu qarsoonaanayaa ilaa aad ka taabato astaanta isha ee ku taal Hoyga';

  @override
  String leftThisMonth(String amount) {
    return 'Bishan $amount ayaa hartay';
  }

  @override
  String matchPercent(int percent) {
    return '$percent% isku mid';
  }

  @override
  String get monthLabel => 'Bil';

  @override
  String get monthly => 'Bille';

  @override
  String get monthlyCap => 'Xadka bisha';

  @override
  String monthsOfExpenses(String months) {
    return 'Qiyaas kharashka $months bilood';
  }

  @override
  String get mtd => 'bishan';

  @override
  String nDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maalmood',
      one: '1 maalin',
    );
    return '$_temp0';
  }

  @override
  String nMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilood',
      one: '1 bil',
    );
    return '$_temp0';
  }

  @override
  String nWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count toddobaad',
      one: '1 toddobaad',
    );
    return '$_temp0';
  }

  @override
  String nearLimitCount(int count) {
    return '$count ku dhow xadka';
  }

  @override
  String get net => 'Saafi';

  @override
  String get netWorth => 'Hantida guud';

  @override
  String get nextPayment => 'Lacag-bixinta xigta';

  @override
  String get noPeople => 'Weli dad ma jiraan';

  @override
  String get noPeopleBody =>
      'Dadka aad lacag u dirto ama ka hesho halkan ayay ka muuqdaan.';

  @override
  String get nothingRecurring => 'Weli wax soo noqnoqda ma jiraan';

  @override
  String get nothingRecurringBody =>
      'Kirada, rukummada iyo lacag-bixinnada joogtada ah halkan ayay ka muuqdaan marka ay soo noqnoqdaan, ama adigu ku dar.';

  @override
  String onTrackCount(int count) {
    return '$count qorshaha ku socda';
  }

  @override
  String otherAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kuwo kale ($count akoonno)',
      one: 'Kuwo kale (1 akoon)',
    );
    return '$_temp0';
  }

  @override
  String get people => 'Dad';

  @override
  String get perMonth => 'Bishii soo noqnoqda';

  @override
  String get recurringTab => 'Soo noqnoqda';

  @override
  String resetsIn(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'wuxuu dib u bilaabmaa $date · $count maalmood kadib',
      one: 'wuxuu dib u bilaabmaa $date · 1 maalin kadib',
    );
    return '$_temp0';
  }

  @override
  String get restoreItem => 'Soo celi';

  @override
  String runway(String span, String perDay) {
    return 'Haddii aad maalintii bixiso $perDay wuxuu ku filnaanayaa $span';
  }

  @override
  String get saveCashBalance => 'U kaydi haraaga lacagta caddaanka';

  @override
  String get savingsWallets => 'Boorsooyinka kaydka';

  @override
  String seenTimes(int count) {
    return 'La arkay $count jeer';
  }

  @override
  String get sent => 'La diray';

  @override
  String get showAmounts => 'Muuji qadarrada';

  @override
  String showMore(int count) {
    return 'Dhammaan muuji ($count kale)';
  }

  @override
  String get spendingCap => 'Xadka kharashka bisha';

  @override
  String get spentWithoutBudget => 'Bishan lagu bixiyay miisaaniyad la\'aan';

  @override
  String get stopTracking => 'Jooji la socodka';

  @override
  String toGo(String amount) {
    return '$amount ayaa hartay';
  }

  @override
  String get todayYouCanSpend => 'Maanta waxaad bixin kartaa';

  @override
  String get total => 'Wadar';

  @override
  String get transactions => 'Dhaqdhaqaaqyo';

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dhaqdhaqaaqyo',
      one: '1 dhaqdhaqaaq',
    );
    return '$_temp0';
  }

  @override
  String get wallets => 'Boorsooyin';

  @override
  String get week => 'Toddobaad';

  @override
  String get yearly => 'Sannadle';

  @override
  String yourAverage(String amount) {
    return 'Celceliskaaga bishii: $amount';
  }

  @override
  String get yourRecurring => 'Lacag-bixinnadaada soo noqnoqda';

  @override
  String get googleBackup => 'Kaydka Google';

  @override
  String get googleBackupBody =>
      'Waa qufulan yahay, waxaana lagu hayaa akoonkaaga Google. Taleefan cusub ayuu kuugu soo noqonayaa.';

  @override
  String get googleBackupHelp =>
      'Kise wuxuu koobiga ku xiraa ereygan sirta ah. Android wuxuu ku hayaa akoonkaaga Google oo ay la socoto kaydka taleefankaaga, wuxuuna soo celiyaa marka aad Kise ku rakibto taleefan cusub ama dib loo dejiyay. Waxaa furi kara oo keliya ereygan sirta ah.';

  @override
  String get backupFound => 'Kayd ayaa la helay';

  @override
  String backupFoundBody(String date) {
    return 'Kaydkaaga Google ee $date wuxuu ku jiraa taleefankan. Ma la soo celiyaa taariikhdaada oo dhan?';
  }

  @override
  String get notNow => 'Hadda maya';

  @override
  String get chooseFile => 'Dooro fayl';

  @override
  String get alerts => 'Ogeysiisyada dhaqdhaqaaqa';

  @override
  String get alertsBody => 'I ogeysii marka fariin bangi timaado';

  @override
  String get alertsDenied => 'Dejinta Android ka ogolow ogeysiisyada Kise';

  @override
  String get alertPublic => 'Dhaqdhaqaaq cusub';

  @override
  String get alertChannel => 'Dhaqdhaqaaqyo';

  @override
  String get equbIdir => 'Hagbad iyo Idir';

  @override
  String get addGroup => 'Ku dar koox';

  @override
  String get editGroup => 'Wax ka beddel kooxda';

  @override
  String get groupsEmpty =>
      'Kala soco wareegyada hagbadda (equb) iyo lacagta idir-ka halkan.';

  @override
  String get equb => 'Hagbad';

  @override
  String get idir => 'Idir';

  @override
  String get eachPayment => 'Qadarka wareeg kasta la bixinayo';

  @override
  String get members => 'Xubnaha';

  @override
  String get firstPayment => 'Lacag-bixinta koowaad';

  @override
  String get myTurnOptional => 'Wareegayga qaadashada (ikhtiyaari)';

  @override
  String get roundsPaid => 'Wareegyada la bixiyay';

  @override
  String get paidThisRound => 'Wareeggan waan bixiyay';

  @override
  String get potReceivedLabel => 'Qaybtaydii hagbadda waan qaatay';

  @override
  String paidSoFar(String amount) {
    return '$amount ayaa ilaa hadda la bixiyay';
  }

  @override
  String potOn(String amount, String date) {
    return 'Qayb $amount $date';
  }

  @override
  String nextPaymentOn(String date) {
    return 'Lacag-bixinta xigta $date';
  }

  @override
  String get loans => 'Deymo';

  @override
  String get addLoan => 'Ku dar deyn';

  @override
  String get editLoan => 'Wax ka beddel deynta';

  @override
  String get loansEmpty =>
      'Lacag aad amaahisay ama amaahatay, iyo taariikhda la celinayo.';

  @override
  String get iLent => 'Waan amaahiyay';

  @override
  String get iBorrowed => 'Waan amaahday';

  @override
  String get personName => 'Qof';

  @override
  String owedToYou(String amount) {
    return 'Laguu leeyahay $amount';
  }

  @override
  String youOwe(String amount) {
    return 'Waxaa lagugu leeyahay $amount';
  }

  @override
  String get repaidSoFar => 'Inta hadda la celiyay';

  @override
  String get addRepayment => 'Ku dar celin';

  @override
  String get dueDateOptional => 'Taariikhda celinta (ikhtiyaari)';

  @override
  String get overdue => 'Waqtigii waa dhaafay';

  @override
  String get settled => 'Waa la dhammeeyay';

  @override
  String get rollover => 'Lacagta aan la isticmaalin u gudbi bisha xigta';

  @override
  String carriedOver(String amount) {
    return '+$amount bishii hore ka soo wareegtay';
  }

  @override
  String savedOfIncome(String pct) {
    return '$pct% ayaad kaydisay';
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
  String get monthEnd => 'Qiyaasta dhammaadka bisha';

  @override
  String get monthEndBody =>
      'Haraaga maanta, laga jaray kharashka caadiga ah, lagu daray dakhliga caadiga ah ee weli imanaya';

  @override
  String get feesThisYear => 'Khidmadaha sannadkan';

  @override
  String feesYearBody(String count) {
    return '$count khidmadood';
  }

  @override
  String get backupStale => '7dii maalmood ee la soo dhaafay kayd lama samayn';

  @override
  String get filters => 'Sifeeyayaal';

  @override
  String get allAccounts => 'Dhammaan akoonnada';

  @override
  String get minAmount => 'Ugu yaraan';

  @override
  String get maxAmount => 'Ugu badnaan';

  @override
  String get clearFilters => 'Nadiifi';

  @override
  String get summary => 'Soo koobid';

  @override
  String get copyRedacted => 'Koobi adoon xog gaar ah lahayn';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shaqeynaya',
      one: '1 shaqeynaya',
      zero: 'Weli ma jiro',
    );
    return '$_temp0';
  }

  @override
  String get backupWhere => 'Kaydka xaggee la dhigaa?';

  @override
  String get backupToDrive => 'Google Drive';

  @override
  String get backupToDriveBody =>
      'Dooro akoonkaaga Google iyo gal ku jira Drive. Kise wuxuu halkaas ku cusbooneysiiyaa hal fayl oo quful, app-ka Drive ayaana kor u qaada.';

  @override
  String get backupToFolder => 'Gal';

  @override
  String get backupToFolderBody =>
      'Taleefankan, kaarka xusuusta ama app kale oo kaydin ah. Wuxuu hayaa 5ta koobi ee ugu dambeeyay.';

  @override
  String get chooseInDrive => 'Ka dooro Drive';

  @override
  String get driveHint =>
      'Shaashadda xigta fur liiska, dooro Drive iyo akoonkaaga, kadibna riix Kaydi.';

  @override
  String get alertBalance => 'Haraa';

  @override
  String get budgetChannel => 'Miisaaniyado';

  @override
  String budgetNearTitle(String name, int pct) {
    return '$name · $pct% la isticmaalay';
  }

  @override
  String budgetOverTitle(String name) {
    return '$name · miisaaniyadda waa la dhaafay';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent oo ka mid ah $limit';
  }

  @override
  String spentTodayShort(String amount) {
    return 'Maanta −$amount';
  }

  @override
  String get alertFrom => 'Ka';

  @override
  String get alertTo => 'Ku';

  @override
  String get alertAccount => 'Akoon';

  @override
  String get alertFee => 'Khidmad';

  @override
  String get add => 'Ku dar';

  @override
  String get accountsShort => 'Akoonno';

  @override
  String get scamTitle => 'Waxay noqon kartaa fariin khiyaano ah';

  @override
  String get scamBody =>
      'Bangiyadu marnaba kuma weydiiyaan PIN ama koodh fariin. Ha riixin linkiyada, hana ka jawaabin.';

  @override
  String get popupOpen => 'Fur Kise';

  @override
  String get popupStop => 'Jooji';

  @override
  String get popupCard => 'Kaar shaashadda ka soo baxa';

  @override
  String get popupCardBody =>
      'Kaarka Kise oo shaashadda ka soo baxa marka lacagi dhaqaaqdo';

  @override
  String get general => 'Guud';

  @override
  String get privacySecurity => 'Arrimaha gaarka ah iyo amni';

  @override
  String get alertsSection => 'Ogeysiisyo iyo fariimo';

  @override
  String get accountsAndData => 'Akoonno iyo qaybo';

  @override
  String get aboutKise => 'Ku saabsan Kise';

  @override
  String get aboutShort => 'Gaar ah, internet la\'aan, il furan';

  @override
  String versionLabel(String version) {
    return 'Nooca $version';
  }

  @override
  String get appearance => 'Muuqaal';

  @override
  String get themeSystem => 'Sida taleefanka';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Mugdi';

  @override
  String get stateOn => 'Shidan';

  @override
  String get stateOff => 'Dansan';

  @override
  String get exportSection => 'Dhoofin';

  @override
  String get vsLastMonth => 'Kharashka marka loo eego bishii hore';

  @override
  String get savedLabel => 'La kaydiyay';

  @override
  String get alertsStepTitle => 'Isla markiiba ogow dhaqdhaqaaqa lacagta';

  @override
  String get alertsStepBody =>
      'Marka fariin bangi timaado, Kise wuxuu muujiyaa ogeysiis iyo kaar shaashadda ka soo baxa. Android wuxuu ku weydiin doonaa inaad Kise u ogolaato ogeysiisyada iyo \"Ka muuji app-yada kale dushooda\".';

  @override
  String get turnOn => 'Shid';

  @override
  String get popupAsk => 'Ma la muujiyaa kaarka Kise marka lacagi dhaqaaqdo?';

  @override
  String get backupStepTitle => 'Koobi ku hay akoonkaaga Google';

  @override
  String get backupStepBody =>
      'Haddii taleefankan lumo ama dib loo dejiyo, Kise wax walba wuu soo celinayaa. Nuqulka waa la qufulaa ka hor inta uusan app-ka ka bixin, waxaana haya kaydka taleefanka ee Android laftiisa; Kise laftiisu internet ma isticmaalo.';

  @override
  String get backupStepSamePass =>
      'Waxaa lagu xiray ereyga sirta ah ee aad hadda dooratay.';

  @override
  String get backupStepNewPass =>
      'Dooro erey sir ah oo kayd ah oo qoro. Taleefan cusub ayaad ugu baahan doontaa.';

  @override
  String get syncNow => 'Hadda u kaydi Google';

  @override
  String get syncQueued =>
      'Koobiga waa la cusbooneysiiyay. Android wuxuu u dirayaa kaydka taleefanka ee xiga, inta badan habeenkii Wi-Fi.';

  @override
  String get manageGoogleBackup => 'Akoonka Google iyo kaydka taleefanka';

  @override
  String get manageGoogleBackupBody =>
      'Dooro akoonka, ama hubi in kaydka taleefanku shidan yahay';

  @override
  String get profile => 'Profile';

  @override
  String get addYourName => 'Ku dar magacaaga';

  @override
  String get nameOnlyHere => 'Waxaa lagu muujiyaa oo keliya taleefankan';

  @override
  String usingSince(String date) {
    return 'Kise waxaad isticmaalaysay tan iyo $date';
  }

  @override
  String get preferences => 'Doorashooyin';

  @override
  String get savedItems => 'La kaydiyay';

  @override
  String get backupStatus => 'Kayd';

  @override
  String get backupOffAll => 'Weli kayd ma jiro';

  @override
  String googleBackupOnAt(String date) {
    return 'Kaydka Google waa shidan yahay · $date';
  }

  @override
  String get googleBackupWaiting =>
      'Kaydka Google waa shidan yahay · wuxuu sugayaa koobiga koowaad';

  @override
  String folderBackupAt(String date) {
    return 'Kaydka galka · $date';
  }

  @override
  String get onThisPhoneOnly =>
      'Wax walba waxay ku sugan yihiin taleefankan. Kise ma laha akoon iyo server midna.';

  @override
  String get homePeriod => 'Hoyga wuxuu ku furmaa';

  @override
  String get pairTransfers => 'Garo lacagta u dhaxaysa akoonnadayda';

  @override
  String get pairTransfersBody =>
      'Lacag laga diray mid ka mid ah akoonnadaada oo 15 daqiiqo gudahood lagu helay mid kale laguma xisaabiyo kharashka iyo dakhliga';

  @override
  String get help => 'Caawimaad';

  @override
  String get helpBody => 'Jawaabaha su\'aalaha inta badan la is weydiiyo';

  @override
  String get faq1Q => 'Maxay haraagaygu uga duwan yahay kan bangiga?';

  @override
  String get faq1A =>
      'Kise wuxuu haraaga ka xisaabiyaa fariimaha uu akhriyay. Haddii fariin maqan tahay ama la tirtiray, farqi ayaa iman kara. Fariimaha bangiga badankoodu waxay sitaan haraaga cusub, sidaas darteed Kise wuxuu isku saxaa fariinta xigta.';

  @override
  String get faq2Q => 'Dhaqdhaqaaq ayaa qayb khaldan leh';

  @override
  String get faq2A =>
      'Fur dhaqdhaqaaqa oo dooro qaybta saxda ah. Kise wuxuu ku weydiinayaa inuu u isticmaalo dhammaan dhaqdhaqaaqyada magaca la mid ah.';

  @override
  String get faq3Q => 'Fariimaha bangigayga ma muuqdaan';

  @override
  String get faq3A =>
      'Kise wuxuu akhriyaa bangiyada iyo boorsooyinka uu yaqaan, iyo dir kasta oo aad u calaamadiso bangigaaga. Tag Dejinta > Bangiyada iyo boorsooyinka: dirayaasha lacag ku soo diray taleefankaaga halkaas ayay ka muuqdaan. Taabo kaaga oo dooro bangiga, ama \'Bangi kale\'. Fariimihiisii hore sidoo kale waa la akhriyaa.';

  @override
  String get faq4Q => 'Ogeysiisyadu way soo daahaan ama ma yimaadaan';

  @override
  String get faq4A =>
      'Taleefannada qaar (Tecno, Infinix, Itel, Xiaomi iyo kuwo kale) waxay gadaasha ka joojiyaan apps-ka si ay batariga u badbaadiyaan. Tag Dejinta > Ogeysiisyada > Ogeysiisyadu ha shaqeeyaan, oo u oggolow Kise.';

  @override
  String get faq5Q => 'Sideen u ilaaliyaa xogtayda haddii taleefanku iga lumo?';

  @override
  String get faq5A =>
      'Dejinta > Kayd, Kaydka Google daar oo daa. Wuxuu is-kiis u kaydiyaa nuqul qufulan dhowr saacadood kasta. Nuqul labaad, daar kaydinta tooska ah ee gal. Dariiq labaad, ka deji erayga sirta ah ee kaydka Dejinta > Kayd.';

  @override
  String get faq6Q => 'Sideen ugu wareegaa taleefan cusub?';

  @override
  String get faq6A =>
      'Taleefanka cusub ku gal isla akoonka Google; markuu ku weydiiyo geli qufulka shaashadda ee taleefankii hore, Android wuxuu soo celinayaa apps-kaaga. Marka aad Kise rakibto wax walba is-kiis ayuu u soo celinayaa. Haddii taasi dhicin, taleefanka hore ku isticmaal \"Hadda kaydi\", kan cusubna Dejinta > Kayd > Kayd ka soo celi.';

  @override
  String get faq7Q => 'Qof kale ma arki karaa lacagtayda?';

  @override
  String get faq7A =>
      'Maya. Kise ma laha ogolaansho internet iyo akoon midna. Xogtaadu waxay ku qufulan tahay taleefankan. Kaydadkaagu waxay ku xiran yihiin fure ku socda oo keliya gudaha kaydka taleefanka Google ee si buuxda u sir ah, kaas oo uu furo qufulka shaashaddaada oo keliya.';

  @override
  String get faq8Q => 'Waan illoobay erayga sirta ah';

  @override
  String get faq8A =>
      'Cidna ma soo celin karto, xataa horumariyaha. Kaydadku ma isticmaalaan erey sir ah, sidaas darteed taleefan cusub ayay ugu soo laabanayaan akoonkaaga Google iyo qufulka shaashadda. Haddii aad dooratay erey sir ah oo Kise lagu furo oo aad illowdo, xogta taleefankan lama furi karo, laakiin kayd ayaa soo celin kara.';

  @override
  String get reportProblem => 'Soo sheeg dhibaato ama bangi maqan';

  @override
  String get reportProblemBody =>
      'Wuxuu browser-kaaga ka furayaa bogga Kise ee GitHub. Weligaa ha ku darin lambarrada akoonka.';

  @override
  String get shareToDeveloper => 'U dir horumariyaha';

  @override
  String get shareSubject => 'Kise: fariin uusan akhrin karin';

  @override
  String get batteryTitle => 'Ogeysiisyadu ha shaqeeyaan';

  @override
  String get batteryOff =>
      'Taleefankaagu wuxuu Kise ka joojin karaa gadaasha. Riix, kadibna u dooro Kise \"Allow\" ama \"Don\'t optimise\".';

  @override
  String get batteryOn => 'Kise wuu ka shaqayn karaa gadaasha.';

  @override
  String get checkUpdates => 'Hubi cusboonaysiin';

  @override
  String get checkUpdatesBody =>
      'Wuxuu browser-kaaga ka furayaa bogga lagala soo dego';

  @override
  String get autoBackupNote =>
      'Si toos ah: Kaydka taleefanka ee Google wuxuu ku qufulaa qufulka shaashaddaada. Waxba ma xasuusan doontid; taleefan cusub ku gal isla akoonka Google oo geli qufulkii hore ee shaashadda.';

  @override
  String get bkAutoTitle => 'Si toos ah ayaa loo kaydiyay';

  @override
  String get bkAutoBody =>
      'Waxba ma xasuusan doontid. Taleefan cusub ku gal isla akoonka Google oo geli qufulkii hore ee shaashadda; Kise wax walba wuu soo celinayaa.';

  @override
  String get bkPassTitle => 'Waxaa lagu qufulay erayga sirta ah ee kaydka';

  @override
  String get bkPassBody =>
      'Taleefan cusub ku rakib Kise oo qor eraygan. Meel ammaan ah ku qor.';

  @override
  String get bkOffTitle => 'Lama kaydin';

  @override
  String get bkOffBody =>
      'Daar Kaydka Google si haddii taleefanku lumo aysan diiwaannada lacagtu u lumin.';

  @override
  String get nkReceived => 'La helay';

  @override
  String get nkSent => 'La diray';

  @override
  String get nkPaid => 'Lacag bixin';

  @override
  String get nkAirtime => 'Kaarka hadalka';

  @override
  String get nkCash => 'Lacag la qaatay';

  @override
  String get nkRefund => 'Celin';

  @override
  String get nkReason => 'Sababta';

  @override
  String get correctBalance => 'Sax haraaga';

  @override
  String get correctBalanceBody =>
      'Geli haraaga uu hadda muujinayo app-ka bangigaaga ama boorsadaada. Fariimaha cusubi halkaas ayay ka sii socdaan.';

  @override
  String balanceSet(String amount) {
    return 'Haraaga waxaa la dhigay $amount';
  }

  @override
  String get secBanks => 'Bangiyada iyo boorsooyinka';

  @override
  String secBanksSub(int n) {
    return '$n la taageeray · ku dar kaaga';
  }

  @override
  String get secMessages => 'Fariimaha';

  @override
  String get secAlerts => 'Ogeysiisyada';

  @override
  String get secFiles => 'Faylasha iyo dhoofinta';

  @override
  String get banksBody =>
      'Kise wuxuu akhriyaa oo keliya fariimaha diraha kuwan. Haddii bangigaagu ka maqan yahay, ka dooro liiska hoose ama ku dar diraha.';

  @override
  String get foundOnPhone => 'Laga helay taleefankaaga';

  @override
  String get foundBody =>
      'Diraha kuwan waxay soo direen fariimo lacag birr ah ku jirto. Taabo kan bangigaaga ah.';

  @override
  String get foundNone =>
      'Taleefankan kuma jiraan dirayaal kale oo fariimo lacag ah.';

  @override
  String moneyMessages(int n) {
    return '$n fariimood oo lacag leh';
  }

  @override
  String get whichBank => 'Bangigee ayaa soo dira kuwan?';

  @override
  String get otherBank => 'Bangi kale';

  @override
  String get bankName => 'Magaca bangiga';

  @override
  String get yourSenders => 'Kuwa aad ku dartay';

  @override
  String get addSender => 'Ku dar diraha magaciisa';

  @override
  String get senderHint => 'Magaca diraha, sida Fariimaha ugu muuqdo';

  @override
  String senderAdded(String name) {
    return 'Kise hadda wuxuu akhriyaa $name';
  }

  @override
  String supportedBanks(int n) {
    return 'Bangiyada iyo boorsooyinka la taageeray ($n)';
  }

  @override
  String get removeSender => 'Ka saar';

  @override
  String get countInTotal => 'Ku tiri hantida guud';

  @override
  String get countInTotalBody =>
      'Dami haddii uu yahay SIM qof kale ama xisaab aadan isticmaalin';

  @override
  String get notCounted => 'Lama tiriyo';

  @override
  String get findBank => 'Bangigaaga lama akhriyin?';

  @override
  String get findBankBody =>
      'Diraha u calaamadee bangigaaga; Kise hadda wuu akhrin doonaa, kuwii horena.';

  @override
  String get feesTitle => 'Khidmadaha iyo VAT';

  @override
  String get feesWeek => 'Toddobaad';

  @override
  String get feesMonth => 'Bil';

  @override
  String get feesYear => 'Sannad';

  @override
  String get feesPaid => 'Lagu bixiyey khidmad';

  @override
  String feesCount(int n) {
    return '$n dhaqdhaqaaq';
  }

  @override
  String feesUp(String pct) {
    return '$pct% ka badan wixii ka horreeyey';
  }

  @override
  String feesDown(String pct) {
    return '$pct% ka yar wixii ka horreeyey';
  }

  @override
  String get feesService => 'Khidmadda adeegga iyo canshuuraha';

  @override
  String get feesVat => 'VAT';

  @override
  String get feesNone => 'Wax khidmad ah ma jirto muddadan.';

  @override
  String get feesBiggest => 'Khidmadaha ugu badan';

  @override
  String get previous => 'Kii hore';

  @override
  String get feesOpen =>
      'Arag inta khidmaduhu kaa qaateen toddobaadkii, bishii iyo sannadkii';

  @override
  String get undo => 'Ka noqo';

  @override
  String get movedToTrash => 'Waxaa loo wareejiyey qashinka';

  @override
  String get trash => 'Qashinka';

  @override
  String get emptyTrash => 'Madhi qashinka';

  @override
  String get emptyTrashBody =>
      'Dhaqdhaqaaqyadan si buuxda ayay u tirtirmi doonaan.';

  @override
  String get trashEmpty => 'Qashinku waa madhan yahay';

  @override
  String get trashBody =>
      'Dhaqdhaqaaqyada la tirtiray halkan ayay joogaan 30 maalmood. Hal mid soo celi, haraagaaguna wuu soo noqonayaa.';

  @override
  String get restoreOne => 'Soo celi';

  @override
  String get txRestored => 'Dhaqdhaqaaqa waa la soo celiyey';

  @override
  String daysLeft(int n) {
    return '$n maalmood ayaa haray';
  }

  @override
  String trashRow(int n) {
    return '$n la tirtiray, 30 maalmood ayay joogaan';
  }

  @override
  String get packagesTitle => 'Xirmooyinka taleefanka';

  @override
  String packageEndsTitle(String name) {
    return '$name dhawaan ayuu dhammaanayaa';
  }

  @override
  String packageEndsAt(String time) {
    return 'Isticmaal ama cusbooneysii ka hor $time';
  }

  @override
  String packageUntil(String date) {
    return 'Ilaa $date';
  }

  @override
  String packageUsed(int pct) {
    return '$pct% la isticmaalay';
  }

  @override
  String packageLeft(String left) {
    return '$left ayaa haray';
  }

  @override
  String get packagesNote =>
      'Waxaa laga soo qaatay fariimaha shirkaddaada. Kise wuu akhriyaa oo keliya, waxba ma diro.';

  @override
  String get readPackages => 'Muuji xirmooyinka taleefanka';

  @override
  String get readPackagesBody =>
      'Xogta, daqiiqadaha iyo SMS-ka haray, fariimaha 994 iyo Safaricom';

  @override
  String get stopReadingBody =>
      'Mid haddaad damiso, Kise wuu joojinayaa akhrinta fariimihiisa, digniinaha ay ku jiraan. Wixii horay loo keydiyey way sii jirayaan.';

  @override
  String get notRead => 'Lama akhriyo';

  @override
  String get loanChannel => 'Xasuusinta deynta';

  @override
  String loanDueLent(String person, String amount) {
    return '$person wuxuu kugu leeyahay $amount';
  }

  @override
  String loanDueBorrowed(String person, String amount) {
    return 'Waxaad ku leedahay $person $amount';
  }

  @override
  String loanDueIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n maalmood kadib',
      one: 'Berri ayuu ku beegan yahay',
    );
    return '$_temp0';
  }

  @override
  String get loanDueToday => 'Maanta ayuu ku beegan yahay';

  @override
  String get loanOverdue => 'Waqtigii bixinta waa dhaafay';

  @override
  String get splitBill => 'La qaybso saaxiibada';

  @override
  String get splitBillBody =>
      'Qayb kasta waxaa lagu daraa Dadka sida lacag lagugu leeyahay';

  @override
  String get splitNames => 'Yaa la qaybsaday?';

  @override
  String get splitNamesHint => 'Magacyada, hakad ku kala saar';

  @override
  String get splitIncludeMe => 'Aniguna qaybtayda waan bixiyey';

  @override
  String splitEach(String amount) {
    return '$amount midkiiba';
  }

  @override
  String splitDone(int n, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n qof ayaa midkiiba kugu leh $amount',
      one: '1 qof ayaa kugu leh $amount',
    );
    return '$_temp0';
  }

  @override
  String get share => 'La wadaag';

  @override
  String get lookBack => 'Dib u eeg';

  @override
  String get wrappedOpen => 'Sannadkaaga Kise la jir';

  @override
  String get wrappedOpenBody => 'Meesha lacagtaadu aaday, dhowr kaar';

  @override
  String wrappedTitle(String year) {
    return '$year Kise la jir';
  }

  @override
  String get wrappedEmpty => 'Wax lama diiwaangelin sannadkan';

  @override
  String wrappedActive(int days, int count) {
    return '$count dhaqdhaqaaq $days maalmood gudahood';
  }

  @override
  String wrappedKept(String amount) {
    return 'Waxaad haysay $amount';
  }

  @override
  String wrappedOver(String amount) {
    return '$amount ayaa ka badan inta soo gashay';
  }

  @override
  String get wrappedTopCategory => 'Waxa ugu badan ee lagu kharashgareeyey';

  @override
  String get wrappedTopPerson => 'Kan ugu badan ee la siiyey';

  @override
  String get wrappedBusiestMonth => 'Bisha ugu kharashka badnayd';

  @override
  String get wrappedBiggest => 'Lacag bixinta keliya ee ugu weyn';

  @override
  String get currency => 'Birr';

  @override
  String get colDate => 'Taariikh';

  @override
  String get colFees => 'Khidmad';

  @override
  String get colDetails => 'Faahfaahin';

  @override
  String get statementWhich => 'Bishee?';

  @override
  String get statementAll => 'Dhammaan';

  @override
  String statementTitle(String period) {
    return 'Warbixinta Kise · $period';
  }

  @override
  String statementMade(String date) {
    return 'Lagu sameeyey taleefankan, $date';
  }

  @override
  String get statementNet => 'Inta harta khidmadda kadib';

  @override
  String get statementFooter =>
      'Laga soo qaatay fariimaha bangiga iyo boorsada. Ma aha warbixin rasmi ah oo bangi.';

  @override
  String get exportPdf => 'Warbixin (PDF)';

  @override
  String get exportPdfBody => 'Hal bil, diyaar u ah daabacaad ama dirid';

  @override
  String get exportXlsx => 'Excel (.xlsx)';

  @override
  String get exportXlsxBody =>
      'Hal bil ama dhammaan, taariikho iyo tirooyin dhab ah';

  @override
  String get splitCategories => 'U qaybi qaybaha';

  @override
  String get splitCategoriesHint => 'Lacag bixin ka badan hal shay daboolay';

  @override
  String get splitCategoriesBody =>
      'Qayb ka mid ah lacagta u wareeji qayb kale. Inta kale meesheeda ayay joogtaa.';

  @override
  String get splitRest => 'Inta harta, khidmadaha ay ku jiraan';

  @override
  String get splitAddPart => 'Ku dar qayb';

  @override
  String splitUpTo(String amount) {
    return 'Ilaa $amount';
  }

  @override
  String get toCheck => 'Kuwa la hubinayo';

  @override
  String get checkThese => 'Kuwan hubi';

  @override
  String get checkTheseHelp =>
      'Kise kuma hubsanayn kuwan. Mid fur si aad u saxdo, ama taabo Waa sax.';

  @override
  String checkTheseBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dhaqdhaqaaq oo la hubinayo',
      one: '1 dhaqdhaqaaq oo la hubinayo',
    );
    return '$_temp0';
  }

  @override
  String get looksRight => 'Waa sax';

  @override
  String get notSure => 'Kise kuma hubsanayn kan';

  @override
  String get notSureBody => 'Hubi lacagta iyo in ay soo gashay ama baxday.';

  @override
  String get fixAmount => 'Sax lacagta';

  @override
  String openReceipt(String site) {
    return 'Fur rasiidka ($site)';
  }

  @override
  String get sharedTitle => 'Ku dar qoraalka la wadaagay';

  @override
  String get sharedBody =>
      'Kise wuxuu ka akhriyay qoraalka aad wadaagtay. Hubi, kadib ku dar.';

  @override
  String get addIt => 'Ku dar';

  @override
  String get sharedAdded => 'Waa la daray';

  @override
  String get sharedDuplicate =>
      'Hore ayuu Kise ugu jiray, markaa laba jeer laguma darin';

  @override
  String get sharedNotRead =>
      'Kise kama akhrin karin lacag qoraalkaas. Halkan ku buuxi.';

  @override
  String get spanThisWeek => 'Toddobaadkan';

  @override
  String get spanThisMonth => 'Bishan';

  @override
  String get spanLastMonth => 'Bishii hore';

  @override
  String get spanThisYear => 'Sannadkan';

  @override
  String get statementImport => 'Soo geli bayaan bangi';

  @override
  String get statementImportShort => 'Soo gelin';

  @override
  String get statementImportBody =>
      'PDF, Excel ama CSV bangigaaga. Kuwa horeba Kise ku jira waa laga boodaa.';

  @override
  String get statementNothing => 'Kise kama helin dhaqdhaqaaq faylkaas';

  @override
  String get statementPdfUnsupported =>
      'Taleefankan kama akhrin karo qoraal PDF. Bangigaaga weydii Excel ama CSV.';

  @override
  String get statementLocked => 'Bayaankan waa xiran yahay';

  @override
  String get statementLockedBody =>
      'Qor furaha uu bangigaagu bixiyay. Kise wuxuu u isticmaalaa oo kaliya akhrinta faylkan.';

  @override
  String get statementWrongPassword => 'Furahaas ma furin. Mar kale isku day.';

  @override
  String get statementPassword => 'Furaha bayaanka';

  @override
  String get statementOpen => 'Fur';

  @override
  String statementFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dhaqdhaqaaq ayaa la helay',
      one: '1 dhaqdhaqaaq ayaa la helay',
    );
    return '$_temp0';
  }

  @override
  String get statementInto => 'Ku dar akoonka';

  @override
  String statementNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cusub',
      one: '1 cusub',
      zero: 'Wax cusub ma jiro',
    );
    return '$_temp0';
  }

  @override
  String statementAlready(int count) {
    return '$count horeba Kise ugu jira SMS-kaaga';
  }

  @override
  String get statementInKise => 'horeba Kise ku jira';

  @override
  String statementImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Soo geli $count',
      one: 'Soo geli 1',
      zero: 'Wax la geliyo ma jiro',
    );
    return '$_temp0';
  }

  @override
  String statementAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dhaqdhaqaaq ayaa la daray',
      one: '1 dhaqdhaqaaq ayaa la daray',
    );
    return '$_temp0';
  }

  @override
  String get kindBank => 'Bangiyada';

  @override
  String get kindMicrofinance => 'Maaliyadda yaryar';

  @override
  String get kindWallet => 'Lacagta moobaylka';

  @override
  String get kindInsurance => 'Caymis';

  @override
  String get kindGovernment => 'Dowladda iyo adeegga dadweynaha';

  @override
  String get kindGateway => 'Adeegyada lacag bixinta';

  @override
  String get knownPayees => 'La aqoonsado markaad bixiso';

  @override
  String get knownPayeesBody =>
      'Shirkadaha caymiska, xafiisyada dowladda iyo adeegyada lacag bixinta lacagtaada ma hayaan, sidaas darteed koonto ma noqdaan. Lacag aad u bixisay waxay muujinaysaa astaantooda, waxayna gashaa qaybta saxda ah.';

  @override
  String get nameFromMessages => 'Laga soo qaaday fariimaha bangigaaga';

  @override
  String nameClearToUseBank(String name) {
    return 'Taleefankan oo keliya ayuu ka muuqdaa. Ka tag madhan si aad u isticmaasho $name, magaca bangigaagu kuu yaqaan.';
  }

  @override
  String get backupNeedsLock =>
      'Kaydka Google wuxuu u baahan yahay qufulka shaashadda (PIN, qaab ama furaha sirta) ee taleefankan. Google ayaa kaydka ku xira, sidaas darteed ma jiro eray sir ah oo aad xasuusato.';

  @override
  String get setScreenLock => 'Deji qufulka shaashadda';

  @override
  String get bkWhereTitle => 'Halka kaydkaagu yaal';

  @override
  String get bkWhereLocal => 'Taleefankan, isagoo qarsoon';

  @override
  String get bkWhereGoogle => 'Akoonkaaga Google';

  @override
  String get bkWhereGoogleBody =>
      'Kaydka taleefankaaga (Settings › Google › Backup), qiyaastii maalintii mar marka Wi-Fi la joogo. Qufulka shaashaddaada oo keliya ayaa fura.';

  @override
  String get bkHowTitle => 'Hadda kaydi';

  @override
  String get bkHow1 =>
      'Taabo «Isku-dubbarid hadda» ee kor ku xusan. Kise wuxuu taleefankan ku kaydiyaa nuqul cusub oo qarsoon.';

  @override
  String get bkHow2 =>
      'Taabo «Dejinta kaydka Google», kadib «Kaydi hadda». Android wuxuu u diraa akoonkaaga Google.';

  @override
  String get bkHow3 =>
      'Halkaas ka eeg taariikhda ka hoosaysa kaydka Google: waxay muujinaysaa goortii ugu dambaysay ee uu gaadhay Google.';

  @override
  String get bkNewPhoneTitle => 'Taleefan cusub ama dib loo dejiyay';

  @override
  String get bkNew1 =>
      'Ku gal isla akoonka Google, oo soo celi kaydka taleefanka markuu taleefanku weydiiyo.';

  @override
  String get bkNew2 =>
      'Geli qufulka shaashadda taleefankii hore markuu Google weydiiyo.';

  @override
  String get bkNew3 =>
      'Fur Kise. Wuxuu helayaa kaydka oo wax walba soo celinayaa, adigoon waxba qorin.';

  @override
  String get bkHelpTitle => 'Sida loo sameeyo';

  @override
  String get fullGuide => 'Hagaha oo dhan (PDF)';

  @override
  String get fullGuideBody =>
      'Shaasad kasta oo lagu sharxay tusaalooyin iyo tallaabooyin';

  @override
  String nYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sano',
      one: '1 sano',
    );
    return '$_temp0';
  }

  @override
  String get noMatches => 'Wax la mid ah lama helin';

  @override
  String get noMatchesBody =>
      'Isku day erayo yar, ama tirtir shaandheeyayaasha.';

  @override
  String get loanPayment => 'Amaah';

  @override
  String get protectStepTitle => 'Xogtaadu waxay ku xiran tahay taleefankan';

  @override
  String get nkLoanIn => 'Amaah la helay';

  @override
  String get nkLoanPaid => 'Amaah la bixiyay';

  @override
  String get nkDeposit => 'Dhigasho';

  @override
  String get cardNumber => 'Lambarka akoonka';

  @override
  String get cardHolder => 'Milkiilaha akoonka';

  @override
  String get cardBalance => 'Haraaga';

  @override
  String cardUpdated(String date) {
    return 'La cusbooneysiiyay $date';
  }

  @override
  String get cardAddNumber => 'Ku dar lambarka oo dhan';

  @override
  String get cardNumberBody =>
      'Fariimaha bangiga waxay muujiyaan kaliya lambarrada ugu dambeeya. Ku qor lambarka oo dhan si aad halkan ugu hayso; kama baxo taleefankan.';

  @override
  String get cardAddName => 'Ku dar magacaaga';

  @override
  String get cardBank => 'Akoon bangi';

  @override
  String get cardWallet => 'Boorso mobaayil';

  @override
  String get cardCash => 'Lacag gacanta ku jirta';

  @override
  String get cardSeeTx => 'Dhammaan dhaqdhaqaaqa';

  @override
  String get a11yClear => 'Tirtir';

  @override
  String get a11yPrevMonth => 'Bishii hore';

  @override
  String get a11yNextMonth => 'Bisha xigta';

  @override
  String a11yIcon(String n) {
    return 'Calaamad $n';
  }

  @override
  String a11yColour(String n) {
    return 'Midab $n';
  }

  @override
  String a11yCard(String bank, String kind, String number, String balance) {
    return '$bank, $kind, lambar $number, haraa $balance. Wuxuu furaa dhaqdhaqaaqiisa.';
  }

  @override
  String get catMoneyIn => 'Lacag soo gala';

  @override
  String afterLoans(String amount) {
    return '$amount marka la xisaabiyo amaahda aad bixisay iyo tan lagugu leeyahay';
  }

  @override
  String get popupHowTo =>
      'Android wuxuu marka xigta furayaa liiska apps-ka. Halkaas ku taabo Kise, daar \"U oggolow inuu ka muuqdo apps-ka kale\", kadibna soo noqo.';

  @override
  String get whoseAccount => 'Akoonkan waa kuma leeyahay';

  @override
  String get whoseMine => 'Kayga';

  @override
  String get whoseMineBody => 'Lacagtaada. Meel walba waa lagu tiriyaa.';

  @override
  String get whoseJoint => 'Wadaag';

  @override
  String get whoseJointBody =>
      'Waxaad la wadaagtaa xaaskaaga ama qoyskaaga. Lama tiriyo ilaa aad shiddo.';

  @override
  String get whoseBusiness => 'Ganacsi';

  @override
  String get whoseBusinessBody =>
      'Akoon shirkad ama dukaan. Laguma daro wadartaada gaarka ah.';

  @override
  String get whoseOther => 'Qof kale';

  @override
  String get whoseOtherBody =>
      'Lacag aad u haysid waalid, koox ama iddir. Laguma daro wadartaada gaarka ah.';

  @override
  String get apartBusiness =>
      'Akoon ganacsi weeye, markaa laguma daro wadartaada gaarka ah';

  @override
  String get apartOther =>
      'Akoon qof kale weeye, markaa laguma daro wadartaada gaarka ah';

  @override
  String get whoseAuto => 'Laga go\'aamiyay fariimaha bangiga';

  @override
  String get receiptTitle => 'Ku dar faahfaahinta rasiidka';

  @override
  String get receiptBody =>
      'Kise wuxuu helay dhaqdhaqaaqa rasiidkani u yahay. Wuxuu ku dari doonaa waxa fariinta aan sheegin.';

  @override
  String get receiptAdd => 'Ku dar';

  @override
  String get receiptYourAccount => 'Koontadaada';

  @override
  String get receiptAdded => 'Faahfaahinta rasiidka waa la daray';

  @override
  String get receiptNothingNew =>
      'Dhaqdhaqaaqan horey ayuu u haystaa wax kasta oo rasiidka ku jira';

  @override
  String get receiptNoMatch =>
      'Weli ma jiro dhaqdhaqaaq u dhigma rasiidkan, sidaas darteed waxaa loo furay diiwaan cusub';

  @override
  String get receiptUnreadable => 'Kise ma akhrin karin rasiidkan';

  @override
  String get done => 'Dhammaad';

  @override
  String get safetyTitle => 'Kise ma ammaan baa?';

  @override
  String get safetyBody =>
      'Waxa Kise ku samayn karo iyo waxa uusan karin taleefankan';

  @override
  String get safeNet => 'Kise internet ma geli karo';

  @override
  String get safeNetBody =>
      'Hadda ayaa Android laga hubiyay: nuqulkani ma laha ogolaansho internet, markaa xogtaada cidna uma diri karo, xataa horumariyaha.';

  @override
  String get safeNetBad => 'Nuqulkani internet wuu geli karaa';

  @override
  String get safeNetBadBody =>
      'Kise-ga dhabta ahi marnaba ma weydiisto internet. Ka saar nuqulkan oo Kise ka soo degso boggiisa GitHub.';

  @override
  String get safeCodes => 'Koodhadhka hal mar (OTP) waa laga boodaa';

  @override
  String get safeCodesBody =>
      'Marka fariin wadato OTP, PIN ama erey sir ah, Kise ma kaydiyo, ma muujiyo, mana sameeyo kayd. Koodhka ku jira fariin lacag bixineed waa la qariyaa.';

  @override
  String get safePeople => 'Fariimaha gaarka ah gaar bay ahaanayaan';

  @override
  String get safePeopleBody =>
      'Kise wuxuu kaydiyaa oo keliya fariimaha bangiga iyo boorsada. Si uu kaaga digo khiyaanada, wuxuu eegaa fariin kasta oo cusub marka ay timaado, waxbana kama hayo.';

  @override
  String get safePin => 'Kise marnaba ma weydiiyo PIN-ka bangigaaga';

  @override
  String get safePinBody =>
      'Ma geli karo bangigaaga, lacagna ma dhaqaajin karo. Haddii qof magaca Kise PIN kugu weydiiyo, waa khiyaano.';

  @override
  String get safeStore => 'Diiwaankaagu wuxuu ku harayaa taleefankan';

  @override
  String get safeStoreBody =>
      'Halkan waa ku sir yihiin. Nuqul wuxuu baxaa oo keliya marka aad kaydiso, dhoofiso ama wadaagto. Kaydadkuna waa sir; faylasha PDF, Excel, CSV iyo JSON ee aad dhoofiso se maaha.';

  @override
  String get safeNotBank => 'Kise bangi maaha';

  @override
  String get safeNotBankBody =>
      'Waa buug xisaabeed madax bannaan, kama tirsana bangi, Ethio telecom ama Bangiga Qaranka. Lacag ma hayo, mana u baahna aqoonsi ama lambarka Fayda.';

  @override
  String get safeCheck => 'Adigu hubi';

  @override
  String get safePerms => 'Ka eeg ogolaanshaha Kise Android';

  @override
  String get safePermsBody =>
      'Waa bogga Android. Taabo Permissions si aad u aragto ama ula noqoto waxa Kise isticmaali karo.';

  @override
  String get safeSigner => 'Saxiixa nuqulkan';

  @override
  String get safeSignerBody =>
      'Waa inuu la mid yahay kan bogga GitHub ee Kise. Haddii kale, qof baa app-ka beddelay. Taabo si aad u koobbiyayso.';

  @override
  String get fakePayTitle =>
      'Fariin lacag bixineed oo been ah ayay noqon kartaa';

  @override
  String get fakePayBody =>
      'Waxay u eg tahay fariin bangi, laakiin waxay ka timid lambar qof. Ka hubi app-ka bangigaaga ama boorsada ka hor intaadan aaminin.';

  @override
  String get payCheck => 'Lacag bixintani ma dhab baa?';

  @override
  String get payCheckHint => 'Eeg waxa fariimahaagu muujinayaan';

  @override
  String get payOk => 'Haraagu waa isku dheelli tiran yahay';

  @override
  String get payOkBody =>
      'Waxay la socotaa fariintii ka horreysay. Waa calaamad fiican, laakiin maaha caddayn.';

  @override
  String get payOff => 'Haraagu isma waafaqsana';

  @override
  String get payOffBody =>
      'Lama socoto fariintii ka horreysay. Fariin baa laga yaabaa inay maqan tahay, ama tani waa been.';

  @override
  String get payUnknown => 'Kise ma sheegi karo';

  @override
  String get payUnknownBody =>
      'Fariintan ama kuwii ka horreeyay kuma jiro haraag la isbarbar dhigo.';

  @override
  String get payShared => 'Tani kama iman SMS bangi';

  @override
  String get paySharedBody =>
      'Waxaa lagu daray qoraal lala wadaagay Kise. Qof kasta ayaa qori kara qoraal sidan ah.';

  @override
  String get payAdvice =>
      'Kahor intaadan bixin alaab ama lacag, fur app-kaaga bangiga ama boorsada oo hubi in lacagtu ku jirto. Sawir shaashad ama fariin la soo gudbiyay caddayn maaha.';

  @override
  String get linkUnknown => 'Kise ma yaqaan boggan';

  @override
  String linkUnknownBody(String site) {
    return '$site kuma jiro liiska bogagga bangiyada ee Kise. Halkaas marnaba ha ku qorin PIN-kaaga ama ereyga sirta ah.';
  }

  @override
  String get linkOpen => 'Si kastaba fur';

  @override
  String get recTitle => 'Kise wuu furi waayay diiwaankaaga';

  @override
  String get recBody =>
      'Furaha fura kuma jiro taleefankan. Tani waxay dhici kartaa dayactir ama dib u dejin kaddib. Kise wuu akhrin karaa fariimaha bangigaaga mar kale, inta kalena kayd baa soo celin kara.';

  @override
  String get recBodyRetry =>
      'Wax baa khaldamay markii la furayay. Waxba lama tirtirin. Isku day mar kale, ama marka hore dib u bilow taleefanka.';

  @override
  String get recRetry => 'Isku day mar kale';

  @override
  String get recFresh => 'Dib u bilow';

  @override
  String get recConfirm =>
      'Tani waxay ka saaraysaa diiwaanka aan la furi karin ee taleefankan, kadib Kise dib baa loo dejinayaa. Haddii kayd Google jiro, Kise ayaa kuu soo bandhigi doona dejinta kaddib.';

  @override
  String get bkPw => 'Erayga sirta ah ee kaydka';

  @override
  String get bkPwOff =>
      'Ikhtiyaari. Dariiq labaad oo aad kaydkaaga ku furto taleefan kasta';

  @override
  String get bkPwOn => 'Waa shidan yahay. Taabo si aad u beddesho';

  @override
  String get bkPwBody =>
      'Kaydka Google wuxuu sii shaqaynayaa keligiis, wax aad xusuusato ma leh. Haddii nuqulka Google soo noqon waayo, eraygan ayaa furaya faylasha kaydkaaga. Ma illowday? Halkan ka samee mid cusub goor kasta.';

  @override
  String get bkPwAsk =>
      'Geli erayga sirta ah ee kaydka ama furaha soo celinta.';

  @override
  String get bkPwWrong => 'Eraygaas ama furahaasi ma furo kaydkan.';

  @override
  String get bkKeyTitle => 'Furahaaga soo celinta';

  @override
  String get bkKeyBody =>
      'Wuxuu furayaa kaydkaaga haddii aad illowdo erayga. Qor oo meel ka fog taleefanka ku hay. Kise hal mar oo keliya ayuu muujiyaa.';

  @override
  String get bkKeySaved => 'Waan qortay';

  @override
  String get bkWho => 'Yaa furi kara kaydkayga?';

  @override
  String get bkWho1 =>
      'Faylka waa la siraa ka hor inta uusan ka bixin Kise. Qofka hela, xataa Google, wuxuu arkaa oo keliya xog aan la akhrin karin.';

  @override
  String get bkWho2 =>
      'Adigu waxaad ku furi kartaa isla akoonka Google iyo qufulkii shaashadda ee hore, ama erayga kaydka ama furaha soo celinta haddii aad dejisay.';

  @override
  String get bkWho3 =>
      'Haddii kuwaas oo dhan lumaan, cidna ma furi karto, xataa horumariyaha.';

  @override
  String get faqCodesQ =>
      'Kise ma akhriyaa OTP-gayga, PIN-kayga ama fariimahayga gaarka ah?';

  @override
  String get faqCodesA =>
      'Ogolaanshaha fariimaha Android wuxuu daboolayaa dhammaan fariimaha, markaa Kise ayaa isxaddida. Wuxuu kaydiyaa oo keliya fariimaha bangiga iyo boorsada, wuu ka boodaa koodhadhka hal mar, marnabana ma weydiiyo PIN-kaaga. Haddii digniinta khiyaanadu shidan tahay, wuxuu eegaa fariimaha cusub waxbana kama hayo. Ma laha ogolaansho internet, markaa waxa uu arko dibadda uma diri karo.';

  @override
  String get faqWhoQ =>
      'Kise ma wuxuu ka yimid bangigayga, Ethio telecom ama Bangiga Qaranka?';

  @override
  String get faqWhoA =>
      'Maya. Kise waa app madax bannaan oo koodhkiisu furan yahay oo haya diiwaankaaga. Lacag ma hayo, ma diro, mana haysto shati ama taageero ay bixiyeen. Astaamahoodu waxay muujiyaan oo keliya bangiga diiwaanku ka yimid.';

  @override
  String get faqFakeQ =>
      'Kise ma garan karaa haddii fariin lacag bixineed been tahay?';

  @override
  String get faqFakeA =>
      'Wuu kuu digi karaa, ma caddayn karo. Kise wuu digaa marka lambar qof soo diro wax u eg fariin bangi, \"Lacag bixintani ma dhab baa?\" na wuxuu hubiyaa in haraagu isku dheelli tiran yahay. App-kaaga bangiga ama boorsada oo keliya ayaa xaqiijin kara in lacagtu timid.';

  @override
  String get faqInstallQ => 'Maxaa Android iigu digayaa markaan rakibayo Kise?';

  @override
  String get faqInstallA =>
      'Android wuxuu digniintaas u muujiyaa app kasta oo aan ka iman Play Store. Kise ka soo degso oo keliya boggiisa GitHub, ha ka soo qaadan fayl Telegram lagu soo diray. Si aad u hubiso nuqulkaaga, saxiixa ku jira Dejinta > Kise ma ammaan baa? la barbar dhig kan GitHub.';

  @override
  String get faqCostQ => 'Kise lacag ma ku fadhiyaa ama ma isticmaalaa data?';

  @override
  String get faqCostA =>
      'Maya. Kise waa bilaash, xayaysiis, khidmad iyo rukun midna ma laha, wuxuuna si buuxda ugu shaqeeyaa internet la\'aan. Kaydka Google ee Android ayaa isticmaali kara Wi-Fi ama data yar, taas oo aad ka maamusho dejinta kaydka taleefanka.';

  @override
  String get faqNoSmsQ => 'Ma isticmaali karaa Kise anigoon siin fariimahayga?';

  @override
  String get faqNoSmsA =>
      'Haa. Gacanta ku dar lacagta caddaanka ah iyo bixinta, ama soo geli fayl bayaanka bangiga. Waxaad sidoo kale Kise ka joojin kartaa akhrinta hal bangi Dejinta > Bangiyada iyo boorsooyinka, ama ogolaanshaha kala noqo Android goor kasta.';

  @override
  String get faqWipeQ => 'Sideen u tirtiraa wax walba?';

  @override
  String get faqWipeA =>
      'Dejinta > Ku saabsan Kise > Tirtir xogta oo dhan waxay ka saartaa wax kasta oo Kise ku hayo taleefankan. Faylasha kaydka ee aad ku kaydisay Drive ama gal, iyo kuwa aad dhoofisay, adigaa halkaas ka tirtiraya. Fariimahaaga SMS waxay ku harayaan taleefanka.';

  @override
  String get exLockTitle => 'Ma xirnaa faylkan?';

  @override
  String get exLockBody =>
      'Qof kasta oo hela fayl aan xirnayn wuu akhriyi karaa dhammaan bixinta ku jirta. Faylka xiran waa la sireeyay, waxaana lagu furaa oo keliya erayga sirta ah ee aad doorato.';

  @override
  String get exLockYes => 'Ku xir eray sir ah';

  @override
  String get exLockNo => 'Kaydi adigoon xirin';

  @override
  String get exPw => 'Erayga sirta ah ee faylka';

  @override
  String get exPwBody =>
      'Kise ma hayo eraygan sirta ah, la\'aantiisna cidna ma furi karto faylka. Haddii aad faylka dirto, erayga si kale u sheeg, sida wicitaan taleefan.';

  @override
  String get exPwZip =>
      'Waxaa loo kaydiyaa zip xiran. Ku fur 7-Zip ama WinRAR kombiyuutarka, ama ZArchiver taleefanka.';

  @override
  String get exSaved => 'Faylka waa la keydiyay';

  @override
  String get exFailed =>
      'Kise ma xiri karin faylka, markaa waxba lama kaydin. Mar kale isku day.';

  @override
  String pwMinLength(int n) {
    return 'Isticmaal ugu yaraan $n xaraf.';
  }

  @override
  String get pwTooEasy =>
      'Si fudud ayaa loo qiyaasi karaa. Isticmaal afar ama shan eray oo aan isku xirnayn, ama Kise ha sameeyo.';

  @override
  String get pwEnglishOnly =>
      'Isticmaal xarfo Ingiriis, tirooyin iyo calaamado, si faylku ugu furmo barnaamij kasta.';

  @override
  String get bkNewKey => 'Samee fure soo celin oo cusub';

  @override
  String get bkNewKeyBody => 'Haddii qof kale uu arkay kii hore';

  @override
  String get bkNewKeyAsk =>
      'Geli erayga sirta ah ee kaydka. Kaydka laga bilaabo hadda laguma furi doono furihii hore. Nuqullada qof hore u haysto weli way furmayaan, markaa tirtir faylasha kaydka ee hore ee aadan u baahnayn.';

  @override
  String get faqLostQ =>
      'Taleefankaygii waa lumay ama waa la xaday. Maxaan sameeyaa?';

  @override
  String get faqLostA =>
      '1. Taleefan ama kombiyuutar kasta ka fur google.com/android/find oo ku gal akoonkaaga Google. Taleefanka meel fog ayaad ka xiri kartaa ama ka masixi kartaa.\n2. Shirkadda taleefanka ka codso inay xirto SIM-ka, una sheeg bangigaaga iyo boorsadaada.\n3. Xogta Kise way sirsan tahay taleefanka lumay, haddii qufulka app-ku shidan yahayna wuxuu weydiiyaa faraha ama qufulka shaashadda.\n4. Taleefankaaga cusub ku gal isla akoonka Google, ku rakib Kise oo soo celi kaydkaaga.';

  @override
  String get smsDisclosure =>
      'Kise wuxuu akhriyaa SMS-ka taleefankan ku jira si uu u helo fariimaha bangigaaga iyo boorsadaada, kadibna wuxuu u beddelaa haraa, miisaaniyad iyo warbixinno. Wuxuu sidoo kale eegaa fariimaha cusub marka ay yimaadaan, xitaa marka Kise xiran yahay, si uu kuu tuso ogeysiisyada lacagta iyo digniinaha khiyaanada. Waxba lagama diro taleefankaaga.';

  @override
  String get checkUpdatesPlay => 'Wuxuu Kise ka furayaa Google Play';

  @override
  String get privacyPolicy => 'Siyaasadda asturnaanta';

  @override
  String get privacyPolicyBody =>
      'Waxa Kise akhriyo iyo meesha ay ku jiraan. Wuxuu ka furmaa browser-kaaga';

  @override
  String get smsAgree => 'Waan oggolahay, sii wad';

  @override
  String get countJointBody =>
      'Marka la shido: lacagteeda iyo bixinteeda waxaa loo tiriyaa kuwaaga hantida, miisaaniyadda iyo warbixinnada.';

  @override
  String get apartJoint =>
      'Akoon wadaag ah oo aan la tirin weeye, markaa laguma daro wadartaada gaarka ah';

  @override
  String get unnamedBody =>
      'Fariimahani ma sheegaan cidda akoonka leh. Taabo haddii mid aanu kaaga ahayn.';

  @override
  String get unnamedWhich => 'Kee baan kaaga oo keliya ahayn?';

  @override
  String get myShare => 'Qaybtayda';

  @override
  String get myShareBody => 'Inta haraagan lagu tiriyo hantidaada guud';

  @override
  String get dropAccount => 'Ka saar oo jooji akhrinta';

  @override
  String get dropAccountBody =>
      'Asturnaanta qofka kale: Kise akoonkan way iloobaysaa';

  @override
  String get dropAccountAsk =>
      'Kise wuxuu tirtirayaa akoonkan iyo dhammaan bixintiisa, hadda ka dibna wuu ka boodayaa fariimihiisa. Fariimuhu taleefankaaga ayay ku harayaan. Si mar kale loo akhriyo: Dejinta > Akoonno.';

  @override
  String get droppedTitle => 'Akoonnada Kise uusan akhriyin';

  @override
  String get readAgain => 'Mar kale akhri';

  @override
  String get exOthers => 'Ku dar akoonnada aan kayga ahayn';

  @override
  String whoseGreets(String name) {
    return 'Fariimihiisu waxay salaamaan $name. Laguma daro wadartaada.';
  }

  @override
  String get gapTitle => 'Farqiga haraaga';

  @override
  String get gapHelp =>
      'Haraaga bangigu wuxuu isu beddelay in ka badan inta ay sharxayaan fariimaha Kise akhriyay. Haraagaagu wali waa kii bangiga; waxa maqan waa dhaqdhaqaaqa lacagta oo keliya.';

  @override
  String gapBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count farqi haraag ah ayaa jira',
      one: '1 farqi haraag ah ayaa jira',
    );
    return '$_temp0';
  }

  @override
  String gapOut(String amount) {
    return '$amount ayaa baxay fariin la\'aan';
  }

  @override
  String gapIn(String amount) {
    return '$amount ayaa soo galay fariin la\'aan';
  }

  @override
  String gapBetween(String from, String to) {
    return 'Inta u dhaxaysa $from iyo $to';
  }

  @override
  String get gapWhyCash =>
      'Waxay u badan tahay lacag ATM laga soo saaray ama kaar lagu bixiyay.';

  @override
  String get gapWhyUnread =>
      'Maalmahaas waxaa jirta fariin Kise akhriyi waayay; waxay noqon kartaa tan.';

  @override
  String gapWhyOwn(String account) {
    return 'Isla lacagtaas ayaa ka dhaqaaqday koontadaada $account.';
  }

  @override
  String gapWhyDoubled(String amount) {
    return 'Kise wuxuu tiriyay $amount oo aan beddelin haraaga bangiga. Waxaa laga yaabaa in laba jeer la tiriyay.';
  }

  @override
  String gapWhyTurned(String amount) {
    return '$amount waxay u muuqataa in si khaldan loo diiwaangeliyay: soo gal halkii bax, ama bax halkii soo gal.';
  }

  @override
  String get gapWhyOther =>
      'Waxaa laga yaabaa fariin aan soo gaadhin taleefankan.';

  @override
  String get gapCash => 'Waa lacag caddaan ah';

  @override
  String get gapFee => 'Waa khidmad bangi';

  @override
  String get gapSpent => 'Wax aan bixiyay';

  @override
  String get gapGot => 'Lacag aan helay';

  @override
  String get gapInterest => 'Dulsaar ama faa\'iido';

  @override
  String get gapOwn => 'Koontooyinkayga dhexdooda';

  @override
  String get gapRead => 'Eeg fariinta';

  @override
  String get gapSee => 'Eeg';

  @override
  String get gapRemove => 'Ka saar';

  @override
  String get gapTurn => 'Sax';

  @override
  String get gapOther => 'Wax kale';

  @override
  String get gapLeave => 'Iska daa';

  @override
  String get gapAdded =>
      'Waa la daray. Haddii fariinta dhabta ahi gadaal ka timaado, Kise ayaa ku beddela.';

  @override
  String get gapFixed => 'Waa la saxay';

  @override
  String gapCharges(String amount) {
    return 'U eg khidmad bangi: $amount';
  }

  @override
  String gapInterests(String amount) {
    return 'U eg dulsaar ama faa\'iido: $amount';
  }

  @override
  String gapSmall(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qadar yar oo aan fariin sharxin',
      one: '1 qadar yar oo aan fariin sharxin',
    );
    return '$_temp0';
  }

  @override
  String get gapAddAll => 'Ku dar dhammaan';

  @override
  String get balMatches => 'Waa la mid bangiga';

  @override
  String balMatchesOn(String date) {
    return 'Markii ugu dambaysay waxaa lala barbar dhigay fariinta $date';
  }

  @override
  String balDiffers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count farqi oo bangiga lala leeyahay',
      one: '1 farqi oo bangiga lala leeyahay',
    );
    return '$_temp0';
  }

  @override
  String get balDiffersBody => 'Haraagu waa kii bangiga. Eeg waxa maqan.';

  @override
  String get balStated => 'Haraaga bangiga laftiisa';

  @override
  String balStatedOn(String date) {
    return 'Fariinta $date';
  }

  @override
  String get balWorkedOut => 'Waxaa xisaabiyay Kise';

  @override
  String get balWorkedOutBody =>
      'Fariimahani ma sheegaan haraaga. Mararka qaar fiiri app-ka bangigaaga ama boorsadaada, geli waxa uu muujiyo.';

  @override
  String get balConfirm => 'Waa waqtigii la hubin lahaa haraagan';

  @override
  String get payRefBody =>
      'Lambarka macaamilku waa maalin kale oo aan ahayn tan fariinta. Waxay noqon kartaa fariin hore ama been abuur ah.';

  @override
  String get fileTitle => 'Maxaa loo bixiyay kuwan?';

  @override
  String get fileHelp =>
      'Hal mar uga jawaab qof ama dukaan; Kise ayaa iskeed u kala saari doonta kuwii hore iyo kuwa soo socda.';

  @override
  String fileBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lacag-bixin oo aan qayb lahayn',
      one: '1 lacag-bixin oo aan qayb lahayn',
    );
    return '$_temp0';
  }

  @override
  String fileMonthly(String amount) {
    return '$amount bil kasta. Ma kiro baa?';
  }

  @override
  String filePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lacag-bixin',
      one: '1 lacag-bixin',
    );
    return '$_temp0';
  }

  @override
  String get fileOther => 'Wax kale';

  @override
  String get fileLeave => 'Sidaas ha ahaado';

  @override
  String get fileDone => 'Wax walba qayb bay leeyihiin';

  @override
  String get fileNoName => 'Lacag-bixin aan magac lahayn';

  @override
  String fileAlso(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lacag-bixin oo kale oo $name ah sidoo kale waa la kala saaray',
      one: '1 lacag-bixin kale oo $name ah sidoo kale waa la kala saaray',
      zero: 'Hadda kadib sidaas ayaa loo kala saari doonaa $name',
    );
    return '$_temp0';
  }
}
