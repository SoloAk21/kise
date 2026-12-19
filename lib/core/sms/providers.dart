/// Known Ethiopian banks, microfinance institutions and wallets and the SMS sender IDs they use,
/// plus insurers, public bodies and payment services Kise recognises as payees (see
/// docs/INSTITUTIONS.md for the National Bank of Ethiopia lists these come from).
///
/// Only messages whose sender matches one of these IDs are ever read or parsed.
/// Personal phone numbers never match, so private conversations are not touched.
library;

/// What an institution is. Only banks, microfinance institutions and wallets hold the person's
/// money: their messages become accounts and transactions. The others are payees: a payment to
/// them shows their logo and lands in the right category, and their messages are never counted
/// (the bank or wallet that paid already sent one).
enum ProviderKind { bank, microfinance, wallet, insurance, government, gateway }

class Provider {
  const Provider(
    this.id,
    this.name,
    this.nameAm,
    this.senders,
    this.color, {
    bool isWallet = false,
    ProviderKind? kind,
    String? short,
    String? shortAm,
    this.category,
    this.match = const [],
  }) : kind = kind ?? (isWallet ? ProviderKind.wallet : ProviderKind.bank),
       _short = short,
       _shortAm = shortAm;
  final ProviderKind kind;

  /// Built-in category a payment to this payee belongs to ("Insurance"), or null.
  final String? category;

  /// Extra lower-case names it goes by in payment messages ("ethiopian electric", "eeu").
  final List<String> match;
  final String id;

  /// Official full name ("Commercial Bank of Ethiopia"), for accessibility and the account page.
  final String name;
  final String nameAm;
  final String? _short;
  final String? _shortAm;

  /// The name people use ("CBE", "Telebirr"): shown everywhere in lists, alerts and labels.
  String get short => _short ?? name;
  String get shortAm => _shortAm ?? nameAm;

  /// Normalised sender IDs (lower case, no spaces, dashes or underscores).
  final List<String> senders;
  final int color;
  bool get isWallet => kind == ProviderKind.wallet;
  bool get holdsMoney => kind == ProviderKind.bank || kind == ProviderKind.microfinance || isWallet;
}

const providers = <Provider>[
  Provider(
    'cbe',
    'Commercial Bank of Ethiopia',
    'የኢትዮጵያ ንግድ ባንክ',
    ['cbe', 'cbebank', '889'],
    0xFF6A1B9A,
    short: 'CBE',
    shortAm: 'ንግድ ባንክ',
  ),
  Provider('telebirr', 'Telebirr', 'ቴሌብር', ['127', 'telebirr', '+251127', 'unknown127'], 0xFF0D8ABC, isWallet: true),
  Provider('cbebirr', 'CBE Birr', 'ሲቢኢ ብር', ['cbebirr'], 0xFF8E24AA, isWallet: true),
  Provider(
    'boa',
    'Bank of Abyssinia',
    'አቢሲኒያ ባንክ',
    ['boa', 'abyssinia', 'bankofabyssinia', 'boabank'],
    0xFFC9A227,
    short: 'BoA',
  ),
  Provider('awash', 'Awash Bank', 'አዋሽ ባንክ', ['awash', 'awashbank'], 0xFF1E3A8A),
  Provider('dashen', 'Dashen Bank', 'ዳሽን ባንክ', ['dashen', 'dashenbank', 'dbsuperapp'], 0xFF0B5394),
  Provider('mpesa', 'M-PESA', 'ኤም-ፔሳ', ['mpesa', 'mpesaet'], 0xFF2E7D32, isWallet: true),
  Provider('zemen', 'Zemen Bank', 'ዘመን ባንክ', ['zemen', 'zemenbank'], 0xFFB71C1C),
  Provider('wegagen', 'Wegagen Bank', 'ወጋገን ባንክ', ['wegagen', 'wegagenbank'], 0xFFEF6C00),
  Provider(
    'coop',
    'Cooperative Bank of Oromia',
    'የኦሮሚያ ህብረት ስራ ባንክ',
    ['coop', 'coopbank', 'coopbankoromia', 'cbo'],
    0xFF00897B,
    short: 'Coopbank',
    shortAm: 'ህብረት ስራ ባንክ',
  ),
  Provider('hibret', 'Hibret Bank', 'ህብረት ባንክ', ['hibret', 'hibretbank', 'unitedbank', '8818'], 0xFF283593),
  Provider('abay', 'Abay Bank', 'አባይ ባንክ', ['abay', 'abaybank'], 0xFF0277BD),
  Provider('enat', 'Enat Bank', 'እናት ባንክ', ['enat', 'enatbank'], 0xFFAD1457),
  Provider('nib', 'Nib Bank', 'ንብ ባንክ', ['nib', 'nibbank'], 0xFFF9A825),
  Provider('berhan', 'Berhan Bank', 'ብርሃን ባንክ', ['berhan', 'berhanbank'], 0xFF5D4037),
  Provider('bunna', 'Bunna Bank', 'ቡና ባንክ', ['bunna', 'bunnabank'], 0xFF4E342E),
  Provider('amhara', 'Amhara Bank', 'አማራ ባንክ', ['amhara', 'amharabank'], 0xFF1565C0),
  Provider('oromia', 'Oromia Bank', 'ኦሮሚያ ባንክ', ['oromia', 'oromiabank', 'oib'], 0xFF2E7D32),
  Provider('siinqee', 'Siinqee Bank', 'ሲንቄ ባንክ', ['siinqee', 'siinqeebank'], 0xFF6D4C41),
  Provider('ahadu', 'Ahadu Bank', 'አሐዱ ባንክ', ['ahadu', 'ahadubank'], 0xFF00695C),
  Provider('hijra', 'Hijra Bank', 'ሂጅራ ባንክ', ['hijra', 'hijrabank'], 0xFF33691E),
  Provider('tsehay', 'Tsehay Bank', 'ፀሐይ ባንክ', ['tsehay', 'tsehaybank'], 0xFFFF8F00),
  Provider(
    'global',
    'Global Bank Ethiopia',
    'ግሎባል ባንክ',
    ['globalbank', 'gbe', 'dgb'],
    0xFF37474F,
    short: 'Global Bank',
  ),
  Provider('gadaa', 'Gadaa Bank', 'ጋዳ ባንክ', ['gadaa', 'gadaabank'], 0xFF558B2F),
  Provider('zamzam', 'Zamzam Bank', 'ዘምዘም ባንክ', ['zamzam', 'zamzambank'], 0xFF00838F),
  Provider(
    'ebirr',
    'Ebirr',
    'ኢብር',
    ['ebirr', 'kaafi', 'coopay', 'coopayebirr', '836', '602'],
    0xFF7CB342,
    isWallet: true,
  ),
  Provider('apollo', 'Apollo', 'አፖሎ', ['apollo'], 0xFFFFB300, isWallet: true),
  Provider('anbesa', 'Anbesa Bank', 'አንበሳ ባንክ', ['anbesa', 'anbesabank', 'lib', 'lionbank'], 0xFF8D6E63),
  Provider('addis', 'Addis Bank', 'አዲስ ባንክ', ['addisbank', 'addisinternational'], 0xFF3949AB),
  Provider('siket', 'Siket Bank', 'ሲኬት ባንክ', ['siket', 'siketbank'], 0xFF00796B),
  Provider(
    'gohbetoch',
    'Goh Betoch Bank',
    'ጎህ ቤቶች ባንክ',
    ['gohbank', 'gohbetoch', 'gohbetochbank'],
    0xFF6D4C41,
    short: 'Goh Betoch',
  ),
  Provider('rammis', 'Rammis Bank', 'ራሚስ ባንክ', ['rammis', 'rammisbank'], 0xFF00838F),
  Provider('sidama', 'Sidama Bank', 'ሲዳማ ባንክ', ['sidama', 'sidamabank'], 0xFF2E7D32),
  Provider('omo', 'Omo Bank', 'ኦሞ ባንክ', ['omobank'], 0xFF1565C0),
  Provider('shabelle', 'Shabelle Bank', 'ሸበሌ ባንክ', ['shabelle', 'shabelleba', 'shabellebank'], 0xFF0277BD),
  Provider('tsedey', 'Tsedey Bank', 'ፀደይ ባንክ', ['tsedey', 'tsedeybank'], 0xFF558B2F),
  Provider('halalpay', 'HalalPay', 'ሀላል ፔይ', ['halalpay'], 0xFF43A047, isWallet: true),
  Provider(
    'visionfund',
    'VisionFund Microfinance',
    'ቪዥን ፈንድ ማይክሮፋይናንስ',
    ['visionfund', 'visionfundmfi'],
    0xFFE65100,
    kind: ProviderKind.microfinance,
    short: 'VisionFund',
    shortAm: 'ቪዥን ፈንድ',
  ),
  Provider(
    'dbe',
    'Development Bank of Ethiopia',
    'የኢትዮጵያ ልማት ባንክ',
    ['dbe', 'dbebank'],
    0xFF1B5E20,
    short: 'DBE',
    shortAm: 'ልማት ባንክ',
  ),
  Provider('kacha', 'Kacha', 'ቃጫ', ['kacha', 'kachadfs', 'kachawallet'], 0xFF00897B, isWallet: true),
  Provider(
    'yaya',
    'YaYa Wallet',
    'ያያ ዋሌት',
    ['yaya', 'yayawallet'],
    0xFF5E35B1,
    isWallet: true,
    short: 'YaYa',
    shortAm: 'ያያ',
  ),
  Provider('vitabirr', 'Vitabirr', 'ቪታብር', ['vitabirr'], 0xFF00796B, isWallet: true),
  Provider('tolopay', 'ToloPay', 'ቶሎ ፔይ', ['tolopay'], 0xFFF57C00, isWallet: true),
  ...microfinance,
];

/// Microfinance institutions licensed by the National Bank of Ethiopia. Names that are common words
/// ("Peace", "Sheger") are matched only with "MFI" after them, so a radio station or shop of the
/// same name is never read as one.
const microfinance = <Provider>[
  Provider(
    'adaday',
    'Adaday Microfinance',
    'አዳዳይ ማይክሮፋይናንስ',
    ['adaday', 'adadaymfi'],
    0xFF00695C,
    kind: ProviderKind.microfinance,
    short: 'Adaday MFI',
    shortAm: 'አዳዳይ',
  ),
  Provider(
    'afar',
    'Afar Microfinance',
    'አፋር ማይክሮፋይናንስ',
    ['afarmfi', 'afarmicrofinance'],
    0xFF6A1B9A,
    kind: ProviderKind.microfinance,
    short: 'Afar MFI',
    shortAm: 'አፋር',
  ),
  Provider(
    'avfs',
    'Africa Village Financial Services',
    'አፍሪካ ቪሌጅ ማይክሮፋይናንስ',
    ['avfs', 'africavillage', 'avfsmfi'],
    0xFF1565C0,
    kind: ProviderKind.microfinance,
    short: 'AVFS MFI',
    shortAm: 'አፍሪካ ቪሌጅ',
  ),
  Provider(
    'aggar',
    'Aggar Microfinance',
    'አግአር ማይክሮፋይናንስ',
    ['aggar', 'aggarmfi'],
    0xFFEF6C00,
    kind: ProviderKind.microfinance,
    short: 'Aggar MFI',
    shortAm: 'አግአር',
  ),
  Provider(
    'akufada',
    'Akufada Microfinance',
    'አኩፋዳ ማይክሮፋይናንስ',
    ['akufada', 'akufadamfi'],
    0xFF2E7D32,
    kind: ProviderKind.microfinance,
    short: 'Akufada MFI',
    shortAm: 'አኩፋዳ',
  ),
  Provider(
    'amal',
    'Amal Microfinance',
    'አማል ማይክሮፋይናንስ',
    ['amalmfi', 'amalmicrofinance'],
    0xFFAD1457,
    kind: ProviderKind.microfinance,
    short: 'Amal MFI',
    shortAm: 'አማል',
  ),
  Provider(
    'awraamba',
    'Awra Amba Microfinance',
    'አውራ አምባ ማይክሮፋይናንስ',
    ['awraamba', 'awraambamfi'],
    0xFF4E342E,
    kind: ProviderKind.microfinance,
    short: 'Awra Amba MFI',
    shortAm: 'አውራ አምባ',
  ),
  Provider(
    'bgmfi',
    'Benishangul-Gumuz Microfinance',
    'ቤንሻንጉል ጉሙዝ ማይክሮፋይናንስ',
    ['bgmfi', 'benishangul'],
    0xFF00838F,
    kind: ProviderKind.microfinance,
    short: 'Benishangul-Gumuz MFI',
    shortAm: 'ቤንሻንጉል ጉሙዝ',
  ),
  Provider(
    'bilale',
    'Bilale Microfinance',
    'ቢላሌ ማይክሮፋይናንስ',
    ['bilale', 'bilalemfi'],
    0xFF283593,
    kind: ProviderKind.microfinance,
    short: 'Bilale MFI',
    shortAm: 'ቢላሌ',
  ),
  Provider(
    'binget',
    'Binget Microfinance',
    'ቢንጌት ማይክሮፋይናንስ',
    ['binget', 'bingetmfi'],
    0xFF558B2F,
    kind: ProviderKind.microfinance,
    short: 'Binget MFI',
    shortAm: 'ቢንጌት',
  ),
  Provider(
    'buusaa',
    'Buusaa Gonofaa Microfinance',
    'ቡሳ ጎኖፋ ማይክሮፋይናንስ',
    ['buusaa', 'buusaagonofaa'],
    0xFFC62828,
    kind: ProviderKind.microfinance,
    short: 'Buusaa Gonofaa MFI',
    shortAm: 'ቡሳ ጎኖፋ',
  ),
  Provider(
    'debo',
    'Debo Microfinance',
    'ደቦ ማይክሮፋይናንስ',
    ['debomfi', 'debomicrofinance'],
    0xFF37474F,
    kind: ProviderKind.microfinance,
    short: 'Debo MFI',
    shortAm: 'ደቦ',
  ),
  Provider(
    'dedebit',
    'Dedebit Microfinance',
    'ደደቢት ማይክሮፋይናንስ',
    ['dedebit', 'decsi'],
    0xFF00695C,
    kind: ProviderKind.microfinance,
    short: 'Dedebit MFI',
    shortAm: 'ደደቢት',
  ),
  Provider(
    'digaf',
    'Digaf Microfinance',
    'ድጋፍ ማይክሮፋይናንስ',
    ['digafmfi', 'digafmicrofinance'],
    0xFF6A1B9A,
    kind: ProviderKind.microfinance,
    short: 'Digaf MFI',
    shortAm: 'ድጋፍ',
  ),
  Provider(
    'dire',
    'Dire Microfinance',
    'ድሬ ማይክሮፋይናንስ',
    ['diremfi', 'diremicrofinance'],
    0xFF1565C0,
    kind: ProviderKind.microfinance,
    short: 'Dire MFI',
    shortAm: 'ድሬ',
  ),
  Provider(
    'dynamic',
    'Dynamic Microfinance',
    'ዳይናሚክ ማይክሮፋይናንስ',
    ['dynamicmfi', 'dynamicmicrofinance'],
    0xFFEF6C00,
    kind: ProviderKind.microfinance,
    short: 'Dynamic MFI',
    shortAm: 'ዳይናሚክ',
  ),
  Provider(
    'eshet',
    'Eshet Microfinance',
    'እሸት ማይክሮፋይናንስ',
    ['eshetmfi', 'eshetmicrofinance'],
    0xFF2E7D32,
    kind: ProviderKind.microfinance,
    short: 'Eshet MFI',
    shortAm: 'እሸት',
  ),
  Provider(
    'elsabi',
    'Elsabi Microfinance',
    'ኤልሳቢ ማይክሮፋይናንስ',
    ['elsabi', 'elsabimfi'],
    0xFFAD1457,
    kind: ProviderKind.microfinance,
    short: 'Elsabi MFI',
    shortAm: 'ኤልሳቢ',
  ),
  Provider(
    'gogiba',
    'Gogiba Microfinance',
    'ጎጊባ ማይክሮፋይናንስ',
    ['gogiba', 'gogibamfi'],
    0xFF4E342E,
    kind: ProviderKind.microfinance,
    short: 'Gogiba MFI',
    shortAm: 'ጎጊባ',
  ),
  Provider(
    'gambella',
    'Gambella Microfinance',
    'ጋምቤላ ማይክሮፋይናንስ',
    ['gambellamfi', 'gambellamicrofinance'],
    0xFF00838F,
    kind: ProviderKind.microfinance,
    short: 'Gambella MFI',
    shortAm: 'ጋምቤላ',
  ),
  Provider(
    'gasha',
    'Gasha Microfinance',
    'ጋሻ ማይክሮፋይናንስ',
    ['gashamfi', 'gashamicrofinance'],
    0xFF283593,
    kind: ProviderKind.microfinance,
    short: 'Gasha MFI',
    shortAm: 'ጋሻ',
  ),
  Provider(
    'grand',
    'Grand Microfinance',
    'ግራንድ ማይክሮፋይናንስ',
    ['grandmfi', 'grandmicrofinance'],
    0xFF558B2F,
    kind: ProviderKind.microfinance,
    short: 'Grand MFI',
    shortAm: 'ግራንድ',
  ),
  Provider(
    'harar',
    'Harar Microfinance',
    'ሐረር ማይክሮፋይናንስ',
    ['hararmfi', 'hararmicrofinance'],
    0xFFC62828,
    kind: ProviderKind.microfinance,
    short: 'Harar MFI',
    shortAm: 'ሐረር',
  ),
  Provider(
    'harbu',
    'Harbu Microfinance',
    'ሀርቡ ማይክሮፋይናንስ',
    ['harbu', 'harbumfi'],
    0xFF37474F,
    kind: ProviderKind.microfinance,
    short: 'Harbu MFI',
    shortAm: 'ሀርቡ',
  ),
  Provider(
    'kebronhill',
    'KebronHill Microfinance',
    'ኬብሮን ሂል ማይክሮፋይናንስ',
    ['kebronhill', 'kebronhillmfi'],
    0xFF00695C,
    kind: ProviderKind.microfinance,
    short: 'KebronHill MFI',
    shortAm: 'ኬብሮን ሂል',
  ),
  Provider(
    'kendil',
    'Kendil Microfinance',
    'ቀንዲል ማይክሮፋይናንስ',
    ['kendil', 'kendilmfi'],
    0xFF6A1B9A,
    kind: ProviderKind.microfinance,
    short: 'Kendil MFI',
    shortAm: 'ቀንዲል',
  ),
  Provider(
    'kershi',
    'Kershi Microfinance',
    'ቀርሺ ማይክሮፋይናንስ',
    ['kershimfi', 'kershimicrofinance'],
    0xFF1565C0,
    kind: ProviderKind.microfinance,
    short: 'Kershi MFI',
    shortAm: 'ቀርሺ',
  ),
  Provider(
    'lefayeda',
    'Lefayeda Microfinance',
    'ለፋየዳ ማይክሮፋይናንስ',
    ['lefayeda', 'lefayedamfi'],
    0xFFEF6C00,
    kind: ProviderKind.microfinance,
    short: 'Lefayeda MFI',
    shortAm: 'ለፋየዳ',
  ),
  Provider(
    'lideta',
    'Lideta Microfinance',
    'ልደታ ማይክሮፋይናንስ',
    ['lidetamfi', 'lidetamicrofinance'],
    0xFF2E7D32,
    kind: ProviderKind.microfinance,
    short: 'Lideta MFI',
    shortAm: 'ልደታ',
  ),
  Provider(
    'liyu',
    'Liyu Microfinance',
    'ልዩ ማይክሮፋይናንስ',
    ['liyumfi', 'liyumicrofinance'],
    0xFFAD1457,
    kind: ProviderKind.microfinance,
    short: 'Liyu MFI',
    shortAm: 'ልዩ',
  ),
  Provider(
    'marchiwa',
    'Marchiwa Microfinance',
    'መርቺዋ ማይክሮፋይናንስ',
    ['marchiwa', 'marchiwamfi'],
    0xFF4E342E,
    kind: ProviderKind.microfinance,
    short: 'Marchiwa MFI',
    shortAm: 'መርቺዋ',
  ),
  Provider(
    'mefthe',
    'Mefthe Microfinance',
    'መፍትሔ ማይክሮፋይናንስ',
    ['mefthe', 'mefthemfi'],
    0xFF00838F,
    kind: ProviderKind.microfinance,
    short: 'Mefthe MFI',
    shortAm: 'መፍትሔ',
  ),
  Provider(
    'meklit',
    'Meklit Microfinance',
    'መክሊት ማይክሮፋይናንስ',
    ['meklitmfi', 'meklitmicrofinance'],
    0xFF283593,
    kind: ProviderKind.microfinance,
    short: 'Meklit MFI',
    shortAm: 'መክሊት',
  ),
  Provider(
    'metemamen',
    'Metemamen Microfinance',
    'መተማመን ማይክሮፋይናንስ',
    ['metemamen', 'metemamenmfi'],
    0xFF558B2F,
    kind: ProviderKind.microfinance,
    short: 'Metemamen MFI',
    shortAm: 'መተማመን',
  ),
  Provider(
    'midregeez',
    'Midre-Geez Microfinance',
    'ምድረ ግዕዝ ማይክሮፋይናንስ',
    ['midregeez', 'midregeezmfi'],
    0xFFC62828,
    kind: ProviderKind.microfinance,
    short: 'Midre-Geez MFI',
    shortAm: 'ምድረ ግዕዝ',
  ),
  Provider(
    'neo',
    'Neo Microfinance',
    'ኒዮ ማይክሮፋይናንስ',
    ['neomfi', 'neomicrofinance'],
    0xFF37474F,
    kind: ProviderKind.microfinance,
    short: 'Neo MFI',
    shortAm: 'ኒዮ',
  ),
  Provider(
    'nisir',
    'Nisir Microfinance',
    'ንስር ማይክሮፋይናንስ',
    ['nisirmfi', 'nisirmicrofinance'],
    0xFF00695C,
    kind: ProviderKind.microfinance,
    short: 'Nisir MFI',
    shortAm: 'ንስር',
  ),
  Provider(
    'onemfi',
    'ONE Microfinance',
    'ዋን ማይክሮፋይናንስ',
    ['onemfi', 'onemicrofinance'],
    0xFF6A1B9A,
    kind: ProviderKind.microfinance,
    short: 'ONE MFI',
    shortAm: 'ዋን',
  ),
  Provider(
    'peace',
    'Peace Microfinance',
    'ፒስ ማይክሮፋይናንስ',
    ['peacemfi', 'peacemicrofinance'],
    0xFF1565C0,
    kind: ProviderKind.microfinance,
    short: 'Peace MFI',
    shortAm: 'ፒስ',
  ),
  Provider(
    'rama',
    'Rama Microfinance',
    'ራማ ማይክሮፋይናንስ',
    ['ramamfi', 'ramamicrofinance'],
    0xFFEF6C00,
    kind: ProviderKind.microfinance,
    short: 'Rama MFI',
    shortAm: 'ራማ',
  ),
  Provider(
    'rays',
    'Rays Microfinance',
    'ሬይስ ማይክሮፋይናንስ',
    ['raysmfi', 'raysmicrofinance'],
    0xFF2E7D32,
    kind: ProviderKind.microfinance,
    short: 'Rays MFI',
    shortAm: 'ሬይስ',
  ),
  Provider(
    'sahal',
    'Sahal Microfinance',
    'ሳሃል ማይክሮፋይናንስ',
    ['sahalmfi', 'sahalmicrofinance'],
    0xFFAD1457,
    kind: ProviderKind.microfinance,
    short: 'Sahal MFI',
    shortAm: 'ሳሃል',
  ),
  Provider(
    'semien',
    'Semien Microfinance',
    'ሰሜን ማይክሮፋይናንስ',
    ['semienmfi', 'semienmicrofinance'],
    0xFF4E342E,
    kind: ProviderKind.microfinance,
    short: 'Semien MFI',
    shortAm: 'ሰሜን',
  ),
  Provider(
    'sheger',
    'Sheger Microfinance',
    'ሸገር ማይክሮፋይናንስ',
    ['shegermfi', 'shegermicrofinance'],
    0xFF00838F,
    kind: ProviderKind.microfinance,
    short: 'Sheger MFI',
    shortAm: 'ሸገር',
  ),
  Provider(
    'tana',
    'Tana Microfinance',
    'ጣና ማይክሮፋይናንስ',
    ['tanamfi', 'tanamicrofinance'],
    0xFF283593,
    kind: ProviderKind.microfinance,
    short: 'Tana MFI',
    shortAm: 'ጣና',
  ),
  Provider(
    'tesfa',
    'Tesfa Microfinance',
    'ተስፋ ማይክሮፋይናንስ',
    ['tesfamfi', 'tesfamicrofinance'],
    0xFF558B2F,
    kind: ProviderKind.microfinance,
    short: 'Tesfa MFI',
    shortAm: 'ተስፋ',
  ),
  Provider(
    'tirit',
    'Tirit Microfinance',
    'ጥሪት ማይክሮፋይናንስ',
    ['tirit', 'tiritmfi'],
    0xFFC62828,
    kind: ProviderKind.microfinance,
    short: 'Tirit MFI',
    shortAm: 'ጥሪት',
  ),
  Provider(
    'torban',
    'Torban Microfinance',
    'ቶርባን ማይክሮፋይናንስ',
    ['torban', 'torbanmfi'],
    0xFF37474F,
    kind: ProviderKind.microfinance,
    short: 'Torban MFI',
    shortAm: 'ቶርባን',
  ),
  Provider(
    'wasasa',
    'Wasasa Microfinance',
    'ዋሳሳ ማይክሮፋይናንስ',
    ['wasasa', 'wasasamfi'],
    0xFF00695C,
    kind: ProviderKind.microfinance,
    short: 'Wasasa MFI',
    shortAm: 'ዋሳሳ',
  ),
  Provider(
    'yegna',
    'Yegna Microfinance',
    'የኛ ማይክሮፋይናንስ',
    ['yegnamfi', 'yegnamicrofinance'],
    0xFF6A1B9A,
    kind: ProviderKind.microfinance,
    short: 'Yegna MFI',
    shortAm: 'የኛ',
  ),
  Provider(
    'yemsirach',
    'Yemsirach Microfinance',
    'የምስራች ማይክሮፋይናንስ',
    ['yemsirach', 'yemsirachmfi'],
    0xFF1565C0,
    kind: ProviderKind.microfinance,
    short: 'Yemsirach MFI',
    shortAm: 'የምስራች',
  ),
  Provider(
    'kefita',
    'Kefita Microfinance',
    'ከፍታ ማይክሮፋይናንስ',
    ['kefitamfi', 'kefitamicrofinance'],
    0xFFEF6C00,
    kind: ProviderKind.microfinance,
    short: 'Kefita MFI',
    shortAm: 'ከፍታ',
  ),
  Provider(
    'yeshewabirhan',
    'Yeshewabirhan Microfinance',
    'የሸዋ ብርሃን ማይክሮፋይናንስ',
    ['yeshewabirhan', 'yeshewabirhanmfi'],
    0xFF2E7D32,
    kind: ProviderKind.microfinance,
    short: 'Yeshewabirhan MFI',
    shortAm: 'የሸዋ ብርሃን',
  ),
];

/// Payees Kise recognises but never reads as accounts: insurers, public bodies and payment
/// services. A payment whose payee matches one shows its logo and goes to its category.
const payees = <Provider>[
  Provider(
    'eic',
    'Ethiopian Insurance Corporation',
    'የኢትዮጵያ መድን ድርጅት',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    short: 'EIC',
    shortAm: 'ኢትዮጵያ መድን',
    match: ['ethiopian insurance', 'eic'],
  ),
  Provider(
    'nice',
    'National Insurance Company of Ethiopia',
    'ናሽናል ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    short: 'NICE',
    shortAm: 'ናሽናል ኢንሹራንስ',
    match: ['national insurance'],
  ),
  Provider(
    'awashins',
    'Awash Insurance',
    'አዋሽ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['awash insurance'],
  ),
  Provider(
    'africains',
    'Africa Insurance',
    'አፍሪካ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['africa insurance'],
  ),
  Provider(
    'nyala',
    'Nyala Insurance',
    'ንያላ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['nyala insurance', 'nyala'],
  ),
  Provider(
    'nile',
    'Nile Insurance',
    'ናይል ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['nile insurance'],
  ),
  Provider(
    'globalins',
    'Global Insurance',
    'ግሎባል ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['global insurance'],
  ),
  // United Insurance now trades as Hibret Insurance (unic-ethiopia.com moved to hibretinsurance.com).
  Provider(
    'united',
    'Hibret Insurance',
    'ኅብረት ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['hibret insurance', 'united insurance'],
  ),
  Provider(
    'nibins',
    'Nib Insurance',
    'ንብ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['nib insurance'],
  ),
  Provider(
    'lion',
    'Lion Insurance',
    'አንበሳ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['lion insurance'],
  ),
  Provider(
    'elig',
    'Ethio-Life & General Insurance',
    'ኢትዮ ላይፍ ኤንድ ጀነራል ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    short: 'Ethio Life',
    shortAm: 'ኢትዮ ላይፍ',
    match: ['ethio life', 'ethio-life', 'elig'],
  ),
  Provider(
    'oromiains',
    'Oromia Insurance',
    'ኦሮሚያ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['oromia insurance'],
  ),
  Provider(
    'abayins',
    'Abay Insurance',
    'አባይ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['abay insurance'],
  ),
  Provider(
    'berhanins',
    'Berhan Insurance',
    'ብርሃን ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['berhan insurance'],
  ),
  Provider(
    'tsehayins',
    'Tsehay Insurance',
    'ፀሐይ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['tsehay insurance'],
  ),
  Provider(
    'lucy',
    'Lucy Insurance',
    'ሉሲ ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['lucy insurance'],
  ),
  Provider(
    'bunnains',
    'Bunna Insurance',
    'ቡና ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['bunna insurance'],
  ),
  Provider(
    'zemenins',
    'Zemen Insurance',
    'ዘመን ኢንሹራንስ',
    [],
    0xFF0D47A1,
    kind: ProviderKind.insurance,
    category: 'Insurance',
    match: ['zemen insurance'],
  ),
  Provider(
    'mor',
    'Ministry of Revenues',
    'የገቢዎች ሚኒስቴር',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Taxes & fees',
    short: 'Revenue',
    shortAm: 'ገቢዎች',
    match: ['ministry of revenue', 'ministry of revenues', 'mor', 'erca', 'e-tax'],
  ),
  Provider(
    'customs',
    'Ethiopian Customs Commission',
    'የኢትዮጵያ ጉምሩክ ኮሚሽን',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Taxes & fees',
    short: 'Customs',
    shortAm: 'ጉምሩክ',
    match: ['customs'],
  ),
  Provider(
    'ics',
    'Immigration and Citizenship Service',
    'የኢሚግሬሽንና ዜግነት አገልግሎት',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Taxes & fees',
    short: 'Immigration',
    shortAm: 'ኢሚግሬሽን',
    match: ['immigration', 'passport'],
  ),
  Provider(
    'aarb',
    'Addis Ababa Revenue Bureau',
    'የአዲስ አበባ ገቢዎች ቢሮ',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Taxes & fees',
    short: 'AA Revenue',
    shortAm: 'አ.አ. ገቢዎች',
    match: ['addis ababa revenue', 'aa revenue'],
  ),
  Provider(
    'traffic',
    'Addis Ababa Traffic Management',
    'የአዲስ አበባ ትራፊክ ማኔጅመንት',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Taxes & fees',
    short: 'Traffic',
    shortAm: 'ትራፊክ',
    match: ['traffic'],
  ),
  Provider(
    'eeu',
    'Ethiopian Electric Utility',
    'የኢትዮጵያ ኤሌክትሪክ አገልግሎት',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Bills & utilities',
    short: 'EEU',
    shortAm: 'መብራት ኃይል',
    match: ['ethiopian electric', 'eeu', 'eelpa'],
  ),
  Provider(
    'aawsa',
    'Addis Ababa Water and Sewerage Authority',
    'የአዲስ አበባ ውሃና ፍሳሽ ባለስልጣን',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Bills & utilities',
    short: 'AAWSA',
    shortAm: 'ውሃና ፍሳሽ',
    match: ['aawsa', 'water and sewerage'],
  ),
  Provider(
    'ethiotelecom',
    'Ethio telecom',
    'ኢትዮ ቴሌኮም',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Airtime & internet',
    match: ['ethio telecom', 'ethiotelecom'],
  ),
  Provider(
    'pssa',
    'Public Servants Social Security',
    'የመንግሥት ሠራተኞች ማኅበራዊ ዋስትና',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: null,
    short: 'PSSSA',
    shortAm: 'ማኅበራዊ ዋስትና',
    match: ['public servants social security', 'psssa'],
  ),
  Provider(
    'poessa',
    'Private Organizations Employees Social Security',
    'የግል ድርጅት ሠራተኞች ማኅበራዊ ዋስትና',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: null,
    short: 'POESSA',
    shortAm: 'የግል ሠራተኞች ዋስትና',
    match: ['poessa', 'private organizations employees'],
  ),
  Provider(
    'ethiopost',
    'Ethiopian Postal Service',
    'የኢትዮጵያ ፖስታ አገልግሎት',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: null,
    short: 'Ethio Post',
    shortAm: 'ፖስታ',
    match: ['ethiopost', 'ethio post', 'postal service'],
  ),
  Provider(
    'ethiopian',
    'Ethiopian Airlines',
    'የኢትዮጵያ አየር መንገድ',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: 'Transport',
    shortAm: 'አየር መንገድ',
    match: ['ethiopian airlines'],
  ),
  Provider(
    'esx',
    'Ethiopian Securities Exchange',
    'የኢትዮጵያ ሰነደ መዋዕለ ንዋዮች ገበያ',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: null,
    short: 'ESX',
    shortAm: 'ESX',
    match: ['securities exchange'],
  ),
  Provider(
    'nbe',
    'National Bank of Ethiopia',
    'የኢትዮጵያ ብሔራዊ ባንክ',
    [],
    0xFF2E5E4E,
    kind: ProviderKind.government,
    category: null,
    short: 'NBE',
    shortAm: 'ብሔራዊ ባንክ',
    match: ['national bank of ethiopia'],
  ),
  Provider('chapa', 'Chapa', 'ቻፓ', [], 0xFF455A64, kind: ProviderKind.gateway, match: ['chapa']),
  Provider('arifpay', 'ArifPay', 'አሪፍ ፔይ', [], 0xFF455A64, kind: ProviderKind.gateway, match: ['arifpay', 'arif pay']),
  Provider(
    'santimpay',
    'SantimPay',
    'ሳንቲም ፔይ',
    [],
    0xFF455A64,
    kind: ProviderKind.gateway,
    match: ['santimpay', 'santim pay'],
  ),
  Provider(
    'addispay',
    'AddisPay',
    'አዲስ ፔይ',
    [],
    0xFF455A64,
    kind: ProviderKind.gateway,
    match: ['addispay', 'addis pay'],
  ),
  Provider(
    'yagoutpay',
    'YagoutPay',
    'ያጎት ፔይ',
    [],
    0xFF455A64,
    kind: ProviderKind.gateway,
    match: ['yagoutpay', 'yagout pay'],
  ),
  Provider('starpay', 'StarPay', 'ስታር ፔይ', [], 0xFF455A64, kind: ProviderKind.gateway, match: ['starpay', 'star pay']),
  Provider('ethswitch', 'EthSwitch', 'ኢትስዊች', [], 0xFF455A64, kind: ProviderKind.gateway, match: ['ethswitch']),
];

/// Pseudo-provider for transactions the user typed in.
const cashProvider = Provider('cash', 'Cash', 'ጥሬ ገንዘብ', [], 0xFF546E7A);

String normalizeSender(String address) => address.toLowerCase().replaceAll(RegExp(r'[\s\-_.]'), '');

/// Senders the person marked as their bank ("This is my bank"): normalised sender to provider id.
/// Filled by the app from its settings; empty in tests unless a test sets it.
final Map<String, String> customSenders = {};

/// Banks the person named themselves, for senders Kise has no entry for. Ids start with "custom:".
final Map<String, Provider> customProviders = {};

/// A bank the person named: "custom:" plus the name, so the same name always gives the same id.
Provider customProvider(String name) {
  final id = 'custom:${name.trim()}';
  return customProviders.putIfAbsent(id, () => Provider(id, name.trim(), name.trim(), const [], 0xFF546E7A));
}

/// Replaces the person's own senders, given as (sender, provider id) pairs.
void setCustomSenders(Iterable<(String, String)> pairs) {
  customSenders.clear();
  for (final (sender, id) in pairs) {
    final s = normalizeSender(sender);
    if (s.isEmpty) continue;
    if (id.startsWith('custom:')) customProvider(id.substring(7));
    customSenders[s] = id;
  }
}

Provider? providerById(String id) {
  if (id == cashProvider.id) return cashProvider;
  final known = _byId[id];
  if (known != null) return known;
  return customProviders[id] ?? (id.startsWith('custom:') ? customProvider(id.substring(7)) : null);
}

/// A provider's everyday name ("CBE", "Telebirr") in the app language; unknown ids are shown as they are.
String providerName(String id, [String lang = 'en']) {
  final p = providerById(id);
  if (p == null) return id;
  return lang == 'am' ? p.shortAm : p.short;
}

/// The official full name, for the account page and screen readers.
String providerFullName(String id, [String lang = 'en']) {
  final p = providerById(id);
  if (p == null) return id;
  return lang == 'am' ? p.nameAm : p.name;
}

/// Finds the provider for an SMS sender address, or null for anything else
/// (including every personal phone number).
/// Brands that share a bank's name but send ads, bets or shop offers, not account alerts.
final notBankSender = RegExp(r'gebeya|bet(?:ting)?$|betting|lotter|sport|games?$|promo|offer');

final _personalNumber = RegExp(r'^\+?\d{9,}$');

Provider? providerForSender(String address) {
  final s = normalizeSender(address);
  if (s.isEmpty) return null;
  // A sender the person marked as their bank wins, even one that looks like a phone number.
  final own = customSenders[s];
  if (own != null) return providerById(own);
  // Personal numbers: 09…, 07…, +2519…, 2517… with 9+ digits. Short codes like 127 are allowed.
  if (_personalNumber.hasMatch(s)) return null;
  final exact = _byAlias[s];
  if (exact != null) return exact;
  // Sender IDs such as "CBE-Alert" or "AwashBankSC": prefix match on longer aliases, but never a
  // bank's betting, lottery or shop brand ("ZemenGEBEYA", "Zemen Betting").
  if (notBankSender.hasMatch(s)) return null;
  for (final (alias, p) in _prefixAliases) {
    if (s.startsWith(alias)) return p;
  }
  return null;
}

// Lookups built once: the lists above never change while the app runs.
final Map<String, Provider> _byId = {for (final p in payees) p.id: p, for (final p in providers) p.id: p};
final Map<String, Provider> _byAlias = () {
  final m = <String, Provider>{};
  for (final p in providers) {
    for (final a in p.senders) {
      m.putIfAbsent(a, () => p);
    }
  }
  return m;
}();
final List<(String, Provider)> _prefixAliases = [
  for (final p in providers)
    for (final a in p.senders)
      if (a.length >= 4 && !RegExp(r'^\d+$').hasMatch(a)) (a, p),
];

/// The bank or wallet a piece of text is from (a shared receipt or screenshot text has no
/// sender): the provider whose name appears in it, the longest name winning ("CBE Birr" over
/// "CBE"). Cash when none does.
String detectProvider(String text) {
  final t = text.toLowerCase();
  var best = cashProvider.id;
  var bestLen = 0;
  for (final p in providers) {
    final names = {
      p.name,
      p.short,
      for (final a in p.senders)
        if (a.length >= 4 && !RegExp(r'^[\d+]+$').hasMatch(a)) a,
    };
    for (final n in names) {
      final w = n.toLowerCase();
      if (w.length <= bestLen) continue;
      if (RegExp('(^|[^a-z])${RegExp.escape(w)}(\$|[^a-z])').hasMatch(t)) {
        best = p.id;
        bestLen = w.length;
      }
    }
  }
  return best;
}

/// All aliases, passed to the native SMS reader so that it only returns bank messages.
List<String> allSenderAliases() => [for (final p in providers) ...p.senders, ...customSenders.keys];

/// Whether a message looks like a money alert: a sum written with its currency ("ETB 500",
/// "1,200 Birr", "300 ብር"), and not a code. A currency word alone is not enough: "ብር" is also
/// inside ቴሌብር, ብሔራዊ and ብርሃን, which put greetings and Fayda notices in the list to check.
///
/// It must also say that money moved, or give a balance: adverts, rates, limits and reminders name
/// sums too ("Deposit ETB 25 and earn 3%", "1 USD = 170 ETB"), and the list is for real alerts the
/// reader missed.
bool looksFinancial(String body) =>
    _sumWithCurrency.hasMatch(body) && _moneyMoved.hasMatch(body) && !_codeWords.hasMatch(body);

final _moneyMoved = RegExp(
  r'\b(?:debited|credited|transferred|transfered|received|paid|sent|deposited|withdrawn|withdrew|purchased|'
  r'bought|charged|deducted|recharged|repaid|disbursed|(?<!minimum )balance|bal|cr|dr)\b|'
  r'ተቀብለዋል|ልከዋል|ከፍለዋል|ተልኳል|ተከፍሏል|ተላልፏል|ገቢ ተደርጓል|ገቢ ሆኗል|ተቀንሷል|ወጪ ተደርጓል|ቀሪ ሂሳብ|ቀሪ ሒሳብ',
  caseSensitive: false,
);

final _sumWithCurrency = RegExp(
  r'(?<![A-Za-z\u1200-\u137F])(?:ETB|Birr|Br\.?|ብር)\s*\d|\d\s*(?:ETB|Birr|Br\b|ብር)(?![A-Za-z\u1200-\u137F])',
  caseSensitive: false,
);
final _codeWords = RegExp(
  r'\b(otp|password|passcode|verification code|activation code)\b',
  caseSensitive: false,
);

/// The insurer, public body or payment service a payee name belongs to ("NYALA INSURANCE S.C",
/// "Ethiopian Electric Utility"), or null. Whole words only, the longest name winning, so
/// "Awash Insurance" is never Awash Bank and "Nile" alone matches nothing.
Provider? payeeFor(String? name) {
  if (name == null) return null;
  final key = name.trim().toLowerCase();
  if (key.length < 3) return null;
  // Rows of a list ask for the same few names again and again: remember each answer.
  return _payeeCache.putIfAbsent(key, () {
    for (final (re, p) in _payeePatterns) {
      if (re.hasMatch(key)) return p;
    }
    return null;
  });
}

final _payeeCache = <String, Provider?>{};

/// Every payee name as one whole-word pattern, longest first, compiled once.
final List<(RegExp, Provider)> _payeePatterns = () {
  final all = <(String, Provider)>[
    for (final p in payees)
      for (final n in {p.name.toLowerCase(), ...p.match}) (n, p),
  ]..sort((a, b) => b.$1.length - a.$1.length);
  return [for (final (n, p) in all) (RegExp('(^|[^a-z])${RegExp.escape(n)}(\$|[^a-z])'), p)];
}();
