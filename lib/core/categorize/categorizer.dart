/// Assigns a category to a transaction: user rules first, then built-in hints.
library;

import '../model/models.dart';
import '../sms/providers.dart' show payeeFor;
import '../sms/parser.dart' show withoutInvisibles;

/// Built-in category definitions, inserted on first run.
/// (name, Amharic name, icon name, color, isIncome)
const builtinCategories = <(String, String, String, int, bool)>[
  ('Food & groceries', 'ምግብና ሸቀጥ', 'restaurant', 0xFF2F6B4F, false),
  ('Transport', 'ትራንስፖርት', 'directions_bus', 0xFF1F6FB2, false),
  ('Airtime & internet', 'የአየር ሰዓትና ኢንተርኔት', 'phone_android', 0xFF0D8ABC, false),
  ('Bills & utilities', 'ክፍያዎችና አገልግሎቶች', 'receipt_long', 0xFFE2A832, false),
  ('Rent & home', 'ኪራይና ቤት', 'home', 0xFF6D4C41, false),
  ('Health', 'ጤና', 'local_hospital', 0xFFC0392B, false),
  ('Education', 'ትምህርት', 'school', 0xFF5E35B1, false),
  ('Shopping', 'ግብይት', 'shopping_bag', 0xFFAD1457, false),
  ('Family & gifts', 'ቤተሰብና ስጦታ', 'favorite', 0xFFEF6C00, false),
  ('Transfers out', 'የተላከ ገንዘብ', 'call_made', 0xFF546E7A, false),
  ('Cash withdrawal', 'ጥሬ ገንዘብ ማውጫ', 'atm', 0xFF37474F, false),
  ('Bank fees', 'የባንክ ክፍያዎች', 'account_balance', 0xFF8D6E63, false),
  ('Salary', 'ደመወዝ', 'work', 0xFF2E7D32, true),
  ('Money received', 'የተቀበሉት ገንዘብ', 'call_received', 0xFF00897B, true),
  ('Other income', 'ሌላ ገቢ', 'savings', 0xFF558B2F, true),
  ('Car & fuel', 'መኪናና ነዳጅ', 'local_gas_station', 0xFF455A64, false),
  ('Charity & faith', 'ምጽዋትና እምነት', 'church', 0xFF7B1FA2, false),
  ('Insurance', 'ኢንሹራንስ', 'shield', 0xFF0D47A1, false),
  ('Taxes & fees', 'ግብርና የመንግሥት ክፍያዎች', 'gavel', 0xFF5D4037, false),
  ('Other spending', 'ሌላ ወጪ', 'more_horiz', 0xFF78909C, false),
  ('Loan repayment', 'የብድር ክፍያ', 'credit_score', 0xFF6A1B9A, false),
  ('Loan received', 'የተገኘ ብድር', 'request_quote', 0xFF4527A0, true),
];

/// Keyword hints mapped to built-in category names. Matched case-insensitively as whole
/// words against the counterparty and the message text ("rent" must not match "current").
const _hints = <String, List<String>>{
  'Airtime & internet': [
    'ethio telecom',
    'ethiotelecom',
    'safaricom',
    'airtime',
    'data package',
    'recharg',
    'packages',
    'package',
    'bundle',
    'postpaid',
    'prepaid',
    'wifi',
    'internet',
    'የአየር ሰዓት',
  ],
  'Car & fuel': [
    'fuel',
    'petrol',
    'benzine',
    'benzene',
    'diesel',
    'total energies',
    'totalenergies',
    'oil libya',
    'ola energy',
    'noc',
    'nile petroleum',
    'yetebaberut',
    'gas station',
    'parking',
    'car wash',
    'garage',
    'spare parts',
    'tyre',
    'tire',
    'ቤንዚን',
    'ነዳጅ',
    'ናፍጣ',
  ],
  'Transport': [
    'ride',
    'feres',
    'zayride',
    'taxi',
    'yango',
    'ethiopian airlines',
    'airline',
    'bus ticket',
    'selam bus',
    'sky bus',
    'golden bus',
    'abay bus',
    'light rail',
    'ትራንስፖርት',
    'ታክሲ',
  ],
  'Charity & faith': [
    'church',
    'mosque',
    'masjid',
    'monastery',
    'charity',
    'donation',
    'donate',
    'tithe',
    'zakat',
    'sadaqa',
    'orphanage',
    'mekedonia',
    'ቤተ ክርስቲያን',
    'ቤተክርስቲያን',
    'ገዳም',
    'መስጊድ',
    'ስዕለት',
    'አስራት',
    'ምጽዋት',
  ],
  'Bills & utilities': [
    'electric',
    'eelpa',
    'eeu',
    'water',
    'aawsa',
    'dstv',
    'gotv',
    'startimes',
    'canal+',
    'pay bill',
    'bill payment',
    'utility',
  ],
  'Insurance': ['insurance', 'premium', 'policy no', 'ኢንሹራንስ', 'መድን'],
  'Taxes & fees': [
    'tax',
    'eras',
    'ministry of revenue',
    'revenue bureau',
    'traffic',
    'customs',
    'immigration',
    'passport',
    'penalty',
    'ግብር',
    'ቀረጥ',
  ],
  'Food & groceries': [
    'supermarket',
    'shoa',
    'queens',
    'restaurant',
    'cafe',
    'bakery',
    'kaldis',
    'tomoca',
    'safeway',
    'fresh corner',
    'friendship',
    'mini market',
    'butcher',
    'pizza',
    'burger',
    'gebeya',
    'beu',
    'deliveraddis',
    'zmall',
  ],
  'Shopping': ['shop', 'store', 'boutique', 'mall', 'electronics', 'fashion', 'merchant'],
  'Health': ['pharmacy', 'pharma', 'hospital', 'clinic', 'medical', 'diagnostic', 'laboratory', 'dental'],
  'Education': ['school', 'university', 'college', 'tuition', 'academy', 'training', 'exam'],
  'Rent & home': ['rent', 'house rent', 'ኪራይ', 'condominium'],
  'Bank fees': ['annual fee', 'maintenance fee', 'sms fee', 'card fee', 'sms service', 'sms charge', 'ledger fee'],
  'Salary': ['salary', 'payroll', 'ደመወዝ', 'wage', 'per diem'],
};

/// Words people type as the reason of a transfer, in the languages they type them in. Only looked for
/// in the reason itself: "buna" is also a bank, "lij" part of many names.
const _reasonHints = <String, List<String>>{
  'Rent & home': ['rent', 'kiray', 'kira', 'kiraa', 'kiro', 'ኪራይ', 'ክራይ'],
  'Education': [
    'school',
    'tuition',
    'timhirt',
    'timihirt',
    'temhirt',
    'barnoota',
    'waxbarasho',
    'course',
    'registration',
    'ትምህርት',
  ],
  'Food & groceries': [
    'food',
    'lunch',
    'dinner',
    'breakfast',
    'coffee',
    'buna',
    'migib',
    'megeb',
    'mesa',
    'asbeza',
    'grocery',
    'groceries',
    'nyaata',
    'cunto',
    'ምግብ',
    'አስቤዛ',
    'ምሳ',
    'እራት',
    'ቁርስ',
    'ቡና',
    'መግቢ',
  ],
  'Family & gifts': [
    'gift',
    'birthday',
    'wedding',
    'family',
    'mom',
    'mother',
    'mum',
    'dad',
    'father',
    'brother',
    'sister',
    'serg',
    'lidet',
    'maatii',
    'kennaa',
    'qoys',
    'ስጦታ',
    'ቤተሰብ',
    'ሰርግ',
    'ልደት',
    'ለእናቴ',
    'ለአባቴ',
    'ስድራ',
    'ህያብ',
  ],
  'Health': [
    'medicine',
    'medication',
    'doctor',
    'hikmna',
    'hikimina',
    'medhanit',
    'qoricha',
    'daawo',
    'ህክምና',
    'ሕክምና',
    'መድኃኒት',
    'መድሃኒት',
  ],
  'Transport': ['taxi', 'transport', 'fare', 'ticket', 'geejjiba', 'gaadiid', 'ታክሲ', 'ትራንስፖርት', 'ቲኬት'],
  'Car & fuel': ['benzin', 'nafta', 'fuel', 'ቤንዚን', 'ናፍጣ', 'ነዳጅ'],
  'Bills & utilities': ['electricity', 'electric', 'water', 'mebrat', 'wuha', 'bill', 'መብራት', 'ውሃ', 'ውኃ'],
  'Charity & faith': ['asrat', 'zekat', 'zeka', 'sadaka', 'ምጽዋት', 'አስራት', 'ዘካ'],
  'Loan repayment': ['debt', 'repay', 'repayment', 'eda', 'idaa', 'deyn', 'ዕዳ', 'እዳ'],
  'Shopping': ['clothes', 'clothing', 'shoes', 'dress', 'libs', 'chama', 'uffata', 'dhar', 'ልብስ', 'ጫማ', 'ክዳን'],
  'Salary': ['salary', 'payroll', 'wage', 'demoz', 'demewoz', 'mindaa', 'mushahar', 'ደመወዝ', 'ደሞዝ'],
};

final _reasonRe = RegExp(
  r'(?:\b(?:reason|remark|narration|narrative|purpose|description)|ምክንያት)\s*[:\-–፡፦]+\s*([^\n,.;።]{2,60})',
  caseSensitive: false,
);

/// What a bank writes there by itself says how the money moved, not what it was for.
final _bankReason = RegExp(
  r'^(?:pos|atm|cash|internet|transfer|payment|mobile|telebirr|own account|fund|p2p|b2c|account)\b',
  caseSensitive: false,
);

/// The reason the sender typed ("Reason: kiray"), or null.
String? reasonOf(String text) {
  final r = _reasonRe.firstMatch(text)?.group(1)?.trim();
  return r == null || _bankReason.hasMatch(r) ? null : r;
}

/// Payments to one payee that belong together: cash taken out at a shop and things bought there are
/// not the same.
String payeeKey(Direction direction, TxKind kind, String name) {
  final group = switch (kind) {
    TxKind.withdrawal || TxKind.airtime || TxKind.loan => kind.name,
    _ => 'pay',
  };
  return '${direction.name}|$group|${name.trim().toLowerCase()}';
}

class Categorizer {
  /// [learned] maps a lower-case counterparty to the category used most for it so far,
  /// so a person you once filed under "Family & gifts" stays there. [chosen] maps a [payeeKey] to the
  /// category the person filed that payee under themselves, which wins over everything else.
  Categorizer({
    required List<Rule> rules,
    required List<Category> categories,
    Map<String, int> learned = const {},
    this.chosen = const {},
  }) : _rules = [...rules]..sort((a, b) => b.priority.compareTo(a.priority)),
       _byName = {for (final c in categories) c.name: c.id},
       _income = {for (final c in categories) c.id: c.isIncome},
       _learned = learned;

  final Map<String, int> chosen;

  static final _hintRes = _patterns(_hints), _reasonRes = _patterns(_reasonHints);

  static Map<String, RegExp> _patterns(Map<String, List<String>> hints) => {
    for (final e in hints.entries)
      e.key: RegExp(
        e.value
            .map((k) {
              final w = RegExp.escape(k.trim());
              return RegExp(r'^[a-z]').hasMatch(k) ? '\\b$w\\b' : w;
            })
            .join('|'),
        caseSensitive: false,
      ),
  };

  final List<Rule> _rules;
  final Map<String, int> _byName;
  final Map<int, bool> _income;
  final Map<String, int> _learned;

  /// Links, thank-you lines and adverts are the same in every message from a provider, so a word
  /// in them ("ethiotelecom" in every telebirr receipt link) must not decide the category.
  static final _link = RegExp(r'(https?://|www\.)\S+', caseSensitive: false);
  static final _boilerplate = RegExp(
    r'\b(thank you|thanks for|dial|call|visit|download|for more|link your|fayda|click|to check|'
    r'customer service|contact)\b',
    caseSensitive: false,
  );
  static final _sentence = RegExp(r'[^.!]+[.!]?');
  static final _feeWords = RegExp(r'\b(?:issuance fee|fee collection)\b');

  // Each sentence is looked at once; a pattern tried at every position was quadratic.
  static String clean(String text) {
    final t = withoutInvisibles(text).replaceAll(_link, ' ');
    if (!_boilerplate.hasMatch(t)) return t;
    return t.replaceAllMapped(_sentence, (m) => _boilerplate.hasMatch(m[0]!) ? ' ' : m[0]!);
  }

  /// The category for one transaction. In order: the person's own rules; a hint in the other
  /// party's name; the reason the sender typed; the category this party was filed under before; a hint
  /// in the message itself;
  /// then the kind of transaction. [legacy] reproduces the order used up to build 28, only to tell
  /// which saved categories Kise chose (and may now improve) from ones the person picked.
  int? categorize({
    required String? counterparty,
    required String text,
    required Direction direction,
    required TxKind kind,
    bool legacy = false,
    String? reason,
  }) {
    if (!legacy && counterparty != null && chosen.isNotEmpty) {
      final id = chosen[payeeKey(direction, kind, counterparty)];
      if (id != null) return id;
    }
    final cp = (counterparty ?? '').toLowerCase();
    final body = (legacy ? text : clean(text)).toLowerCase();
    final hay = '$cp $body';

    for (final r in _rules) {
      final p = r.pattern.trim().toLowerCase();
      if (p.isNotEmpty && hay.contains(p)) return r.categoryId;
    }

    int? hint(String s, [Map<String, RegExp>? from]) {
      for (final e in (from ?? _hintRes).entries) {
        final id = _byName[e.key];
        if (id == null) continue;
        final salary = e.key == 'Salary';
        if (salary != (direction == Direction.credit)) continue;
        if (e.value.hasMatch(s)) return id;
      }
      return null;
    }

    // What the sender wrote it was for ("Reason: kiray") says more than how payments to this person
    // were filed before.
    if (!legacy && (kind == TxKind.transfer || kind == TxKind.other)) {
      final why = (reason ?? reasonOf(text))?.toLowerCase();
      final id = why == null ? null : hint(why, _reasonRes) ?? hint(why);
      if (id != null) return id;
    }

    // A payee Kise knows (an insurer, the revenue office, EEU) decides it, unless the person
    // filed it elsewhere before.
    if (!legacy && direction == Direction.debit) {
      final cat = payeeFor(counterparty)?.category;
      final id = cat == null ? null : _byName[cat];
      final before = counterparty == null ? null : _learned[counterparty.trim().toLowerCase()];
      if (id != null) return before ?? id;
    }

    // A card or service fee ("Master Card Prepaid Card Issuance Fee Collection") is a fee, though
    // "prepaid" reads like airtime.
    if (!legacy && direction == Direction.debit && _feeWords.hasMatch(cp)) {
      final id = _byName['Bank fees'];
      final before = counterparty == null ? null : _learned[counterparty.trim().toLowerCase()];
      if (id != null) return before ?? id;
    }

    final seen = counterparty == null ? null : _learned[counterparty.trim().toLowerCase()];
    final learned = seen != null && _income[seen] == (direction == Direction.credit) ? seen : null;
    if (legacy) {
      final h = hint(hay);
      if (h != null) return h;
      if (learned != null) return learned;
    } else {
      // Cash from an agent or ATM and airtime are what they are, whatever the shop is called
      // ("Abel Shop" is an agent, not shopping).
      if (learned == null && kind == TxKind.loan) {
        final id = _byName[direction == Direction.credit ? 'Loan received' : 'Loan repayment'];
        if (id != null) return id;
      }
      if (learned == null && direction == Direction.debit) {
        final sure = switch (kind) {
          TxKind.withdrawal => 'Cash withdrawal',
          TxKind.airtime => 'Airtime & internet',
          _ => null,
        };
        final id = sure == null ? null : _byName[sure];
        if (id != null) return id;
      }
      final h = (cp.isEmpty ? null : hint(cp)) ?? learned ?? hint(body);
      if (h != null) return h;
    }

    String? byKind;
    if (direction == Direction.credit) {
      byKind = kind == TxKind.transfer ? 'Money received' : 'Other income';
    } else {
      byKind = switch (kind) {
        TxKind.airtime => 'Airtime & internet',
        TxKind.withdrawal => 'Cash withdrawal',
        TxKind.bill => 'Bills & utilities',
        TxKind.transfer => 'Transfers out',
        _ => legacy ? null : 'Other spending',
      };
    }
    return byKind == null ? null : _byName[byKind];
  }
}
