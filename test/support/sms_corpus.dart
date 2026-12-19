/// Generates realistic bank and wallet messages with known answers, for stress tests.
///
/// Every template follows a wording real Ethiopian banks and wallets use (see formats_test.dart for
/// the originals). Names, numbers, shops and spacing vary at random, the way real inboxes do.
library;

import 'dart:math';

/// What Kise should read from a generated message. [direction] null means "not a transaction".
class Truth {
  const Truth(this.direction, this.kind, this.amount, this.charges, this.balance, this.counterparty, this.category);
  const Truth.none()
    : direction = null,
      kind = null,
      amount = 0,
      charges = 0,
      balance = null,
      counterparty = null,
      category = null;
  final String? direction;
  final String? kind;
  final double amount;
  final double charges;
  final double? balance;
  final String? counterparty;
  final String? category;
}

class Sample {
  const Sample(this.template, this.sender, this.body, this.truth);
  final String template;
  final String sender;
  final String body;
  final Truth truth;
}

const _first = [
  'Abebe',
  'Kebede',
  'Selam',
  'Hana',
  'Meron',
  'Biniam',
  'Daniel',
  'Tigist',
  'Almaz',
  'Dawit',
  'Yonas',
  'Bethlehem',
  'Mekdes',
  'Samuel',
  'Eyasu',
  'Liya',
  'Kidist',
  'Henok',
  'Nahom',
  'Ruth',
  'Fikirte',
  'Mohammed',
  'Ahmed',
  'Fatuma',
  'Chaltu',
  'Lemlem',
  'Gebre',
  'Mulugeta',
  'Hiwot',
  'Yared',
  'Saron',
  'Robel',
  'Eden',
  'Natnael',
  'Bezawit',
  'Abdi',
  'Lensa',
  'Tsion',
  'Mahlet',
  'Kaleab',
];
const _last = [
  'Tesfaye',
  'Alemu',
  'Girma',
  'Haile',
  'Bekele',
  'Tadesse',
  'Wolde',
  'Ayele',
  'Desta',
  'Asefa',
  'Getachew',
  'Negash',
  'Zewdu',
  'Mengistu',
  'Kebede',
  'Abebe',
  'Lemma',
  'Gebremedhin',
  'Hussein',
  'Mohammed',
  'Tolosa',
  'Gudeta',
  'Berhane',
  'Worku',
  'Shiferaw',
  'Assefa',
  'Yohannes',
  'Mekonnen',
];
const _amFirst = ['አበበ', 'ከበደ', 'ሰላም', 'ሀና', 'መሮን', 'ዳዊት', 'ትዕግስት', 'አልማዝ', 'ዮናስ', 'ሳሙኤል', 'ብርሃኑ', 'ፋጡማ'];
const _amLast = ['ተስፋዬ', 'አለሙ', 'ግርማ', 'ኃይሌ', 'በቀለ', 'ታደሰ', 'ወልዴ', 'አየለ', 'ደስታ', 'አሰፋ'];

/// (shop as the bank prints it, its tidy name, the category Kise should pick)
const _shops = [
  ('SHOA SUPERMARKET', 'Shoa Supermarket', 'Food & groceries'),
  ('QUEENS SUPERMARKET BOLE', 'Queens Supermarket Bole', 'Food & groceries'),
  ('Safeway Supermarket', 'Safeway Supermarket', 'Food & groceries'),
  ('KALDIS COFFEE', 'Kaldis Coffee', 'Food & groceries'),
  ('Tomoca Coffee', 'Tomoca Coffee', 'Food & groceries'),
  ('FRESH CORNER CMC', 'Fresh Corner CMC', 'Food & groceries'),
  ('Abyssinia Bakery', 'Abyssinia Bakery', 'Food & groceries'),
  ('Feres Transport', 'Feres Transport', 'Transport'),
  ('ZayRide', 'ZayRide', 'Transport'),
  ('TOTAL ENERGIES MEGENAGNA', 'Total Energies Megenagna', 'Car & fuel'),
  ('Oil Libya Bole', 'Oil Libya Bole', 'Car & fuel'),
  ('BOLE PHARMACY', 'Bole Pharmacy', 'Health'),
  ('Hayat Hospital', 'Hayat Hospital', 'Health'),
  ('GETU ELECTRONICS', 'Getu Electronics', 'Shopping'),
  ('Edget Boutique', 'Edget Boutique', 'Shopping'),
  ('Unity University', 'Unity University', 'Education'),
  ('Hilton Hotel Restaurant', 'Hilton Hotel Restaurant', 'Food & groceries'),
];

const _packages = [
  'Telegram  Two hours  Package 480MB',
  'Monthly Internet Package 12GB',
  'Daily Internet Package 240MB',
  'Weekly Voice Package 150 Min',
  'TikTok Daily Package 1GB',
  'Night Internet Package 2GB',
];

const _banks = ['Commercial Bank of Ethiopia', 'Bank of Abyssinia', 'Awash Bank', 'Dashen Bank', 'Wegagen Bank'];
const _partners = ['Siinqee Bank', 'Dashen Bank', 'Awash Bank', 'Oromia Bank'];

/// More kinds of message, written as patterns: {A} amount, {B} balance, {P} a person, {R} a reference,
/// {F} fixed fee. Each with what Kise should read: direction, kind, charges, name ({P} for the person),
/// category.
const _shapes = <(String, String, String, String, double, String?, String)>[
  // Build 46: shapes found in a real inbox (wording kept, names and sums made up).
  (
    '127',
    'Dear {N}\nYou have paid one-time fee of ETB {A} for Mastercard Digital Prepaid Card issuance to 600001 - Master Card Prepaid Card Issuance Fee Collection account on 15/12/2026 14:05:10.Your transaction number is  {R}. Your current balance is ETB {B}.\nThank you for using telebirr\nEthio telecom',
    'debit',
    'payment',
    0,
    'Master Card Prepaid Card Issuance Fee Collection',
    'Bank fees',
  ),
  (
    '127',
    'Dear {N}\nYour telebirr account  251911223344 has been credited with ETB {A} on 01/12/2026 10:00:00 via telebirr agent 123456. Your transaction number is {R}. Your current balance is ETB {B}. \nThank you for using telebirr\nEthio telecom',
    'credit',
    'deposit',
    0,
    null,
    'Other income',
  ),
  (
    'MPESA',
    'Dear {N}, you have bought a Safaricom bundle of {A} Birr for 251700112233 on 1/7/26 at 3:00 PM. Transaction number {R}. Your current M-PESA balance is {B} Birr.',
    'debit',
    'airtime',
    0,
    null,
    'Airtime & internet',
  ),
  (
    'Awash Bank',
    'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB {A} on 2026-08-01 10:00:00 by Mrs {PU} via IPS Commercial Bank of Ethiopia. Your balance now is ETB {B}. For any complaint or enquiry, please call 8980. Awash Bank.',
    'credit',
    'transfer',
    0,
    '{PT}',
    'Money received',
  ),
  (
    'Awash Bank',
    'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB {A} on 2026-08-01 10:00:00 by Miss {P} via IPS Commercial Bank of Ethiopia. Your balance now is ETB {B}. Awash Bank.',
    'credit',
    'transfer',
    0,
    '{P}',
    'Money received',
  ),
  (
    'CBE',
    'Dear {N} your loan of ETB {A} has been disbursed to your account 1********1234. Disaster Response Fee(1%) of ETB {F} from total Loan Amount ETB 5,000.00. Your current balance is ETB {B}. Thanks for Banking with CBE.',
    'credit',
    'loan',
    10.0,
    null,
    'Loan received',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been Credited with ETB {A} by Cash Deposit at Bole Branch. Your Current Balance is ETB {B}. Thank you for Banking with CBE!',
    'credit',
    'deposit',
    0,
    'Bole Branch',
    'Other income',
  ),
  (
    '127',
    'Dear {N} You have deposited ETB {A} to your telebirr account from agent {P} Shop (12345) on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'credit',
    'deposit',
    0,
    '{P} Shop',
    'Other income',
  ),
  (
    'Coopbank',
    'Dear Customer, interest of ETB {A} has been credited to your account 1000***5521. Your current balance is ETB {B}. Thank you for Banking with Coopbank.',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been Credited with ETB {A} for Interest Payment. Your Current Balance is ETB {B}. Thank you for Banking with CBE!',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    '127',
    'Dear {N} You have received a refund of ETB {A} for transaction {R}. Your current E-Money Account balance is ETB {B}. Thank you for using telebirr',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    '127',
    'Dear {N}, your transaction {R} of ETB {A} has been reversed and ETB {A} returned to your account. Your current E-Money Account balance is ETB {B}.',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been credited with ETB {A} as reversal of a failed transaction. Your Current Balance is ETB {B}.',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    'DashenBank',
    'Dear Customer, you have received ETB {A} international money transfer via Western Union from {PU} to your account 50*****38. Balance: ETB {B}',
    'credit',
    'transfer',
    0,
    '{PT}',
    'Money received',
  ),
  (
    '127',
    'Dear {N}, You have repaid ETB {A} for your Endekise loan. Your remaining loan amount is ETB 0.00. Your current E-Money Account balance is ETB {B}. Ethio telecom in partnership with Dashen Bank',
    'debit',
    'loan',
    0,
    'Dashen Bank',
    'Loan repayment',
  ),
  (
    '127',
    'Dear {N}, You have received a loan of ETB {A} from Endekise. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}. Ethio telecom in partnership with Dashen Bank',
    'credit',
    'loan',
    0,
    'Endekise',
    'Loan received',
  ),
  (
    'CBE',
    'Dear {N}, ETB {A} is paid on 12 Dec, 2026 for Loan Id LD2634500001. Your Current Balance is ETB {B}.',
    'debit',
    'loan',
    0,
    null,
    'Loan repayment',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been debited with ETB {A} for Annual Card Fee. Your Current Balance is ETB {B}. Thank you for Banking with CBE!',
    'debit',
    'other',
    0,
    null,
    'Bank fees',
  ),
  (
    'BoA',
    'Dear {N}, your account 4*****21 was debited with ETB {A} for SMS service charge. Available Balance: ETB {B}',
    'debit',
    'other',
    0,
    null,
    'Bank fees',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to Unity University(55555) for school fee on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'payment',
    0,
    'Unity University',
    'Education',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to pay bill for DSTV Ethiopia on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'bill',
    0,
    'DSTV Ethiopia',
    'Bills & utilities',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to pay bill for Addis Ababa Water and Sewerage Authority on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'bill',
    0,
    'Addis Ababa Water and Sewerage Authority',
    'Bills & utilities',
  ),
  (
    'CBE',
    'Dear {N} ETB {A} has been transferred from your account 1*****1755 to your account 1000****4669. Your Current Balance is ETB {B}. Thank you for Banking with CBE!',
    'debit',
    'transfer',
    0,
    null,
    'Transfers out',
  ),
  (
    'M-PESA',
    'UC12AB34CD Confirmed. You have withdrawn ETB {A} from agent 12345 - {P} Shop on 12/12/26 at 10:00 AM. New M-PESA balance is ETB {B}. Transaction cost, ETB {F}.',
    'debit',
    'withdrawal',
    10,
    '{P} Shop',
    'Cash withdrawal',
  ),
  (
    '127',
    'Dear {N} You have bought ETB {A} airtime for 251911223344 on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'airtime',
    0,
    null,
    'Airtime & internet',
  ),
  (
    '127',
    'Dear {N} You have received cashback of ETB {A} for your payment. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'credit',
    'other',
    0,
    null,
    'Other income',
  ),
  (
    '127',
    'Dear {N} You have received a salary of ETB {A} from Ethio Engineering Group. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'credit',
    'transfer',
    0,
    'Ethio Engineering Group',
    'Salary',
  ),
  (
    'M-PESA',
    'UC12AB34CE Confirmed. ETB {A} sent to {PU} 251711223344 on 12/12/26 at 10:00 AM. New M-PESA balance is ETB {B}. Transaction cost, ETB 0.00.',
    'debit',
    'transfer',
    0,
    '{PT}',
    'Transfers out',
  ),
  (
    '127',
    'Dear {N} You have transferred ETB {A} to Commercial Bank of Ethiopia account 1000****4669 ({P}) on 12/12/2026 10:00:00. Your transaction number is {R}. The service fee is ETB 5.00 and 15% VAT on the service fee is ETB 0.75. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'transfer',
    5.75,
    '{P}',
    'Transfers out',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been debited with ETB {A} for Ethiopian Revenue Authority tax payment. Your Current Balance is ETB {B}.',
    'debit',
    'other',
    0,
    null,
    'Taxes & fees',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been debited with ETB {A} for Nyala Insurance premium. Your Current Balance is ETB {B}.',
    'debit',
    'other',
    0,
    null,
    'Insurance',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to Ethiopian Orthodox Tewahedo Church(77777) on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'payment',
    0,
    'Ethiopian Orthodox Tewahedo Church',
    'Charity & faith',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to Ethiopian Airlines(88888) on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'payment',
    0,
    'Ethiopian Airlines',
    'Transport',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} for house rent to {P} (2519****1111) on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'payment',
    0,
    '{P}',
    'Rent & home',
  ),
  (
    'Awash',
    'Dear Customer, your account 0132****871 has been credited with ETB {A} from {P} for Equb. Balance ETB {B}',
    'credit',
    'transfer',
    0,
    '{P}',
    'Money received',
  ),
  (
    'CBE',
    'Dear {N} your Account 1*****1755 has been debited with ETB {A} for Airtime purchase for 0911223344. Your Current Balance is ETB {B}.',
    'debit',
    'airtime',
    0,
    null,
    'Airtime & internet',
  ),
  (
    '127',
    'Dear {N} You have paid ETB {A} to Ethio telecom for postpaid bill of 0911223344 on 12/12/2026 10:00:00. Your transaction number is {R}. Your current E-Money Account balance is ETB {B}.',
    'debit',
    'bill',
    0,
    'Ethio telecom',
    'Airtime & internet',
  ),
];

class Corpus {
  Corpus(int seed) : _r = Random(seed);
  final Random _r;

  T _pick<T>(List<T> l) => l[_r.nextInt(l.length)];
  int _digits(int n) => int.parse(List.generate(n, (i) => i == 0 ? 1 + _r.nextInt(9) : _r.nextInt(10)).join());

  /// Mostly everyday sums, sometimes large ones.
  double _amount() {
    final roll = _r.nextDouble();
    final max = roll < 0.6
        ? 2000.0
        : roll < 0.9
        ? 50000.0
        : roll < 0.99
        ? 2000000.0
        : 50000000.0;
    final v = 1 + _r.nextDouble() * max;
    return _r.nextBool() ? v.roundToDouble() : (v * 100).roundToDouble() / 100;
  }

  double _r2(double v) => (v * 100).roundToDouble() / 100;

  /// "1,234.50", "1234.50" or, for whole sums some banks print, "1234".
  String _fmt(double v, {bool commas = true, bool cents = true}) {
    final whole = v.truncate();
    final c = ((v - whole) * 100).round();
    var w = '$whole';
    if (commas) w = w.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return cents ? '$w.${c.toString().padLeft(2, '0')}' : w;
  }

  String _money(double v) => _fmt(v, commas: _r.nextDouble() < 0.7);

  (String, String) _person() {
    final f = _pick(_first), l = _pick(_last);
    final style = _r.nextInt(10);
    final printed = style < 6
        ? '$f $l'
        : style < 9
        ? '$f $l'.toUpperCase()
        : '$f ${l.toLowerCase()}';
    final tidy = style < 6 || style == 9 ? printed : '$f $l';
    return (printed, tidy);
  }

  String _phoneMask() => '2519****${_digits(4)}';

  /// A person has one or two accounts per bank, not a new one in every message.
  String _acct() => _pick(const ['1*******1755', '1********1755', '1000****4669']);
  String _ref() =>
      List.generate(10, (_) => 'ABCDEFGHJKLMNPQRSTUVWXYZ0123456789'[_r.nextInt(34)]).join().replaceRange(0, 1, 'D');
  String _date() =>
      '${(1 + _r.nextInt(28)).toString().padLeft(2, '0')}/12/2026 ${_r.nextInt(24).toString().padLeft(2, '0')}:'
      '${_r.nextInt(60).toString().padLeft(2, '0')}:${_r.nextInt(60).toString().padLeft(2, '0')}';

  /// Real inboxes: doubled spaces, line breaks between sentences, a no-break space here and there.
  String _mess(String s) {
    var out = s;
    if (_r.nextDouble() < 0.3) out = out.replaceAll('. ', '.\n');
    if (_r.nextDouble() < 0.2) out = out.replaceFirst(' ', '  ');
    if (_r.nextDouble() < 0.05) out = out.replaceFirst(' ', ' ');
    if (_r.nextDouble() < 0.2) out = '$out ';
    // Invisible characters phones and gateways leave: a zero-width mark anywhere, a private-use glyph
    // between sentences.
    if (_r.nextDouble() < 0.03) {
      final at = _r.nextInt(out.length);
      out = '${out.substring(0, at)}\u200E${out.substring(at)}';
    }
    if (_r.nextDouble() < 0.02) out = out.replaceFirst('. ', '.\uF8FD');
    return out;
  }

  /// One of [_shapes] with fresh names and sums.
  (String, String, Truth) _shape() {
    final (sender, text, dir, kind, charges, cp, cat) = _pick(_shapes);
    final a = _amount(), bal = _amount();
    final (p, tidy) = _person();
    final first = _pick(_first), last = _pick(_last);
    final body = text
        .replaceAll('{N}', _pick(_first))
        .replaceAll('{A}', _money(a))
        .replaceAll('{B}', _money(bal))
        .replaceAll('{R}', _ref())
        .replaceAll('{F}', '10.00')
        .replaceAll('{PU}', '$first $last'.toUpperCase())
        .replaceAll('{P}', p);
    final name = cp?.replaceAll('{PT}', '$first $last').replaceAll('{P}', tidy);
    return (sender, body, Truth(dir, kind, a, charges, bal, name, cat));
  }

  Sample next() {
    // About two in five messages come from the extra shapes, the rest from the templates below.
    if (_r.nextInt(5) < 2) {
      final (sender, body, truth) = _shape();
      return Sample('shape: ${body.substring(0, min(40, body.length))}', sender, _mess(body), truth);
    }
    final t = _r.nextInt(_templates.length);
    final (name, make) = _templates[t];
    final (sender, body, truth) = make(this);
    return Sample(name, sender, _mess(body), truth);
  }

  static final List<(String, (String, String, Truth) Function(Corpus))> _templates = [
    (
      'telebirr sent',
      (c) {
        final a = c._amount(), f = c._r2(a * 0.006 + 0.5), v = c._r2(f * 0.15), bal = c._amount();
        final (p, tidy) = c._person();
        final gap = c._r.nextBool() ? ' ' : '';
        final ref = c._ref();
        return (
          '127',
          'Dear ${c._pick(_first)} You have transferred ETB ${c._money(a)} to $p$gap(${c._phoneMask()}) on '
              '${c._date()}. Your transaction number is $ref. The service fee is  ETB ${c._fmt(f)} and  15% VAT on the '
              'service fee is ETB ${c._fmt(v)}. Your current E-Money Account balance is ETB ${c._money(bal)}. To download '
              'your payment information please click this link: https://transactioninfo.ethiotelecom.et/receipt/$ref. '
              'Thank you for using telebirr',
          Truth('debit', 'transfer', a, c._r2(f + v), bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'telebirr received',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        final gap = c._r.nextBool() ? ' ' : '';
        return (
          '127',
          'Dear ${c._pick(_first)} \nYou have received ETB ${c._money(a)} from $p$gap(${c._phoneMask()})  '
              'on ${c._date()}. Your transaction number is ${c._ref()}. Your current E-Money Account balance is ETB '
              '${c._money(bal)}.\nThank you for using telebirr\nEthio telecom',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'telebirr merchant',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          '127',
          'Dear ${c._pick(_first)} You have paid ETB ${c._money(a)} to $shop(${c._digits(5)}) on '
              '${c._date()}. Your transaction number is ${c._ref()}. The service fee is ETB 0.00. Your current E-Money '
              'Account balance is ETB ${c._money(bal)}.',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'telebirr goods',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          '127',
          'Dear ${c._pick(_first)} You have paid ETB ${c._money(a)} for goods purchased from '
              '${c._digits(6)} - $shop on ${c._date()}. Your transaction number is ${c._ref()}. Your current E-Money '
              'Account balance is ETB ${c._money(bal)}.',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'telebirr package',
      (c) {
        final a = c._r2(2 + c._r.nextDouble() * 300), bal = c._amount();
        final pkg = c._pick(_packages);
        return (
          '127',
          'Dear ${c._pick(_first)}\nYou have paid ETB ${c._fmt(a)} for package $pkg purchase made for '
              '9${c._digits(8)} on ${c._date()}. Your transaction number is  ${c._ref()}. Your current balance is ETB '
              '${c._money(bal)}.To download your payment information please click this link: '
              'https://transactioninfo.ethiotelecom.et/receipt/${c._ref()}\nThank you for using telebirr\nEthio telecom',
          Truth('debit', 'airtime', a, 0, bal, pkg.replaceAll(RegExp(r'\s+'), ' '), 'Airtime & internet'),
        );
      },
    ),
    (
      'telebirr airtime',
      (c) {
        final a = c._pick([5.0, 10.0, 15.0, 25.0, 50.0, 100.0, 250.0]), bal = c._amount();
        return (
          '127',
          'Dear ${c._pick(_first)} You have recharged ETB ${c._fmt(a)} airtime for 2519${c._digits(8)} on '
              '${c._date()}. Your transaction number is ${c._ref()}. Your current E-Money Account balance is ETB '
              '${c._money(bal)}.',
          Truth('debit', 'airtime', a, 0, bal, null, 'Airtime & internet'),
        );
      },
    ),
    (
      'telebirr bill',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          '127',
          'Dear ${c._pick(_first)} You have paid ETB ${c._money(a)} to pay bill for Ethiopian Electric '
              'Utility on ${c._date()}. Your transaction number is ${c._ref()}. Your current E-Money Account balance is '
              'ETB ${c._money(bal)}.',
          Truth('debit', 'bill', a, 0, bal, 'Ethiopian Electric Utility', 'Bills & utilities'),
        );
      },
    ),
    (
      'telebirr loan repaid',
      (c) {
        final a = c._r2(50 + c._r.nextDouble() * 5000);
        final partner = c._pick(_partners);
        return (
          '127',
          'Dear ${c._pick(_first)},   \nYour outstanding credit amount has been paid successfully.  The '
              'paid amount is ETB ${c._money(a)}, your monthly outstanding amount is ETB 0.00 and your total outstanding '
              'principal amount was ETB 0\nThank you for using telebirr \nEthio telecom in partnership with $partner',
          Truth('debit', 'loan', a, 0, null, partner, 'Loan repayment'),
        );
      },
    ),
    (
      'telebirr from bank',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          '127',
          'Dear ${c._pick(_first)} You have received ETB ${c._money(a)} from ${c._pick(_banks)} account '
              '1000****${c._digits(4)} ($p) on ${c._date()}. Your transaction number is ${c._ref()}. Your current '
              'E-Money Account balance is ETB ${c._money(bal)}.',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'telebirr agent',
      (c) {
        final a = c._amount(), bal = c._amount();
        final p = c._pick(_first), tidy = p;
        return (
          '127',
          'Dear ${c._pick(_first)} You have withdrawn ETB ${c._money(a)} from agent $p Shop '
              '(${c._digits(5)}) on ${c._date()}. Your transaction number is ${c._ref()}. Your current E-Money Account '
              'balance is ETB ${c._money(bal)}.',
          Truth('debit', 'withdrawal', a, 0, bal, '$tidy Shop', 'Cash withdrawal'),
        );
      },
    ),
    (
      'telebirr amharic in',
      (c) {
        final a = c._amount(), bal = c._amount();
        final n = '${c._pick(_amFirst)} ${c._pick(_amLast)}';
        return (
          '127',
          'ውድ ደንበኛችን ከ $n(${c._phoneMask()}) ${c._fmt(a)} ብር ተቀብለዋል። የግብይት ቁጥርዎ ${c._ref()} ነው። '
              'ቀሪ ሂሳብዎ ${c._fmt(bal)} ብር ነው።',
          Truth('credit', 'transfer', a, 0, bal, n, 'Money received'),
        );
      },
    ),
    (
      'telebirr amharic out',
      (c) {
        final a = c._amount(), bal = c._amount();
        final n = '${c._pick(_amFirst)} ${c._pick(_amLast)}';
        return (
          '127',
          'ውድ ደንበኛችን ለ $n(${c._phoneMask()}) ${c._fmt(a)} ብር ልከዋል። የግብይት ቁጥርዎ ${c._ref()} ነው። '
              'ቀሪ ሂሳብዎ ${c._fmt(bal)} ብር ነው።',
          Truth('debit', 'transfer', a, 0, bal, n, 'Transfers out'),
        );
      },
    ),
    (
      'cbe transfer out',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'CBE',
          'Dear  ${c._pick(_first)} ${c._pick(_last)} You have successfully transferred ETB${c._fmt(a)} '
              'from account 1**1755 to account 1**${c._digits(4)} ($p). Service charge of ETB 0.50 and '
              'VAT(15%) of ETB0.08 and Disaster Recovery(5%) of 0.03 with total of ETB${c._fmt(c._r2(a + 0.61))} .Your '
              'current balance is ETB${c._fmt(bal)}. Thanks for Banking with CBE. '
              'https://mbreciept.cbe.com.et/v2-${c._ref()}${c._ref()}',
          Truth('debit', 'transfer', a, 0.61, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'cbe received',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'CBE',
          'Dear ${c._pick(_first)} You have received ETB ${c._fmt(a)} from account 1**${c._digits(4)} ($p) '
              'to your account 1**1755. Your current balance is ETB ${c._fmt(bal)}. Thanks for Banking with '
              'CBE. https://mbreciept.cbe.com.et/v2-${c._ref()}',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'cbe credited by',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been Credited by $p with ETB '
              '${c._money(a)}. Your Current Balance is ETB ${c._money(bal)}. Thank you for Banking with CBE!',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'cbe debited including',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'CBE',
          'Dear Mr ${c._pick(_first)} your Account ${c._acct()} has been debited with ETB '
              '${c._fmt(c._r2(a + 11.5), commas: false)} including Service charge 10.00 and VAT(15%) 1.50. Your Current '
              'Balance is ETB ${c._fmt(bal, commas: false)}. Thank you for Banking with CBE!. For feedback '
              'https://shorturl.at/auUX0',
          Truth('debit', 'transfer', a, 11.5, bal, null, 'Transfers out'),
        );
      },
    ),
    (
      'cbe debited',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been debited with ETB ${c._money(a)}. Your '
              'Current Balance is ETB ${c._money(bal)}. Thank you for Banking with CBE!',
          Truth('debit', 'other', a, 0, bal, null, 'Other spending'),
        );
      },
    ),
    (
      'cbe credited',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been Credited with ETB ${c._money(a)}. Your '
              'Current Balance is ETB ${c._money(bal)}. Thank you for Banking with CBE!',
          Truth('credit', 'other', a, 0, bal, null, 'Other income'),
        );
      },
    ),
    (
      'cbe atm',
      (c) {
        final a = c._pick([500.0, 1000.0, 2000.0, 3000.0, 5000.0, 10000.0]), bal = c._amount();
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been debited with ETB ${c._money(a)} at ATM '
              'CBE ${c._pick(['BOLE', 'PIASSA', 'MEXICO', 'ADAMA'])} BR on ${c._date().substring(0, 10)}. Your Current '
              'Balance is ETB ${c._money(bal)}.',
          Truth('debit', 'withdrawal', a, 0, bal, null, 'Cash withdrawal'),
        );
      },
    ),
    (
      'cbe pos',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been debited with ETB ${c._money(a)} at '
              '$shop (POS) on ${c._date().substring(0, 10)}. Your Current Balance is ETB ${c._money(bal)}.',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'cbe debit transaction',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'CBE',
          'Dear ${c._pick(_first)} A debit transaction of ETB ${c._fmt(a, commas: false)}. has occurred on '
              'your account ${c._acct()}. Service charge of ETB 10.00 and VAT(15%) of ETB1.50 and Disaster Recovery(5%) '
              'of 0.50 with total of ETB${c._fmt(c._r2(a + 12), commas: false)} . Your current balance is '
              'ETB${c._money(bal)}. Thanks for Banking with CBE.',
          Truth('debit', 'transfer', a, 12, bal, null, 'Transfers out'),
        );
      },
    ),
    (
      'cbe salary',
      (c) {
        final a = c._r2(3000 + c._r.nextDouble() * 120000), bal = c._amount();
        return (
          'CBE',
          'Dear ${c._pick(_first)} your Account ${c._acct()} has been Credited with ETB ${c._money(a)} for '
              'SALARY ${c._pick(['NOV', 'DEC'])} 2026. Your Current Balance is ETB ${c._money(bal)}. Thank you for '
              'Banking with CBE!',
          Truth('credit', 'other', a, 0, bal, null, 'Salary'),
        );
      },
    ),
    (
      'cbe amharic in',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'CBE',
          'ውድ ደንበኛችን ሂሳብ ቁጥርዎ ${c._acct()} በ ብር ${c._fmt(a)} ገቢ ተደርጓል። ቀሪ ሂሳብዎ ብር ${c._fmt(bal)} ነው።',
          Truth('credit', 'other', a, 0, bal, null, 'Other income'),
        );
      },
    ),
    (
      'boa debited',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'BoA',
          'Dear ${c._pick(_first)}, your account 4*****21 was debited with ETB '
              '${c._money(a)}. Available Balance: ETB ${c._money(bal)} Ref FT26${c._digits(9)}DB${c._digits(5)}',
          Truth('debit', 'other', a, 0, bal, null, 'Other spending'),
        );
      },
    ),
    (
      'boa credited by',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'BoA',
          'Dear ${c._pick(_first)}, your account 4*****21 was credited with ETB '
              '${c._money(a)} by $p. Available Balance: ETB ${c._money(bal)}. Receipt: '
              'https://cs.bankofabyssinia.com/slip/?trx=FT26${c._digits(8)}',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'awash wallet sent',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'Awash',
          'You have sent ETB ${c._money(a)} To (0134xxx${c._digits(3)}) - $p by Transaction ID: '
              '26${c._digits(2)}AB${c._digits(3)} charge- 1.00 VAT- 0.15 Date 2026-12-12 22:18:07 . Your Available '
              'Balance is ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 1.15, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'awash transfer to',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'Awash',
          'Dear ${c._pick(_first)}, ETB ${c._money(a)} has been debited from your account '
              '0132****871 for transfer to $p on 12/12/2026. Balance ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 0, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'dashen credited from',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'DashenBank',
          'Dear ${c._pick(_first)}, your account 50*****38 has been credited with ETB '
              '${c._money(a)} from $p. Balance: ETB ${c._money(bal)}',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'dashen card',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          'DashenBank',
          'Dear Customer, You have made a purchase of ETB ${c._money(a)} at $shop using your Dashen '
              'card ending ${c._digits(4)} on 14/12/2026. Balance: ETB ${c._money(bal)}',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'coop fund transfer',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'Coopbank',
          'Dear Customer, Your account 1000***5521 has been debited with ETB ${c._money(a)} '
              'for Fund Transfer to $p. Your current balance is ETB ${c._money(bal)}. Thank you for Banking with '
              'Coopbank.',
          Truth('debit', 'transfer', a, 0, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'hibret to account',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'HibretBank',
          'Dear Customer, ETB ${c._money(a)} has been transferred from your account '
              '1234***66 to 1000***${c._digits(4)} - $p on 15/12/2026. Ref: FT26349HB${c._digits(3)}. '
              'Balance: ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 0, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'mpesa received',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (_, tidy) = c._person();
        final p = tidy.toUpperCase();
        final name = tidy.split(' ').map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
        return (
          'M-PESA',
          'UC${c._digits(2)}AB${c._digits(2)}CD Confirmed. You have received ETB ${c._money(a)} from '
              '$p 2517${c._digits(8)} on 12/12/26 at 10:00 AM. New M-PESA balance is ETB '
              '${c._money(bal)}.',
          Truth('credit', 'transfer', a, 0, bal, name, 'Money received'),
        );
      },
    ),
    (
      'mpesa paid',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          'M-PESA',
          'Dear ${c._pick(_first)}, you have paid ${c._money(a)} Birr to ${c._digits(5)} - $shop. '
              'Transaction Fee 0.00 Birr. Your M-PESA balance is ${c._money(bal)} Birr.',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'cbebirr received',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'CBEBirr',
          'You have received ${c._money(a)} Birr from $p 09${c._digits(8)} on 12/12/2026. Your balance '
              'is ${c._money(bal)} Birr.',
          Truth('credit', 'transfer', a, 0, bal, tidy, 'Money received'),
        );
      },
    ),
    (
      'zemen salary',
      (c) {
        final a = c._r2(3000 + c._r.nextDouble() * 90000), bal = c._amount();
        return (
          'ZemenBank',
          'Dear Customer, ETB ${c._money(a)} has been credited to your account 1234****90 for SALARY. '
              'Balance: ETB ${c._money(bal)}',
          Truth('credit', 'other', a, 0, bal, null, 'Salary'),
        );
      },
    ),
    (
      'zemen atm',
      (c) {
        final a = c._pick([500.0, 1000.0, 2000.0, 3000.0, 6000.0]), bal = c._amount();
        return (
          'ZemenBank',
          'Dear Customer, ETB ${c._money(a)} has been withdrawn from your account 1234****90 at ATM '
              'ZB ${c._pick(['BOLE', 'KAZANCHIS', 'SARBET'])} on 12/12/2026. Balance: ETB ${c._money(bal)}',
          Truth('debit', 'withdrawal', a, 0, bal, null, 'Cash withdrawal'),
        );
      },
    ),
    (
      'wegagen transfer',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'Wegagen',
          'Dear Customer, your account 0123****45 is debited by ETB ${c._money(a)} for transfer to $p. '
              'Balance: ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 0, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'wegagen pos',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          'Wegagen',
          'Dear Customer, a POS purchase of ETB ${c._money(a)} at $shop was made from your account '
              '0123***45 on 14/12/2026. Balance: ETB ${c._money(bal)}',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'amhara sent',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (p, tidy) = c._person();
        return (
          'AmharaBank',
          'Dear ${c._pick(_first)}, you have sent ETB ${c._money(a)} to $p (9876****${c._digits(2)}). '
              'Ref: FT26350${c._ref()}. Balance: ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 0, bal, tidy, 'Transfers out'),
        );
      },
    ),
    (
      'abay received',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (_, tidy) = c._person();
        final name = tidy.split(' ').map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join(' ');
        return (
          'AbayBank',
          'Dear Customer, You have received ETB ${c._money(a)} from ${tidy.toUpperCase()} to your '
              'account 2011****45 on 13-Dec-2026. Available balance: ETB ${c._money(bal)}',
          Truth('credit', 'transfer', a, 0, bal, name, 'Money received'),
        );
      },
    ),
    (
      'enat rtgs',
      (c) {
        final a = c._amount(), bal = c._amount();
        final bank = c._pick(_banks);
        return (
          'EnatBank',
          'Dear Customer, your account 0123***45 has been credited with ETB ${c._money(a)} via RTGS from '
              '$bank. Balance ETB ${c._money(bal)}',
          Truth('credit', 'transfer', a, 0, bal, bank, 'Money received'),
        );
      },
    ),
    (
      'coop credited',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'Coopbank',
          'Dear Customer, Your Account 1000*****45 is Credited with ETB ${c._money(a)} on 12-Dec-2026. '
              'Your current balance is ETB ${c._money(bal)}. Thank you for banking with Coopbank.',
          Truth('credit', 'other', a, 0, bal, null, 'Other income'),
        );
      },
    ),
    (
      'cbebirr merchant',
      (c) {
        final a = c._amount(), bal = c._amount();
        final (shop, tidy, cat) = c._pick(_shops);
        return (
          'CBEBirr',
          'You have paid ${c._money(a)} Birr to Merchant ${c._digits(5)} $shop on 12/12/2026. Your '
              'balance is ${c._money(bal)} Birr.',
          Truth('debit', 'payment', a, 0, bal, tidy, cat),
        );
      },
    ),
    (
      'siinqee to telebirr',
      (c) {
        final a = c._amount(), bal = c._amount();
        return (
          'SiinqeeBank',
          'Dear Customer, Your Siinqee Bank account 1***234 has been debited with ETB ${c._money(a)} '
              'for transfer to telebirr 2519${c._digits(8)}. Balance: ETB ${c._money(bal)}',
          Truth('debit', 'transfer', a, 0, bal, 'telebirr', 'Transfers out'),
        );
      },
    ),
    // Messages that move no money.
    (
      'otp',
      (c) => (
        '127',
        'Your telebirr OTP verification code is ${c._digits(6)}. Do not share this code.',
        const Truth.none(),
      ),
    ),
    (
      'hold',
      (c) => (
        'BoA',
        'Dear ${c._pick(_first).toUpperCase()}, ETB ${c._money(c._amount())} is Locked From Your '
            'Account Number 4*****21.',
        const Truth.none(),
      ),
    ),
    (
      'failed',
      (c) => (
        'CBE',
        'Dear Customer, your transfer of ETB ${c._money(c._amount())} failed due to '
            'insufficient balance.',
        const Truth.none(),
      ),
    ),
    (
      'limit',
      (c) => (
        '127',
        'Dear customer, your Endekise credit limit is ETB ${c._money(c._amount())}. Dial *127# '
            'to borrow.',
        const Truth.none(),
      ),
    ),
    (
      'due reminder',
      (c) => (
        '127',
        'Dear Customer, your loan of ETB ${c._money(c._amount())} is due on 20/12/2026. '
            'Please repay on time.',
        const Truth.none(),
      ),
    ),
    (
      'loan advert',
      (c) => (
        '127',
        c._pick(const [
          'Congratulations! You have received a loan offer of ETB 5,000.00. Dial *127# to accept. Ethio telecom in '
              'partnership with Siinqee Bank',
          'Dear customer, Your credit limit has been increased to ETB 4,000.00. Borrow now via *127#.',
          'Pay your loan on time and get up to ETB 15,000 next time. Thank you for using telebirr credit.',
          'Dear customer, Endekise loan of ETB 2,000 is now available for you. Dial *127# to get it now.',
          'Your telebirr credit request of ETB 1,000.00 is being processed. You will be notified shortly.',
          'ውድ ደንበኛ እስከ 10,000 ብር ብድር በቴሌብር ያግኙ። *127# ይደውሉ።',
          'Dear Customer, get a personal loan of up to ETB 500,000 from CBE. Visit your nearest branch.',
        ]),
        const Truth.none(),
      ),
    ),
    (
      'promo',
      (c) => (
        '127',
        'Congratulations! Pay with telebirr and win up to ETB 10,000 cashback. Dial *127# now.',
        const Truth.none(),
      ),
    ),
  ];
}
