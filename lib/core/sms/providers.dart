/// Known Ethiopian banks and wallets and the SMS sender IDs they use.
///
/// Only messages whose sender matches one of these IDs are ever read or parsed.
/// Personal phone numbers never match, so private conversations are not touched.
library;

class Provider {
  const Provider(this.id, this.name, this.nameAm, this.senders, this.color,
      {this.isWallet = false, String? short, String? shortAm})
      : _short = short,
        _shortAm = shortAm;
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
  final bool isWallet;
}

const providers = <Provider>[
  Provider('cbe', 'Commercial Bank of Ethiopia', 'የኢትዮጵያ ንግድ ባንክ', ['cbe', 'cbebank', '889'], 0xFF6A1B9A,
      short: 'CBE', shortAm: 'ንግድ ባንክ'),
  Provider('telebirr', 'Telebirr', 'ቴሌብር', ['127', 'telebirr', '+251127', 'unknown127'], 0xFF0D8ABC, isWallet: true),
  Provider('cbebirr', 'CBE Birr', 'ሲቢኢ ብር', ['cbebirr'], 0xFF8E24AA, isWallet: true),
  Provider('boa', 'Bank of Abyssinia', 'አቢሲኒያ ባንክ', ['boa', 'abyssinia', 'bankofabyssinia', 'boabank'], 0xFFC9A227,
      short: 'BoA'),
  Provider('awash', 'Awash Bank', 'አዋሽ ባንክ', ['awash', 'awashbank'], 0xFF1E3A8A),
  Provider('dashen', 'Dashen Bank', 'ዳሽን ባንክ', ['dashen', 'dashenbank', 'dbsuperapp'], 0xFF0B5394),
  Provider('mpesa', 'M-PESA', 'ኤም-ፔሳ', ['mpesa', 'mpesaet'], 0xFF2E7D32, isWallet: true),
  Provider('zemen', 'Zemen Bank', 'ዘመን ባንክ', ['zemen', 'zemenbank'], 0xFFB71C1C),
  Provider('wegagen', 'Wegagen Bank', 'ወጋገን ባንክ', ['wegagen', 'wegagenbank'], 0xFFEF6C00),
  Provider('coop', 'Cooperative Bank of Oromia', 'የኦሮሚያ ህብረት ስራ ባንክ', ['coop', 'coopbank', 'coopbankoromia', 'cbo'], 0xFF00897B,
      short: 'Coopbank', shortAm: 'ህብረት ስራ ባንክ'),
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
  Provider('global', 'Global Bank Ethiopia', 'ግሎባል ባንክ', ['globalbank', 'gbe', 'dgb'], 0xFF37474F, short: 'Global Bank'),
  Provider('gadaa', 'Gadaa Bank', 'ጋዳ ባንክ', ['gadaa', 'gadaabank'], 0xFF558B2F),
  Provider('zamzam', 'Zamzam Bank', 'ዘምዘም ባንክ', ['zamzam', 'zamzambank'], 0xFF00838F),
  Provider('ebirr', 'Ebirr', 'ኢብር', ['ebirr', 'kaafi', 'coopay', 'coopayebirr', '836', '602'], 0xFF7CB342, isWallet: true),
  Provider('apollo', 'Apollo', 'አፖሎ', ['apollo'], 0xFFFFB300, isWallet: true),
  Provider('anbesa', 'Anbesa Bank', 'አንበሳ ባንክ', ['anbesa', 'anbesabank', 'lib', 'lionbank'], 0xFF8D6E63),
  Provider('addis', 'Addis Bank', 'አዲስ ባንክ', ['addisbank', 'addisinternational'], 0xFF3949AB),
  Provider('siket', 'Siket Bank', 'ሲኬት ባንክ', ['siket', 'siketbank'], 0xFF00796B),
  Provider('gohbetoch', 'Goh Betoch Bank', 'ጎህ ቤቶች ባንክ', ['gohbank', 'gohbetoch', 'gohbetochbank'], 0xFF6D4C41,
      short: 'Goh Betoch'),
  Provider('rammis', 'Rammis Bank', 'ራሚስ ባንክ', ['rammis', 'rammisbank'], 0xFF00838F),
  Provider('sidama', 'Sidama Bank', 'ሲዳማ ባንክ', ['sidama', 'sidamabank'], 0xFF2E7D32),
  Provider('omo', 'Omo Bank', 'ኦሞ ባንክ', ['omobank'], 0xFF1565C0),
  Provider('shabelle', 'Shabelle Bank', 'ሸበሌ ባንክ', ['shabelle', 'shabelleba', 'shabellebank'], 0xFF0277BD),
  Provider('tsedey', 'Tsedey Bank', 'ፀደይ ባንክ', ['tsedey', 'tsedeybank'], 0xFF558B2F),
  Provider('halalpay', 'HalalPay', 'ሀላል ፔይ', ['halalpay'], 0xFF43A047, isWallet: true),
  Provider('visionfund', 'VisionFund Microfinance', 'ቪዥን ፈንድ ማይክሮፋይናንስ', ['visionfund', 'visionfundmfi'], 0xFFE65100,
      short: 'VisionFund', shortAm: 'ቪዥን ፈንድ'),
];

/// Pseudo-provider for transactions the user typed in.
const cashProvider = Provider('cash', 'Cash', 'ጥሬ ገንዘብ', [], 0xFF546E7A);

String normalizeSender(String address) =>
    address.toLowerCase().replaceAll(RegExp(r'[\s\-_.]'), '');

/// Senders the person marked as their bank ("This is my bank"): normalised sender to provider id.
/// Filled by the app from its settings; empty in tests unless a test sets it.
final Map<String, String> customSenders = {};

/// Banks the person named themselves, for senders Kise has no entry for. Ids start with "custom:".
final Map<String, Provider> customProviders = {};

/// A bank the person named: "custom:" plus the name, so the same name always gives the same id.
Provider customProvider(String name) {
  final id = 'custom:${name.trim()}';
  return customProviders.putIfAbsent(
      id, () => Provider(id, name.trim(), name.trim(), const [], 0xFF546E7A));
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
  for (final p in providers) {
    if (p.id == id) return p;
  }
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

Provider? providerForSender(String address) {
  final s = normalizeSender(address);
  if (s.isEmpty) return null;
  // A sender the person marked as their bank wins, even one that looks like a phone number.
  final own = customSenders[s];
  if (own != null) return providerById(own);
  // Personal numbers: 09…, 07…, +2519…, 2517… with 9+ digits. Short codes like 127 are allowed.
  if (RegExp(r'^\+?\d{9,}$').hasMatch(s)) return null;
  for (final p in providers) {
    if (p.senders.contains(s)) return p;
  }
  // Sender IDs such as "CBE-Alert" or "AwashBankSC": prefix match on longer aliases, but never a
  // bank's betting, lottery or shop brand ("ZemenGEBEYA", "Zemen Betting").
  if (notBankSender.hasMatch(s)) return null;
  for (final p in providers) {
    for (final alias in p.senders) {
      if (alias.length >= 4 && !RegExp(r'^\d+$').hasMatch(alias) && s.startsWith(alias)) return p;
    }
  }
  return null;
}

/// The bank or wallet a piece of text is from (a shared receipt or screenshot text has no
/// sender): the provider whose name appears in it, the longest name winning ("CBE Birr" over
/// "CBE"). Cash when none does.
String detectProvider(String text) {
  final t = text.toLowerCase();
  var best = cashProvider.id;
  var bestLen = 0;
  for (final p in providers) {
    final names = {p.name, p.short, for (final a in p.senders) if (a.length >= 4 && !RegExp(r'^[\d+]+$').hasMatch(a)) a};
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

/// Whether a message looks like a money alert: a currency and a figure, and not a code.
bool looksFinancial(String body) =>
    RegExp(r'(ETB|birr|ብር)', caseSensitive: false).hasMatch(body) &&
    RegExp(r'\d').hasMatch(body) &&
    !RegExp(r'\b(otp|password|verification code)\b', caseSensitive: false).hasMatch(body);
