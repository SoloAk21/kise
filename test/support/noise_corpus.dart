/// Messages from banks and wallets that name a sum but move no money: adverts, announcements and
/// look-alikes (requests, reminders, codes, failures, rates). Built from the shapes Ethiopian banks,
/// wallets and Ethio telecom use, in English, Amharic and Afaan Oromoo, with random products, sums,
/// dates and spacing. Kise must read none of them as a transaction.
library;

import 'dart:math';

class Noise {
  const Noise(this.kind, this.template, this.sender, this.body);

  /// "advert", "announcement" or "lookalike".
  final String kind;
  final String template;
  final String sender;
  final String body;
}

// Sender, bank name, its app or wallet, and USSD code.
const _brands = <(String, String, String, String)>[
  ('CBE', 'Commercial Bank of Ethiopia', 'CBE Birr', '*847#'),
  ('CBE', 'CBE', 'CBE Mobile Banking', '*889#'),
  ('BoA', 'Bank of Abyssinia', 'Apollo', '*815#'),
  ('BoA', 'BoA', 'Apollo Digital', '*815#'),
  ('Dashen', 'Dashen Bank', 'Amole', '*996#'),
  ('Dashen', 'Dashen Bank', 'Dashen Super App', '*721#'),
  ('Awash', 'Awash Bank', 'Awash Birr', '*901#'),
  ('Awash', 'Awash Bank', 'Awash Wise', '*901#'),
  ('Coopbank', 'Cooperative Bank of Oromia', 'Coopay-ebirr', '*841#'),
  ('Coopbank', 'Coopbank', 'Michu', '*841#'),
  ('127', 'Ethio telecom', 'telebirr', '*127#'),
  ('127', 'telebirr', 'Endekise', '*127#'),
  ('127', 'telebirr', 'Mela', '*127#'),
  ('127', 'telebirr', 'Sanduq', '*127#'),
  ('MPESA', 'Safaricom Ethiopia', 'M-PESA', '*733#'),
  ('MPESA', 'M-PESA', 'Mpesa Safaricom app', '*733#'),
  ('Hibret', 'Hibret Bank', 'HibirPay', '*811#'),
  ('Wegagen', 'Wegagen Bank', 'WeBirr', '*866#'),
  ('Nib', 'Nib International Bank', 'Nib Mobile', '*802#'),
  ('Zemen', 'Zemen Bank', 'Zemen Mobile', '*710#'),
  ('Abay', 'Abay Bank', 'Abay Mobile', '*812#'),
  ('BunnaBank', 'Bunna Bank', 'Bunna Mobile', '*855#'),
  ('Enat', 'Enat Bank', 'Enat Mobile', '*846#'),
  ('Siinqee', 'Siinqee Bank', 'Siinqee Mobile', '*767#'),
  ('Amhara', 'Amhara Bank', 'Amhara Mobile', '*946#'),
  ('Oromia', 'Oromia Bank', 'Oromia Mobile', '*840#'),
  ('Kacha', 'Kacha', 'Kacha Wallet', '*677#'),
  ('HelloCash', 'HelloCash', 'HelloCash', '*912#'),
];

const _holidays = ['Genna', 'Timket', 'Fasika', 'Eid al-Fitr', 'Eid al-Adha', 'Enkutatash', 'Meskel', 'New Year'];
const _prizes = ['a car', 'a smartphone', 'a laptop', 'gift vouchers', 'a house', 'airtime', 'a motorcycle', 'TVs'];
const _urls = ['https://bit.ly/3xK9p', 'https://onelink.to/apollo', 'www.bankofabyssinia.com', 'https://t.me/telebirr'];

class NoiseCorpus {
  NoiseCorpus(int seed) : _r = Random(seed);
  final Random _r;

  T _p<T>(List<T> l) => l[_r.nextInt(l.length)];
  int _d(int n) => int.parse(List.generate(n, (i) => i == 0 ? 1 + _r.nextInt(9) : _r.nextInt(10)).join());

  String _amt() {
    final v = _p(const [5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, 2000, 5000, 10000, 15000, 20000, 50000, 100000]);
    final s = _r.nextBool() ? '$v' : '$v'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return _r.nextInt(3) == 0 ? '$s.00' : s;
  }

  /// "ETB 500", "500 Birr", "Br 500", "500ETB", "500 ብር".
  String _money([String? a]) {
    final x = a ?? _amt();
    return switch (_r.nextInt(6)) {
      0 => 'ETB $x',
      1 => '$x Birr',
      2 => 'Br $x',
      3 => '${x}ETB',
      4 => 'ETB$x',
      _ => 'ETB $x',
    };
  }

  String _date() => _p([
    '${1 + _r.nextInt(28)} Jan 2027',
    '${(1 + _r.nextInt(28)).toString().padLeft(2, '0')}/01/2027',
    'December ${1 + _r.nextInt(30)}',
    'Tir ${1 + _r.nextInt(30)}',
    'this weekend',
    'end of the month',
  ]);
  String _pct() => '${_p(const [2, 3, 5, 7, 10, 12, 15, 20, 25, 50])}%';
  String _dear() =>
      _p(const ['Dear Customer, ', 'Dear valued customer, ', 'Dear customer ', '', 'Hello! ', 'Dear Client, ']);

  String _mess(String s) {
    var out = s;
    if (_r.nextDouble() < 0.25) out = out.replaceAll('. ', '.\n');
    if (_r.nextDouble() < 0.2) out = out.replaceFirst(' ', '  ');
    if (_r.nextDouble() < 0.15) out = out.toUpperCase();
    if (_r.nextDouble() < 0.2) {
      out = '$out ${_p(const ['T&C apply.', 'Ts&Cs apply', 'Thank you!', '#BankingMadeEasy', 'STOP to 8199'])}';
    }
    return out;
  }

  Noise next() {
    final roll = _r.nextInt(100);
    final kind = roll < 50
        ? 'advert'
        : roll < 70
        ? 'announcement'
        : 'lookalike';
    final list = switch (kind) {
      'advert' => _adverts,
      'announcement' => _announcements,
      _ => _lookalikes,
    };
    final (name, make) = list[_r.nextInt(list.length)];
    final b = _p(_brands);
    return Noise(kind, name, b.$1, _mess(make(this, b)));
  }

  static final List<(String, String Function(NoiseCorpus, (String, String, String, String)))> _adverts = [
    ('loan up to', (c, b) => '${c._dear()}get a ${b.$3} loan of up to ${c._money()} instantly. Dial ${b.$4} to apply.'),
    (
      'loan offer received',
      (c, b) => '${c._dear()}you have received a loan offer of ${c._money()} from ${b.$3}. Dial ${b.$4} to accept.',
    ),
    (
      'limit increased',
      (c, b) => '${c._dear()}your ${b.$3} credit limit has been increased to ${c._money()}. Borrow now via ${b.$4}.',
    ),
    (
      'cashback',
      (c, b) => 'Pay with ${b.$3} and get ${c._pct()} cashback up to ${c._money()}. Valid till ${c._date()}.',
    ),
    (
      'send and receive bonus',
      (c, b) => '${c._dear()}send ${c._money()} or more with ${b.$3} and receive ${c._money('10')} bonus!',
    ),
    (
      'receive bonus',
      (c, b) =>
          '${c._dear()}you will receive ${c._money()} bonus when you transfer ${c._money()} via ${b.$3} ${c._date()}.',
    ),
    (
      'win prize',
      (c, b) => 'Win ${c._p(_prizes)} or ${c._money()}! Pay with ${b.$3} and you could be the lucky winner. ${b.$2}',
    ),
    (
      'holiday remit',
      (c, b) =>
          'Celebrate ${c._p(_holidays)} with ${b.$2}! Receive money from abroad and get ${c._money()} gift for every \$100.',
    ),
    (
      'deposit earn',
      (c, b) => 'Deposit ${c._money()} or more in your ${b.$3} account and earn ${c._pct()} interest. ${b.$2}',
    ),
    (
      'download app',
      (c, b) =>
          '${c._dear()}download ${b.$3}, the digital bank of ${b.$2}, and get up to ${c._money()} instant loan. ${c._p(_urls)}',
    ),
    (
      'free transfer',
      (c, b) => '${b.$3}: Send money to any bank for free! Transfer up to ${c._money()} daily. Download ${b.$3} now.',
    ),
    (
      'discount',
      (c, b) => '${b.$3}: Pay at any merchant and get ${c._money()} discount on purchases above ${c._money()}.',
    ),
    (
      'airtime extra',
      (c, b) =>
          'Buy packages with ${b.$3} and get ${c._pct()} extra. Recharge ${c._money()} and get ${c._money()} airtime.',
    ),
    (
      'mini loan no collateral',
      (c, b) => '${b.$3} Mini Loan: Borrow ${c._money()} - ${c._amt()} with no collateral. Dial ${b.$4}.',
    ),
    (
      'salary advance',
      (c, b) => 'Get a salary advance of up to ${c._money()} through ${b.$3}. Repay on payday. ${b.$2}',
    ),
    (
      'save target',
      (c, b) => 'Save ${c._money()} every week with ${b.$3} and reach your goal. Start today via ${b.$4}.',
    ),
    (
      'refer friend',
      (c, b) => 'Invite a friend to ${b.$3} and you both receive ${c._money()} when they make their first transfer.',
    ),
    (
      'pay bills',
      (c, b) => 'Pay your water and electricity bills with ${b.$3} and win up to ${c._money()} every week!',
    ),
    (
      'lottery draw',
      (c, b) =>
          '${b.$2} lottery: every ${c._money()} deposited is a chance to win ${c._money('1,000,000')}. Draw on ${c._date()}.',
    ),
    ('school fees', (c, b) => 'Pay school fees with ${b.$3} and get ${c._pct()} off, up to ${c._money()}. ${b.$2}'),
    (
      'fuel',
      (c, b) => 'Buy fuel with ${b.$3} at any station and get ${c._money()} back on payments over ${c._money()}.',
    ),
    (
      'merchant',
      (c, b) => 'Merchants! Accept ${b.$3} payments and receive ${c._money()} bonus for your first 10 customers.',
    ),
    (
      'congrats eligible',
      (c, b) => 'Congratulations! You are eligible for a ${b.$3} loan of ${c._money()}. Dial ${b.$4} to get it now.',
    ),
    (
      'next time',
      (c, b) => 'Pay your loan on time and get up to ${c._money()} next time. Thank you for using ${b.$3}.',
    ),
    (
      'available for you',
      (c, b) => '${c._dear()}${b.$3} loan of ${c._money()} is now available for you. Dial ${b.$4} to get it.',
    ),
    ('am loan', (c, b) => 'ውድ ደንበኛ እስከ ${c._amt()} ብር ብድር በ${b.$3} ያግኙ። ${b.$4} ይደውሉ።'),
    ('am prize', (c, b) => 'በ${b.$3} ይክፈሉ እና እስከ ${c._amt()} ብር ይሸለሙ! ${b.$2}'),
    ('am discount', (c, b) => '${b.$3}ን ተጠቅመው ሲከፍሉ የ${c._pct()} ቅናሽ ያገኛሉ። እስከ ${c._amt()} ብር።'),
    (
      'am steps to a loan',
      (c, b) =>
          'ውድ ደንበኛችን! ወደ ${c._amt()} ብር ብድር የሚያደርስዎትን ጉዞ በ3 ቀላል ደረጃዎች ይጀምሩ፦ 1. ገንዘብ ገቢ ያድርጉ: ከTelebirr '
          'ወደ ${b.$2} ያስተላልፉ። 2. ግብይት ይፈጽሙ: በ${b.$3} ክፍያዎችን ያካሂዱ። ${b.$3}ን ያውርዱ ${c._p(_urls)} ለበለጠ መረጃ 8397',
    ),
    (
      'am borrow secret',
      (c, b) =>
          'እስከ ${c._amt()} ብር ለመበደር ሚስጥሩ ቀላል ነው! መደበኛ የወጪና ገቢ እንቅስቃሴ ያሳዩ፣ የመጀመሪያ ዙር ብድርዎን ከቀኑ በፊት ይክፈሉ። '
          'መተግበሪያውን ያውርዱ። https://onelink.to/${c._p(const ['pf962z', 'ab12cd', 'k9x7q2'])}',
    ),
    (
      'en steps to a loan',
      (c, b) =>
          'Dear Customer! Start your journey to a ${c._money()} loan in 3 steps: 1. Deposit money into ${b.$2}. '
          '2. Pay and transfer with ${b.$3}. 3. Unlock your loan. Download ${b.$3}: https://onelink.to/${c._d(6)}',
    ),
    ('am remit', (c, b) => 'ከውጭ የሚላክልዎትን ገንዘብ በ${b.$2} ይቀበሉ እና ለእያንዳንዱ 100 ዶላር ${c._amt()} ብር ስጦታ ያግኙ።'),
    ('om loan', (c, b) => 'Maamila kabajamoo, ${b.$3} irraa hanga ${c._money()} liqii argadhu. ${b.$4} bilbili.'),
    ('om prize', (c, b) => '${b.$3}n kaffaluun hanga ${c._money()} badhaasa mo\'adhu! ${b.$2}'),
  ];

  static final List<(String, String Function(NoiseCorpus, (String, String, String, String)))> _announcements = [
    (
      'atm limit',
      (c, b) =>
          '${c._dear()}${b.$2} announces that from ${c._date()} the ATM withdrawal limit is increased to ${c._money()} per day.',
    ),
    ('transfer limit', (c, b) => '${c._dear()}the daily ${b.$3} transfer limit is now ${c._money()}. ${b.$2}'),
    (
      'fee change',
      (c, b) =>
          '${c._dear()}from ${c._date()} the service charge for transfers above ${c._money()} will be ${c._money('5')}.',
    ),
    (
      'annual fee notice',
      (c, b) =>
          '${c._dear()}an annual card fee of ${c._money('150')} will be charged on ${c._date()}. Keep enough balance.',
    ),
    (
      'fraud warning',
      (c, b) =>
          '${c._dear()}${b.$2} will never ask your PIN. Beware of fraudsters asking you to send ${c._money()} to unlock your account.',
    ),
    (
      'exchange rate',
      (c, b) =>
          '${b.$2} exchange rate today: 1 USD = ${100 + c._r.nextInt(80)}.${c._d(2)} ETB, 1 EUR = ${120 + c._r.nextInt(80)}.${c._d(2)} ETB.',
    ),
    (
      'interest rate',
      (c, b) =>
          '${c._dear()}the saving interest rate is revised to ${c._pct()} from ${c._date()}. Minimum balance ${c._money()}.',
    ),
    (
      'maintenance',
      (c, b) =>
          '${b.$3} will be unavailable on ${c._date()} from 01:00 to 05:00 for maintenance. Transfers above ${c._money()} may be delayed.',
    ),
    (
      'holiday hours',
      (c, b) =>
          'Happy ${c._p(_holidays)}! ${b.$2} branches are closed on ${c._date()}. Use ${b.$3} to send up to ${c._money()} any time.',
    ),
    (
      'new branch',
      (c, b) =>
          '${b.$2} opened a new branch in ${c._p(const ['Bole', 'Hawassa', 'Adama', 'Bahir Dar', 'Mekelle', 'Jimma'])}. Open an account with ${c._money('100')}.',
    ),
    (
      'kyc update',
      (c, b) =>
          '${c._dear()}update your ID by ${c._date()} or transactions above ${c._money()} will be limited. ${b.$2}',
    ),
    ('fayda', (c, b) => 'Link your Fayda ID to your ${b.$3} account to keep sending more than ${c._money()} a day.'),
    (
      'winner announced',
      (c, b) =>
          '${b.$2} congratulates the winners of the ${c._money('1,000,000')} draw. Thank you for banking with us.',
    ),
    (
      'statement ready',
      (c, b) =>
          'Your ${b.$3} statement for ${c._date()} is ready. Total transactions: ${c._money()}. Visit any branch.',
    ),
    ('agm', (c, b) => '${b.$2} shareholders: the dividend of ${c._money()} per share will be paid from ${c._date()}.'),
    ('am announcement', (c, b) => 'ውድ ደንበኛችን ከ${c._date()} ጀምሮ የዕለት የማስተላለፊያ ገደብ ${c._amt()} ብር ሆኗል። ${b.$2}'),
    ('am fraud', (c, b) => '${b.$2} የሚስጥር ቁጥርዎን በፍጹም አይጠይቅም። ${c._amt()} ብር ላኩ የሚሉ አጭበርባሪዎችን ይጠንቀቁ።'),
  ];

  static final List<(String, String Function(NoiseCorpus, (String, String, String, String)))> _lookalikes = [
    (
      'payment request',
      (c, b) =>
          '${c._p(const ['Abebe Kebede', 'Hana Tesfaye', 'Selam Shop'])} has requested ${c._money()} from you via ${b.$3}. Dial ${b.$4} to approve.',
    ),
    (
      'confirm send',
      (c, b) => 'You are about to send ${c._money()} to 2519${c._d(8)}. Reply 1 to confirm or 2 to cancel.',
    ),
    (
      'otp with amount',
      (c, b) => 'Your OTP for the transfer of ${c._money()} is ${c._d(6)}. Do not share it with anyone.',
    ),
    (
      'verification',
      (c, b) => '${c._d(6)} is your ${b.$3} verification code for payment of ${c._money()}. It expires in 5 minutes.',
    ),
    ('failed', (c, b) => '${c._dear()}your transfer of ${c._money()} to 1000${c._d(9)} failed. Please try again.'),
    ('insufficient', (c, b) => '${c._dear()}transaction of ${c._money()} was declined due to insufficient balance.'),
    ('pending', (c, b) => 'Your transfer of ${c._money()} is being processed. You will be notified shortly.'),
    ('scheduled', (c, b) => '${c._dear()}your standing order of ${c._money()} will be debited on ${c._date()}.'),
    (
      'loan due',
      (c, b) => '${c._dear()}your ${b.$3} loan of ${c._money()} is due on ${c._date()}. Please repay to avoid penalty.',
    ),
    ('loan reminder am', (c, b) => 'ውድ ደንበኛ የ${c._amt()} ብር ብድርዎ በ${c._date()} ይከፈላል። እባክዎ በሰዓቱ ይክፈሉ።'),
    ('on hold', (c, b) => '${c._dear()}${c._money()} on your account is on hold for a pending card payment.'),
    ('cancelled', (c, b) => 'Your request to withdraw ${c._money()} was cancelled. No money was taken.'),
    ('limit reached', (c, b) => 'You have reached your daily limit of ${c._money()}. Try again tomorrow.'),
    (
      'cash waiting',
      (c, b) => '${c._dear()}your money request of ${c._money()} is waiting for approval by the sender.',
    ),
    (
      'card ready',
      (c, b) =>
          'Your ${b.$2} debit card is ready for collection. Annual fee ${c._money('150')} applies after activation.',
    ),
    (
      'balance enquiry fail',
      (c, b) => 'Balance enquiry failed. Service charge of ${c._money('0.50')} was not applied. Please retry.',
    ),
    ('rejected', (c, b) => 'Your loan application of ${c._money()} was rejected. Contact ${b.$2} for details.'),
    (
      'reversal pending',
      (c, b) => 'A reversal of ${c._money()} has been requested and will be completed within 3 working days.',
    ),
    ('quote', (c, b) => 'To send ${c._money()} abroad the fee is ${c._money('250')}. Reply YES to continue.'),
    ('reminder save', (c, b) => 'Reminder: save ${c._money()} today to stay on track with your ${b.$3} goal.'),
  ];
}
