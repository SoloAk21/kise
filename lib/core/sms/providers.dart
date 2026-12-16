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
  Provider('cbe', 'Commercial Bank of Ethiopia', 'የኢትዮጵያ ንግድ ባንክ', ['cbe', 'cbebank'], 0xFF6A1B9A,
      short: 'CBE', shortAm: 'ንግድ ባንክ'),
  Provider('telebirr', 'Telebirr', 'ቴሌብር', ['127', 'telebirr'], 0xFF0D8ABC, isWallet: true),
  Provider('cbebirr', 'CBE Birr', 'ሲቢኢ ብር', ['cbebirr'], 0xFF8E24AA, isWallet: true),
  Provider('boa', 'Bank of Abyssinia', 'አቢሲኒያ ባንክ', ['boa', 'abyssinia', 'bankofabyssinia', 'boabank'], 0xFFC9A227,
      short: 'BoA'),
  Provider('awash', 'Awash Bank', 'አዋሽ ባንክ', ['awash', 'awashbank'], 0xFF1E3A8A),
  Provider('dashen', 'Dashen Bank', 'ዳሽን ባንክ', ['dashen', 'dashenbank'], 0xFF0B5394),
  Provider('mpesa', 'M-PESA', 'ኤም-ፔሳ', ['mpesa', 'mpesaet'], 0xFF2E7D32, isWallet: true),
  Provider('zemen', 'Zemen Bank', 'ዘመን ባንክ', ['zemen', 'zemenbank'], 0xFFB71C1C),
  Provider('wegagen', 'Wegagen Bank', 'ወጋገን ባንክ', ['wegagen', 'wegagenbank'], 0xFFEF6C00),
  Provider('coop', 'Cooperative Bank of Oromia', 'የኦሮሚያ ህብረት ስራ ባንክ', ['coop', 'coopbank', 'coopbankoromia'], 0xFF00897B,
      short: 'Coopbank', shortAm: 'ህብረት ስራ ባንክ'),
  Provider('hibret', 'Hibret Bank', 'ህብረት ባንክ', ['hibret', 'hibretbank'], 0xFF283593),
  Provider('abay', 'Abay Bank', 'አባይ ባንክ', ['abay', 'abaybank'], 0xFF0277BD),
  Provider('enat', 'Enat Bank', 'እናት ባንክ', ['enat', 'enatbank'], 0xFFAD1457),
  Provider('nib', 'Nib Bank', 'ንብ ባንክ', ['nib', 'nibbank'], 0xFFF9A825),
  Provider('berhan', 'Berhan Bank', 'ብርሃን ባንክ', ['berhan', 'berhanbank'], 0xFF5D4037),
  Provider('bunna', 'Bunna Bank', 'ቡና ባንክ', ['bunna', 'bunnabank'], 0xFF4E342E),
  Provider('amhara', 'Amhara Bank', 'አማራ ባንክ', ['amhara', 'amharabank'], 0xFF1565C0),
  Provider('oromia', 'Oromia Bank', 'ኦሮሚያ ባንክ', ['oromia', 'oromiabank'], 0xFF2E7D32),
  Provider('siinqee', 'Siinqee Bank', 'ሲንቄ ባንክ', ['siinqee', 'siinqeebank'], 0xFF6D4C41),
  Provider('ahadu', 'Ahadu Bank', 'አሐዱ ባንክ', ['ahadu', 'ahadubank'], 0xFF00695C),
  Provider('hijra', 'Hijra Bank', 'ሂጅራ ባንክ', ['hijra', 'hijrabank'], 0xFF33691E),
  Provider('tsehay', 'Tsehay Bank', 'ፀሐይ ባንክ', ['tsehay', 'tsehaybank'], 0xFFFF8F00),
  Provider('global', 'Global Bank Ethiopia', 'ግሎባል ባንክ', ['globalbank', 'gbe'], 0xFF37474F, short: 'Global Bank'),
  Provider('gadaa', 'Gadaa Bank', 'ጋዳ ባንክ', ['gadaa', 'gadaabank'], 0xFF558B2F),
  Provider('zamzam', 'Zamzam Bank', 'ዘምዘም ባንክ', ['zamzam', 'zamzambank'], 0xFF00838F),
  Provider('ebirr', 'Ebirr', 'ኢብር', ['ebirr', 'kaafi', 'coopay'], 0xFF7CB342, isWallet: true),
  Provider('apollo', 'Apollo', 'አፖሎ', ['apollo'], 0xFFFFB300, isWallet: true),
];

/// Pseudo-provider for transactions the user typed in.
const cashProvider = Provider('cash', 'Cash', 'ጥሬ ገንዘብ', [], 0xFF546E7A);

String normalizeSender(String address) =>
    address.toLowerCase().replaceAll(RegExp(r'[\s\-_.]'), '');

Provider? providerById(String id) {
  if (id == cashProvider.id) return cashProvider;
  for (final p in providers) {
    if (p.id == id) return p;
  }
  return null;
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
Provider? providerForSender(String address) {
  final s = normalizeSender(address);
  if (s.isEmpty) return null;
  // Personal numbers: 09…, 07…, +2519…, 2517… with 9+ digits. Short codes like 127 are allowed.
  if (RegExp(r'^\+?\d{9,}$').hasMatch(s)) return null;
  for (final p in providers) {
    if (p.senders.contains(s)) return p;
  }
  // Sender IDs such as "CBE-Alert" or "AwashBankSC": prefix match on longer aliases.
  for (final p in providers) {
    for (final alias in p.senders) {
      if (alias.length >= 4 && !RegExp(r'^\d+$').hasMatch(alias) && s.startsWith(alias)) return p;
    }
  }
  return null;
}

/// All aliases, passed to the native SMS reader so that it only returns bank messages.
List<String> allSenderAliases() => [for (final p in providers) ...p.senders];
