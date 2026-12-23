/// On-device parser for Ethiopian bank and wallet transaction SMS.
///
/// Pure Dart: no I/O, no clock, no globals. [parseSms] never throws; anything it
/// cannot understand returns null and is shown to the user as "unrecognised".
library;

import '../model/models.dart';
import 'providers.dart';

/// Parses [body] sent by [sender]. Returns null for non-bank senders, notices,
/// OTPs, failed transactions and anything without an amount.
ParsedSms? parseSms(String sender, String body) {
  try {
    final provider = providerForSender(sender);
    if (provider == null) return null;
    return parseBody(provider.id, body);
  } catch (_) {
    return null; // A hostile or odd message must never crash the import.
  }
}

/// Parses a message already attributed to [providerId].
ParsedSms? parseBody(String providerId, String rawBody) {
  if (rawBody.length > 2000) return null; // Not a transaction alert; bounds regex work.
  final body = _clean(rawBody);
  final low = body.toLowerCase();
  if (_isNotice(low)) return null;
  if (_notWalletMoney.hasMatch(low)) return null;

  final anchored = _firstSum(body);
  final amount = anchored ?? _fallbackAmount(body);
  if (amount == null || amount <= 0) return null;

  final (direction, strongVerb) = _direction(low);
  if (direction == null) return null;
  final balance = _balance(body, providerId);
  final reference = _reference(body);
  // An advert or offer ("a loan offer of ETB 5,000", "borrow up to ETB 15,000", "your limit has been
  // increased") names a sum but moves nothing; real alerts carry a balance or a transaction number.
  if (balance == null && reference == null && _offerRe.hasMatch(low)) return null;
  // Unsure when the amount was found only as "some figure in the message" with nothing to check it
  // against (no balance, no reference), or the direction came from a weak word such as "Dr" and no
  // balance confirms it. Those are booked but shown for checking.
  final confidence = (anchored == null && balance == null && reference == null) || (!strongVerb && balance == null)
      ? Confidence.medium
      : Confidence.high;

  final counterparty = _counterparty(body, low, direction);
  // Without the transaction number: "DT2AGENTJ5" is not an agent.
  final words = reference == null || !_digit.hasMatch(reference) ? low : low.replaceAll(reference.toLowerCase(), ' ');
  var kind = _isSavingsMove(low) ? TxKind.transfer : _kind(words, direction);
  // "Credited by Selam Bekele with ETB …": money from a named person is a transfer.
  if (kind == TxKind.other && counterparty != null) kind = TxKind.transfer;

  var fee = _sumAll(body, _feeRes);
  final vat = _first(body, _vatRes) ?? 0;
  final total = _first(body, _totalRes);
  if (fee == 0 && vat == 0 && total != null && total > amount) {
    fee = _round(total - amount); // "Including Service Charge + VAT … your total is ETB X"
  }
  // VAT is 15 % of the service charge, so a message that prints only the VAT ("To 1000… In Commercial
  // Bank of Ethiopia VAT: 2.25") still tells the charge: 15.00.
  if (fee == 0 && vat > 0) fee = _round(vat / 0.15);
  // "Service Charge of ETB0.50 and VAT(15%) of ETB0.08 with a total of ETB120.61" on ETB 120.00: the
  // total carries a levy the message does not name (the 5 % disaster levy, 0.03). The total is what left.
  if (total != null && total > amount && fee + vat > 0) {
    final unnamed = _round(total - amount - fee - vat);
    if (unnamed > 0 && unnamed <= fee) fee = _round(fee + unnamed);
  }
  // "debited with ETB 40,011.50 including Service charge 10.00 and VAT 1.50": the charges are
  // inside the figure, so what was sent is 40,000.00. Counting them again overstated spending.
  var net = amount;
  // CBE also writes "transferred ETB 300.61 … with total of ETB 300.61": the total is the figure.
  if (anchored != null && fee + vat > 0 && fee + vat < amount && (_including.hasMatch(body) || total == amount)) {
    net = _round(amount - fee - vat);
  }
  // A plain debit that carries a transfer charge is money sent to another account or wallet.
  if (kind == TxKind.other && direction == Direction.debit && fee + vat > 0) kind = TxKind.transfer;

  return ParsedSms(
    providerId: providerId,
    direction: direction,
    kind: kind,
    amount: net,
    fee: _round(fee),
    vat: _round(vat),
    balance: balance,
    counterparty: counterparty,
    reference: reference,
    accountHint: _accountHint(body, direction),
    confidence: confidence,
    ownMove: _isSavingsMove(low),
  );
}

/// The bank's own link to this transaction's receipt (CBE, telebirr and others print one), never a
/// link that is the same in every message (Telegram, surveys, app stores).
String? receiptUrl(String body) {
  for (final m in _https.allMatches(body)) {
    var url = m.group(0)!;
    while (url.endsWith('.') || url.endsWith(')')) {
      url = url.substring(0, url.length - 1);
    }
    if (_sharedLink.hasMatch(url)) continue;
    if (!_digit.hasMatch(url)) continue; // A receipt link carries the transaction's number.
    return url;
  }
  return null;
}

const _months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];

/// The date and time written in a message or a statement line, if any. Ethiopian banks write the
/// day first (16/12/2026), so day-first is assumed for slashed dates.
DateTime? textDate(String text) {
  int t(String? v) => int.tryParse(v ?? '') ?? 0;
  DateTime? ok(int y, int mo, int d, int h, int mi, int sec) {
    if (y < 100) y += 2000;
    if (y < 2000 || y > 2100 || mo < 1 || mo > 12 || d < 1 || d > 31 || h > 23 || mi > 59) return null;
    final v = DateTime(y, mo, d, h, mi, sec);
    return v.month == mo ? v : null; // 31/02 is not a date.
  }

  int hour(String? h, String? ampm) {
    var v = t(h);
    final a = ampm?.toLowerCase();
    if (a == 'pm' && v < 12) v += 12;
    if (a == 'am' && v == 12) v = 0;
    return v;
  }

  var m = _dateIso.firstMatch(text);
  if (m != null) return ok(t(m[1]), t(m[2]), t(m[3]), hour(m[4], m[7]), t(m[5]), t(m[6]));
  m = _dateDmy.firstMatch(text);
  if (m != null) return ok(t(m[3]), t(m[2]), t(m[1]), hour(m[4], m[7]), t(m[5]), t(m[6]));
  m = _dateDMonY.firstMatch(text);
  if (m != null) {
    final mo = _months.indexOf(m[2]!.toLowerCase()) + 1;
    if (mo > 0) return ok(t(m[3]), mo, t(m[1]), hour(m[4], m[7]), t(m[5]), t(m[6]));
  }
  m = _dateMonDY.firstMatch(text);
  if (m != null) {
    final mo = _months.indexOf(m[1]!.toLowerCase()) + 1;
    if (mo > 0) return ok(t(m[3]), mo, t(m[2]), hour(m[4], m[7]), t(m[5]), t(m[6]));
  }
  return null;
}

/// What kind of message a bank or wallet sent (stage 1 of the pipeline). [notice] is about money
/// that does not move this account: spending on a credit line, airtime someone sent.
enum SmsClass { transaction, notice, failed, security, promo, other }

// Spending on a telebirr credit line (Endekise, Ethiotel Credit) leaves the wallet as it is: the
// repayment later is what leaves it. Airtime someone bought for you is not money in the wallet.
final _notWalletMoney = _lo(
  r'\bused (?:etb|birr)\s*[\d,.]+ credit amount|'
  r'received (?:etb|birr|br\.?)?\s*[\d,.]+\s*(?:etb|birr|br\.?)?\s*airtime\b|\bhave successfully activated\b|'
  // Reward points, lottery tickets and the airtime-only bonus account are not wallet money.
  r'\breceived \d+ (?:points?|lottery tickets?)\b|\bbonus account balance\b|\bhave got (?:etb|birr) ?[\d,.]+ bonus\b|'
  // Offers and limits: what could be borrowed, not what was.
  r'\bawarded an? (?:etb|birr)\b|\b(?:credit|loan) limit is\b|\beligible\b|\byou can borrow\b|\bborrow up to\b',
);

final _failedRe = _re(
  r'\b(failed|unsuccessful|declined|insufficient|was not successful|could not be completed|'
  r'not processed|rejected|cancelled|canceled|has not been successful|failure response)\b|አልተሳካም|አልተሳካ|ውድቅ',
);
final _securityRe = _re(
  r'\b(otp|one[- ]time password|verification code|password|passcode|activation code|pin code|pin|security code|'
  r'log ?in|logged in|new device)\b|የማረጋገጫ ኮድ|ሚስጥር ቁጥር|ፒን',
);
final _promoRe = _re(
  r'\b(win|wins|winner|won|congratulations|offer|discount|promo|promotion|bonus|lottery|'
  r'campaign|subscribe|download|click|visit|dial \*|free|cashback|chance|prize|survey|'
  r'discounts|bonuses|rewards?|get rewarded)\b|ይሸለሙ|ቅናሽ|ሽልማት|ዕድል|ተሸላሚ|ጉርሻ',
);

// Money set aside or a payment coming up: nothing moved yet. Only used once reading gave up, so a
// repayment that also says "your next due date is …" is still read.
final _heldOrDue = _lo(
  r'\b(?:is|are|has been|have been) (?:locked|on hold|held|blocked)\b|\b(?:is|are|will be) due\b|'
  r'\boutstanding credit balance is\b|'
  r'\bdue (?:date|on)\b|\bplease (?:repay|pay)\b|\bremind',
);

/// Sorts a message from [providerId]. Only [SmsClass.other] messages that still mention money are
/// worth showing as "couldn't read"; failed payments, codes and adverts move no money.
SmsClass classifySms(String providerId, String body) {
  if (parseBody(providerId, body) != null) return SmsClass.transaction;
  return whyNotParsed(body);
}

/// The class of a message [parseBody] gave up on.
SmsClass whyNotParsed(String rawBody) {
  final body = _clean(rawBody);
  final low = body.toLowerCase();
  if (_notWalletMoney.hasMatch(low) || _heldOrDue.hasMatch(low)) return SmsClass.notice;
  if (_offerRe.hasMatch(low)) return SmsClass.promo;
  if (_securityRe.hasMatch(body)) return SmsClass.security;
  if (_failedRe.hasMatch(body)) return SmsClass.failed;
  if (_promoRe.hasMatch(body)) return SmsClass.promo;
  return SmsClass.other;
}

// ---------------------------------------------------------------------------
// Helpers

// Compiled once: the parser runs on every message in the inbox.
const time = r'(?:[ T,]+(?:at\s+)?(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(am|pm)?)?';
final _dateIso = RegExp('\\b(\\d{4})-(\\d{1,2})-(\\d{1,2})$time', caseSensitive: false);
final _dateDmy = RegExp('\\b(\\d{1,2})[/.-](\\d{1,2})[/.-](\\d{2,4})$time', caseSensitive: false);
final _dateDMonY = RegExp('\\b(\\d{1,2})[- ]([A-Za-z]{3})[A-Za-z]*[- ,]+(\\d{2,4})$time', caseSensitive: false);
final _dateMonDY = RegExp('\\b([A-Za-z]{3})[A-Za-z]* (\\d{1,2}),? (\\d{4})$time', caseSensitive: false);
final _fayda = RegExp(r'Link your Fayda[^\n]*', caseSensitive: false);
final _safetyWords = RegExp(r'never\s+ask|do\s+not\s*share|don.t\s+share|never\s+share', caseSensitive: false);
// A full stop ends a sentence only before a space: "ETB 3.09 Alert: never share…" is one sentence.
final _sentence = RegExp(r'(?:[^.\n]|\.(?!\s|$))+\.?');
final _safetyStart = RegExp(
  r'\balert\b|\bplease\b|\bnever\b|\bdo not\b|\bdon.t\b|\S+ (?:bank )?will never',
  caseSensitive: false,
);
final _spaces = RegExp(r'\s+');
final _https = RegExp(r'https://[^\s,]+');
final _digit = RegExp(r'\d');
final _atm = RegExp(r'\batm\b');
final _pos = RegExp(r'\bpos\b');
final _maskedOnly = RegExp(r'^[\d*\s]+$');

const _num = r'(-?\d[\d,]*(?:\.\d+)?|\.\d+)';
const _cur = r'(?:ETB|Birr|Br\.?|ብር)';

// Not the tail of a longer figure or of a masked account: "7,500.00 ETB" is not 500, and
// "1*23 ብር 1,250.00" (account 1*23, then the sum) is not 23 birr.
// Nor a phone number standing before the currency ("ከ 251900000002 ETB 200.00").
const _noDigit = r'(?<![A-Za-z0-9*•.,])(?!\d{9,}(?![\d.,]))';

RegExp _re(String p) => RegExp(p, caseSensitive: false);

/// For patterns run on the lower-cased message: case-sensitive matching is several times faster, and
/// these run on every message.
RegExp _lo(String p) => RegExp(p);

// Phones and gateways leave invisible characters in some messages: a private-use glyph between two
// figures ("ETB1.75\uF8FDETB0.09"), zero-width marks inside words. The first is a gap, the rest nothing.
final _privateUse = RegExp('[\uE000-\uF8FF]');
final _zeroWidth = RegExp('[\u200B-\u200F\u2060\uFEFF]');

/// [s] without the invisible characters above.
String withoutInvisibles(String s) {
  var t = s;
  if (_privateUse.hasMatch(t)) t = t.replaceAll(_privateUse, ' ');
  if (_zeroWidth.hasMatch(t)) t = t.replaceAll(_zeroWidth, '');
  return t;
}

/// A sentence without its safety warning. What stands before the warning stays when it holds a figure:
/// banks often forget the full stop after the balance.
String _withoutWarning(String s) {
  if (!_safetyWords.hasMatch(s)) return s;
  final before = s.substring(0, _safetyStart.firstMatch(s)?.start ?? 0);
  return _digit.hasMatch(before) ? before : '';
}

String _clean(String s) {
  var t = withoutInvisibles(s);
  if (t.contains('Fayda') || t.contains('fayda')) t = t.replaceAll(_fayda, '');
  // Safety footers ("Alert: Awash Bank will never ask for your PIN, password, or OTP…") are not
  // notices about this transaction; left in, they made whole alerts look like OTP messages.
  // Each sentence is looked at once (a single pattern tried at every position was quadratic and
  // took most of the parsing time).
  if (_safetyWords.hasMatch(t)) {
    t = t.replaceAllMapped(_sentence, (m) => _withoutWarning(m[0]!));
  }
  return _unglue(t.replaceAll(_spaces, ' ').trim());
}

// Long messages arrive in parts, and some phones and banks lose the space where two parts or two
// template fields meet: "credited with7,500.00 ETB", "Your current balanceis ETB", "on2026-11-20".
// Read as it stands, the first of these was booked as 500. Putting the space back is always safe:
// each pattern joins two words that are never one word.
// Several short patterns, not one long one: the engine scans each of these four times faster.
final _glued = [
  RegExp(r'(?:^|\s)(?:with|is|by|on|at|to|from|of|for)\d'),
  RegExp(r'(?:with|is|by|of|balance|account)(?:ETB|Birr)'),
  RegExp(r'(?:alance|umber|fee|mount)is'),
  RegExp(r'(?:ebited|redited|account)(?:with|by|from)'),
  RegExp(r'[Yy]our[Cc]urrent|[Cc]urrent(?:balance|account)'),
  RegExp(r'\d\d(?:with|by|from|on)\s'),
  RegExp(r'\s(?:by|from|to)[A-Z][A-Za-z]'),
  RegExp(r'[A-Za-z]with ETB'),
  RegExp(r'[A-Z0-9](?:Feedback:|Receipt:|For help|Link your)'),
  RegExp(r'%2[06]'),
];
final _gluedJoins = <(RegExp, String Function(Match))>[
  (RegExp('%20'), (_) => ' '),
  (RegExp('%26'), (_) => '&'),
  (RegExp(r'(^|\s)(with|is|by|on|at|to|from|of|for)(?=\d)'), (m) => '${m[1]}${m[2]} '),
  (RegExp(r'\b([Yy]our)(?=[Cc]urrent)'), (m) => '${m[1]} '),
  (RegExp(r'\b([Cc]urrent)(?=balance|account)'), (m) => '${m[1]} '),
  (RegExp(r'\b([Bb]alance|number|fee|amount)(?=is\b|is(?:ETB|Birr))'), (m) => '${m[1]} '),
  (RegExp(r'\b([Dd]ebited|[Cc]redited|account)(?=(?:with|by|from)\b|with(?:ETB|Birr))'), (m) => '${m[1]} '),
  (RegExp(r'(\d\d)(?=(?:with|by|from|on)\s)'), (m) => '${m[1]} '),
  (RegExp(r'\b(with|is|by|of|balance|account)(?=(?:ETB|Birr)\s?[\d.])'), (m) => '${m[1]} '),
  (RegExp(r'([A-Z]|[a-z]{3}(?<!here))(?=with (?:ETB|Birr))'), (m) => '${m[1]} '),
  (RegExp(r'(\s(?:by|from|to))(?=[A-Z][A-Za-z])'), (m) => '${m[1]} '),
  (RegExp(r'([A-Z0-9])(?=Feedback:|Receipt:|For help|Link your)'), (m) => '${m[1]} '),
];

String _unglue(String s) {
  if (!_glued.any((r) => r.hasMatch(s))) return s;
  var t = s;
  for (final (re, put) in _gluedJoins) {
    t = t.replaceAllMapped(re, put);
  }
  return t;
}

double? toAmount(String raw) {
  var s = raw.replaceAll(',', '').trim();
  if (s.startsWith('-')) s = s.substring(1);
  if (s.startsWith('.')) s = '0$s';
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return v;
}

double _round(double v) => (v * 100).roundToDouble() / 100;

double? _first(String body, List<RegExp> res) {
  for (final r in res) {
    final m = r.firstMatch(body);
    if (m != null) {
      final v = toAmount(m.group(1)!);
      if (v != null) return v;
    }
  }
  return null;
}

/// The first figure in [res] order that can be a sum of money.
double? _firstSum(String body) {
  for (final r in _amountRes) {
    for (final m in r.allMatches(body)) {
      final raw = m.group(1)!;
      if (_notMoney(raw)) continue;
      final v = toAmount(raw);
      if (v != null) return v;
    }
  }
  return null;
}

/// Nine or more digits with neither a comma nor a decimal point: a phone, account or transaction
/// number. "ከ 251900000002 ETB 200.00" must never be booked as 251 billion birr.
bool _notMoney(String raw) => raw.length >= 9 && !raw.contains(',') && !raw.contains('.');

double _sumAll(String body, List<RegExp> res) {
  var sum = 0.0;
  for (final r in res) {
    final m = r.firstMatch(body);
    if (m != null) sum += toAmount(m.group(1)!) ?? 0;
  }
  return sum;
}

final _noticeRe = _lo(
  r'\b(otp|one[- ]time password|verification code|password|pin code|failed|unsuccessful|'
  r'insufficient|declined|was not successful|has not been successful|could not be completed)\b',
);

final _reversal = _lo(r'\b(reversal|reversed|refund(?:ed)?)\b');

// "Credited … as reversal of a failed transaction" is money back, not a failure.
bool _isNotice(String body) => _noticeRe.hasMatch(body) && !_reversal.hasMatch(body);

// Amount: the figure attached to the main verb, never the balance or the charge.
final _amountRes = <RegExp>[
  _re(
    '(?:transferred|sent|paid|received|deposited|recharged|withdrawn|repaid|won|'
    'debited with|credited with|request to withdraw|successfully withdraw|withdrawal of|debit transaction of|credit transaction of|'
    'transfer of|payment of|purchase of)\\s*$_cur\\s*$_num',
  ),
  _re('(?:credited by|debited for) .{1,80}? with\\s*$_cur\\s*$_num'),
  // telebirr: "You have paid one-time fee of ETB 100.00 for Mastercard … issuance": the fee is the payment.
  _re(
    'paid (?:an? )?(?:one[- ]time |monthly |annual |yearly )?(?:fee|charge|subscription)(?: fee)? of\\s*$_cur\\s*$_num',
  ),
  _re('received (?:a |an )?(?:salary|payment|refund|cashback|bonus) of\\s*$_cur?\\s*$_num'),
  _re('(?:debited|credited) (?:by )?$_cur\\s*$_num'), // "debited by ETB 450.00", "debited ETB 1,000.00"
  _re(
    '$_cur\\s*$_num\\s*(?:sent to|(?:has been )?paid to|received from|has been (?:debited|credited|deposited)|ገቢ|ወጪ)',
  ), // M-PESA, Awash, CBE Amharic
  // telebirr credit lines: "paid a credit amount of ETB 72.31", "The paid amount is ETB 4,556.00",
  // "The credit amount is ETB 1,000.00".
  _re('(?:credit amount of|paid amount is|credit amount is|loan of)\\s*$_cur\\s*$_num'),
  _re('$_cur\\s*$_num\\s*is paid on'), // CBE Fast Loan: "ETB 5300.00 is paid on 12 Dec, 2026 for Loan Id"

  _re(
    '(?:transfer of|sent|repaid|received|debited|credited|transferred|transfered|withdrawn|paid)(?: with)?\\s+$_num\\s*$_cur',
  ),
  _re('(?:debited|credited)\\s+$_num'), // "debited 2000 on 2026-05-02"
  _re('$_noDigit$_num\\s*ብር\\s*(?:ለ|ከ)'), // M-PESA Amharic: "100.00 ብር ለ…" / "ከ…"
  _re('(?:received|credited)\\s+$_num'),
];

double? _fallbackAmount(String body) {
  // Fallback: first currency figure ("ETB 500" or "500 Birr") that is not a balance or a charge.
  for (final m in _currencyFigure.allMatches(body)) {
    if (_notMoney((m.group(1) ?? m.group(2))!)) continue;
    final before = body.substring(0, m.start).toLowerCase();
    final tail = before.length > 30 ? before.substring(before.length - 30) : before;
    if (_balWord.hasMatch(tail) ||
        tail.contains('ቀሪ') ||
        tail.contains('charge') ||
        tail.contains('vat') ||
        tail.contains('fee') ||
        tail.contains('total')) {
      continue;
    }
    return toAmount((m.group(1) ?? m.group(2))!);
  }
  return null;
}

// A figure after a currency, or before one; never letters glued on ("D9SF6BR7VH" is a reference,
// not 6 birr).
final _currencyFigure = _re('(?<![A-Za-z0-9])$_cur\\s*$_num|$_noDigit$_num\\s*$_cur(?![A-Za-z])');
final _balWord = _lo(r'\bbal(?:ance)?\b|\blimit\b');

final _debitWords = _lo(
  r'(debited|have transferred|successfully transferred|successfully transfered|transferred|transfered|have sent|you sent|'
  r'have paid|you paid|\d sent to|transfer of [\d,.]+ (?:etb|birr) (?:to|was successful)|transfer of (?:etb|birr) ?[\d,.]+ (?:to (?!your)|sent)|is paid on [^.]{0,30}for loan|'
  r'withdrawal|withdrawn|recharged|repaid|purchase|debit transaction|payment of|'
  r'deposited etb ?[\d,.]+ to (?!your)|paid a credit amount|credit amount has been (?:partially |fully )?paid|'
  r'request to withdraw .{0,250}?successfully completed|\d (?:has been )?paid to|ልከዋል|ከፍለዋል|ተቀንሷል|አስተላልፈዋል|ወጪ (?:ተደርጓል|ሆኗል))',
);
final _creditWords = _lo(
  r'(credited|have received|you received|received etb|received [\d,.]+|won etb|credit transaction|has been disbursed|'
  r'reversed|refund|transaction is made to your account|deposited etb ?[\d,.]+ to your|credit request with [^.]{0,40}is successful|'
  r'\d received from|ተቀብለዋል|ገቢ (?:ተደርጓል|ተደርጓዋል|ሆኗል|አድርገዋል)|ገብቷል)',
);

// Weaker words, used only when no verb above is present. Cover the shorter formats of
// smaller banks ("Amt ETB 500.00 Cr", "ETB 300 has been deposited to your account").
final _weakDebitWords = _lo(
  r'(\bdr\.?\b|\bdebit\b|withdrew|cash ?out|purchased|bought|spent|deducted|charged|'
  r'ወጪ|ተከፍሏል|ተላልፏል|ተቀናሽ)',
);
final _weakCreditWords = _lo(
  r'(\bcr\.?\b|\bcredit\b|deposited (?:in)?to your|has been deposited|cash deposit|deposit of|'
  r'salary|loaded|added to your|ገቢ|ተቀማጭ)',
);

// "KULU NETWORK PLC has transferred ETB 5,000.00 to your account" (Dashen, Awash) is money in; read by
// its verb alone it was booked as spending. telebirr Amharic: "ከ … ወደ ቴሌብር አካውንትዎ … ተላልፏል".
final _intoYours = _lo(
  r'\bhas (?:transferred|transfered|sent|deposited|paid) (?:etb|birr|br\.?)?\s*[\d,.]+ (?:[a-z]+ ){0,5}to your\b|ወደ (?:ቴሌብር )?(?:አካውንትዎ|ሂሳብዎ|ሒሳብዎ)',
);
final _fromYours = _lo(r'\bfrom your\b|\byou (?:have|has) ');
final _savingsPot = _lo(
  r'\bsuccessfully (?:(deposited) (?:etb|birr)\s*[\d,.]+ to|(?:withdraw|withdrawn) (?:etb|birr)\s*[\d,.]+ from) your saving account',
);

/// Money moved between the wallet and its own savings pot: neither spending nor income.
bool _isSavingsMove(String low) => _savingsPot.hasMatch(low);

/// The verb that appears first in the lower-cased message decides the direction; also whether a
/// strong verb ("debited", "received") was there, or only a weak one ("Dr", "salary").
(Direction?, bool) _direction(String low) {
  // Whose account it went to settles it, whatever verb comes first.
  if (_intoYours.hasMatch(low) && !_fromYours.hasMatch(low)) return (Direction.credit, true);
  // telebirr's savings pot: money put in it leaves the wallet, money taken out of it comes back.
  final pot = _savingsPot.firstMatch(low);
  if (pot != null) return (pot[1] != null ? Direction.debit : Direction.credit, true);
  final sd = _debitWords.firstMatch(low), sc = _creditWords.firstMatch(low);
  final d = sd ?? (sc != null ? null : _weakDebitWords.firstMatch(low));
  final c = sc ?? (sd != null ? null : _weakCreditWords.firstMatch(low));
  final strong = sd != null || sc != null;
  if (d == null && c == null) return (null, false);
  if (d == null) return (Direction.credit, strong);
  if (c == null) return (Direction.debit, strong);
  return (c.start < d.start ? Direction.credit : Direction.debit, strong);
}

// Cash paid in at an agent: "credited with ETB 7,000.00 … via telebirr agent 123456".
final _viaAgent = _lo(r'\bvia (?:\S+ )?agent\b');
// M-PESA: "you have bought a Safaricom bundle of 5.00 Birr".
final _bundle = _lo(r'\b(?:bought|purchased) an? [^.]{0,25}?\bbundle\b');
// "repaid", never "prepaid" (a prepaid card is not a loan).
final _repaid = _lo(r'(?<![a-z])repaid');

// CBE Birr: "you paid 250.00Br. to 123456 - The … Office in the … Payment on": an office, not a person.
final _officePaid = _lo(r'\byou paid\b.{0,160}\bpayment on\b');

TxKind _kind(String low, Direction dir) {
  final b = low;
  // Money coming back (a refund, a reversed payment, cashback) is not a transfer from someone.
  if (dir == Direction.credit && _moneyBack.hasMatch(b)) return TxKind.other;
  // Cash paid in, at a branch or to an agent: a deposit, even though an agent is named.
  if (dir == Direction.credit && (b.contains('deposit') || _viaAgent.hasMatch(b))) return TxKind.deposit;
  if (b.contains('airtime') ||
      b.contains('recharg') ||
      _bundle.hasMatch(b) ||
      b.contains('የአየር ሰዓት') ||
      b.contains('for package purchase') ||
      _package.hasMatch(b)) {
    return TxKind.airtime;
  }
  if (_atm.hasMatch(b) || b.contains('withdraw') || b.contains('cash out') || b.contains('agent')) {
    return TxKind.withdrawal;
  }
  if (b.contains('pay bill') || b.contains('bill payment') || b.contains('utility') || _bill.hasMatch(b)) {
    return TxKind.bill;
  }
  if (_repaid.hasMatch(b) || b.contains('loan') || b.contains('credit amount') || b.contains('credit request')) {
    return TxKind.loan;
  }
  if (b.contains('merchant') ||
      _pos.hasMatch(b) ||
      b.contains('purchase') ||
      b.contains('have paid') ||
      _officePaid.hasMatch(b) ||
      b.contains('paid to')) {
    return TxKind.payment;
  }
  if (b.contains('transfer') ||
      b.contains('sent') ||
      b.contains('received') ||
      b.contains('ልከዋል') ||
      b.contains('ተቀብለዋል')) {
    return TxKind.transfer;
  }
  if (b.contains('deposit')) return TxKind.deposit;
  return TxKind.other;
}

final _feeRes = <RegExp>[
  _re('service (?:charge|fee)(?:\\s*\\(including[^)]{0,20}\\))?\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'),
  _re('(?<!service )\\bcharge\\s*[-:]\\s*$_cur?\\s*$_num'),
  // CBE Birr: "You have paid 2.11Br. for 5% Disaster Risk Response Fund & 15% Tax and Services Charge 10.50Br."
  _re('paid\\s*$_cur?\\s*$_num\\s*$_cur? for \\d+% disaster'),
  // CBE: "including Service charge ETB1.75ETB0.09": the second figure is the disaster levy.
  _re('service charge\\s*$_cur\\s*[\\d,]+(?:\\.\\d+)?\\s*$_cur\\s*$_num'),
  _re('\\bS\\.\\s?charge\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'), // CBE: "debited with a S.charge of ETB 0.50"
  // Awash: "with charge of 9.00 VAT: 1.35", "Charge 5.00 VAT: 0.75" (never "Service charge" again).
  _re('(?<!service )(?<!S\\.)(?<!S\\. )\\bcharge\\s+(?:of\\s+)?$_cur?\\s*(\\d[\\d,]*(?:\\.\\d+)?)'),
  _re(
    'disaster (?:recovery|fund|response)(?: fee)?(?:\\s*\\(\\d+%\\))?\\s*(?:levy)?\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num',
  ),
  _re('ED[DR]RF\\s*[-:]?\\s*$_cur?\\s*$_num'),
  _re('facilitation fee\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'),
  _re('transaction fee\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'),
  _re('transaction cost,?\\s*$_cur?\\s*$_num'),
  _re('የአገልግሎት ክፍያ(?:ው)?\\s*$_num'),
];

final _vatRes = <RegExp>[
  // Never "VAT" inside a reference ("DU891F5VAT 20").
  _re(
    '(?<![A-Za-z0-9])VAT(?![A-Za-z])(?:\\s*\\(\\d+%\\))?(?:\\s+on the service (?:fee|charge))?\\s*(?:of|is|-|:)?\\s*$_cur?\\s*$_num',
  ),
];

final _totalRes = <RegExp>[_re('total (?:of|is|amount of|amount is)\\s*$_cur?\\s*$_num')];

final _balanceRes = <RegExp>[
  _re('balance (?:is now|now is|is|of)\\s*:?\\s*$_cur?\\s*$_num'),
  _re('balance\\s*:\\s*$_cur?\\s*$_num'),
  _re('balance\\s+$_cur\\s*$_num'),
  _re('balance in (?:the|your) account is\\s*$_cur?\\s*$_num'), // BoA, older wording
  _re('\\bbal\\.?\\s*(?:is|:)\\s*$_cur?\\s*$_num'), // Tsehay "Available Bal. is Birr", BoA "Avail. bal: ETB"
  _re('\\bbal\\.?\\s*$_cur\\s*$_num'), // Berhan "Bal. ETB79.94", Awash "Current Bal ETB"
  _re('ቀሪ [ሂሒሀ][ሳሣ]ብ(?:ዎት|ዎ)?(?: ዎ)?\\s*[:፡]?\\s*$_cur?\\s*$_num'),
  _re('(?:ያሎት|ያልዎት|አጠቃላይ) [ሂሒ][ሳሣ]ብ(?:ዎት|ዎ)?\\s*[:፡]?\\s*$_cur?\\s*$_num'), // CBE Birr Amharic
];

// A balance of something other than the account itself: a loan, an overdraft, reward points,
// airtime or a savings pot. Reading one as the account balance makes net worth wrong.
final _otherBalanceRe = _re(
  r'(\b(?:loan|outstanding|overdraft|fuliza|endekise|mela|dube|credit limit|reward|points?|bonus|airtime|'
  r'package|data|minutes|sanduq|equb|due|limit)\b|ብድር)[^.,;]{0,24}$',
);

final _savingsWord = _re(r'\bsavings?\s+$');

/// The account's own balance: the first balance figure not about a loan, points or airtime. A minus
/// sign is kept: an overdrawn account is not a full one.
double? _balance(String body, String providerId) {
  double? savings;
  for (final r in _balanceRes) {
    for (final m in r.allMatches(body)) {
      final before = body.substring(m.start > 40 ? m.start - 40 : 0, m.start);
      if (_otherBalanceRe.hasMatch(before)) continue;
      final raw = m.group(1)!;
      final v = toAmount(raw);
      if (v == null) continue;
      final signed = raw.startsWith('-') ? -v : v;
      // "Your current Saving balance is ETB 300.00 and Your current telebirr Account balance is …":
      // the pot is named first, the wallet second.
      if (_savingsWord.hasMatch(before)) {
        savings ??= signed;
        continue;
      }
      return signed;
    }
  }
  return providerId == 'telebirr' ? null : savings;
}

final _including = _re(r'(?:debited|deducted) with\s*(?:ETB|Birr)\s*[\d,.]+\s*,?\s*including');
final _package = _re(r'for package\s+(.{2,140}?)\s+purchase');

final _counterpartyRes = <RegExp>[
  _package, // telebirr: "paid ETB 2.00 for package Telegram Two hours Package 480MB purchase made for …"
  // Before the general rules: a phone or account number with the name beside it, and the bank or
  // wallet on the other side of a telebirr transfer.
  _re(r'\b(?:from|to) \+?[\d*xX]{8,}\s*\(([^)]{2,60})\)'), // "from 251911223344 (ABEBE KEBEDE)"
  _re(r'\b(?:from|to) \+?\d[\d*xX]{7,}\s*-\s*([^.]{2,60}?)(?: on |,|\.|$)'), // CBE Birr: "to 1000…-HANA GIRMA on"
  // Tsedey: "Transfered 500.00 ETB from 1*****1234 to HANA GIRMA account no 1*****5678"
  _re(r'\bfrom [\d*xX]{4,} to ([^\d.(][^.(]{1,58}?) (?:account|a/c)\b'),
  // telebirr: "paid ETB 500.00 for 1234 - SHOP NAME PLC service on 01/02/2026"
  _re(r'paid (?:ETB|Birr)\s*[\d,.]+ for\s+\d+ ?- ?([^.;(]{2,80}?) service on\b'),
  _re(r'from your telebirr account \S+ to ([A-Z][^.\d]{2,50}?) account'),
  _re(r'(?:^|[,;] ?)([A-Z][^,.;]{2,60}?) has (?:transferred|sent|deposited|debited) (?:(?:ETB|Birr)\s*)?\d'), // Dashen
  _re(r'for a transfer made by ([^.]{2,60}?) through'), // BoA, older wording
  _re(
    r'paid for .{2,40}? (?:ETB|Birr)\s*[\d,.]+ to (?:\d+ - )?([^.;(]{2,110}?)\s*(?:;|\.| with | on )',
  ), // telebirr parking, fines
  _re(r'to (?:[^()]{0,40}? )?account ?[^\s(]+ ?\(([^)]{2,60})\)'), // CBE, telebirr to a bank or wallet account
  _re(r'from (?:[^()]{0,40}? )?account ?[^\s(]+ ?\(([^)]{2,60})\)'), // CBE, telebirr: money in from an account
  _re(r'(?:credited by|debited for) (.{2,80}?) with (?:ETB|Birr)'), // CBE: "debited for ABEBE KEBEDE with ETB 750"
  _re(r'(?:transferred|transfered|sent) (?:ETB|Birr)?\s*[\d,.]+ (?:ETB ?|Birr ?)?to ([^(.]{2,60}?)\s*(?:\(|\.| on )'),
  _re(r'(?:ETB|Birr)\s*[\d,.]+ sent to ([^.]{2,60}?) on '), // M-PESA
  _re(
    r'credited with (?:ETB|Birr)\s*[\d,.]+ (?:via \S+ )?(?:from|by) ([^.,(]{2,60}?)(?:\s*\(|,|\.| on | for | (?:account|wallet) (?:number )?[\d*]|$)',
  ),
  _re(r'goods purchased from [\d\s-]*([^.]{2,60}?)(?: on |\.|$)'), // telebirr merchant
  // telebirr: "paid ETB 500.00 for Service Fee from 840533 - SHOP NAME on …", "fuel purchased from 7794 - NAME for"
  _re(r'for [^.]{2,40}? from \d{4,} - ([^.;]{2,60}?)(?: on | for |;|\.|$)'),
  // Awash to another bank: "To 1000123456789 (MR ABEBE KEBEDE) In Commercial Bank of Ethiopia"
  _re(r'\bTo \d{6,} \(([^)]{2,60})\)'),
  _re(r'loan of (?:ETB|Birr)\s*[\d,.]+ from ([^.(]{2,40}?)\s*(?:\(|\.| on |$)'),
  _re(
    r'received (?:ETB ?|Birr ?)?[\d,.]+ (?:ETB ?|Birr ?)?by transaction number \S+(?: on [\d/: -]+)? ?from ([^.]{2,60}?) to your',
  ),
  _re(
    r'received (?:a |an )?(?:salary|payment|refund|cashback|bonus) of (?:ETB ?|Birr ?)?[\d,.]+ (?:ETB ?|Birr ?)?from ([^(.]{2,60}?)\s*(?:\(|\.| on )',
  ),
  _re(r'from agent ([^.(]{2,60}?)\s*(?:\(|\.| on )'),
  _re(r'To \([^)]*\) - ([^.]{2,60}?) by'), // Awash wallet
  _re(r'Transfer of [\d,.]+ ETB to ([^-]{2,60}?) -'),
  _re(
    r'received (?:ETB ?|Birr ?)?[\d,.]+ (?:ETB ?|Birr ?)?from ([^(.]{2,60}?)\s*(?:\(|\.| on | to your | (?:account|wallet) (?:number )?[\d*])',
  ),
  _re(
    r'paid (?:ETB ?|Birr ?)?[\d,.]+ ?(?:ETB ?|Birr ?|Br\.? ?)?to (?:pay bill for )?(?:\d+ - )?([^.(;]{2,110}?)\s*(?:\(|;| on | for |\.|$)',
  ),
  // "paid ETB 15,000.00 for house rent to Kebede Alemu (2519…)"
  _re(r'paid (?:ETB ?|Birr ?)?[\d,.]+ (?:ETB ?|Birr ?)?for [^.]{2,30}? to ([^.(]{2,60}?)\s*(?:\(| on |\.|$)'),
  // "received ETB 25,430.50 … via Western Union from JOHN SMITH to your account"
  _re(r'\bfrom ([A-Za-z][^.(]{1,58}?) to your (?:account|wallet)'),
  _re(r'paid (?:ETB ?|Birr ?)?[\d,.]+ (?:ETB ?|Birr ?)?for (.{2,60}?) bill\b'),
  _re(r'\bpaid to ([^.(]{2,60}?)\s*(?:\(|\.| on |$)'),
  _re(r'\btransfer to ([A-Z][^.(]{1,58}?)\s*(?:\.|\(| on |$)'),
  _re(r'\bto [\d*xX]{4,} - ([^.]{2,60}?)(?: on |\.|$)'),
  // Awash: "Credited with ETB 15000.00 on … by Mrs Selam Kebede Alemu via IPS Commercial Bank of Ethiopia."
  // The route is cut off later, so the name and route together may run long.
  _re(r'credited with (?:ETB|Birr)?\s*[\d,.]+[^.]{0,80}? by ([^.]{2,100}?)(?:\.|,| on | for any |$)'),
  _re(
    r"\b(?:purchase )?at ([A-Z][A-Za-z0-9 .&'-]{1,58}?)\s*(?:\(POS\)|\.| on | was | using |$)",
  ), // card payment at a shop
  _re(r'deposited (?:ETB )?[\d,.]+ to [\d*]+ - ([^.]{2,60}?) on'),
  _re(r'ብር ለ\s*([^\d*።]{2,60}?)\s+[\d*]{5,}(?![\d.,])'), // M-PESA Amharic
  _re(r'\bto ([A-Z][A-Za-z .&-]{1,58}?) on '),
  _re(r'\bfrom ([A-Z][A-Za-z .&-]{1,58}?) on '),
  _re(r'\bSender: ?([^.,]{2,60}?)(?:\.|,| Ref|$)'),
  _re(r'for (?:merchant )?(?:payment|transfer) to ([^.(]{2,60}?)\s*(?:\(|\.|,| on | Ref|$)'),
  _re(r'- ከ ([^\d።]{2,40}?) በ '), // M-PESA Amharic, through a bank: "ከ Commercial Bank…-B2C - ከ Abebe Kebede በ"
  _re(r'ከ ([A-Z\u1200-\u137F][^\d።]{2,50}?) ወደ '), // telebirr Amharic: "ከ Commercial Bank of Ethiopia ወደ ቴሌብር አካውንትዎ"
  _re(r'ከ ([A-Z\u1200-\u137F][^\d።:]{2,40}?) (?:ብር|ETB)\s*\d'), // BoA Amharic: "ከ ALMAZ BEKELE ብር 750.00 ገቢ"
  _re(r'in partnership with ([A-Z][A-Za-z]+(?: (?!Bank\b)[A-Z][A-Za-z]+){0,3}(?: Bank)?)'), // telebirr credit products
  // telebirr, nobody named: what it was for ("paid ETB 100.00 for New Subscriber on 01/02/2026").
  _re(r'paid (?:ETB|Birr)\s*[\d,.]+ for (?!package\b|airtime\b)([A-Z][^.;:(\d]{2,60}?) on \d'),
];

/// For each rule above, a word the lower-cased message must contain for the rule to be worth trying
/// (null: always try). Skipping rules that cannot match keeps tens of thousands of messages fast.
const _counterpartyKeys = <String?>[
  'package',
  '(',
  '-',
  'from ',
  ' service on',
  'your telebirr account',
  ' has ',
  'transfer made by',
  'paid for',
  'account',
  'account',
  ' with ',
  null,
  'sent to',
  'credited with',
  'goods purchased',
  'from ',
  'to ',
  'loan of',
  'by transaction number',
  'received',
  'from agent',
  ') - ',
  'transfer of',
  'received',
  'paid',
  'paid',
  'to your',
  'bill',
  'paid to',
  'transfer to',
  ' - ',
  'credited with',
  'at ',
  'deposited',
  'ብር ለ',
  'to ',
  'from ',
  'sender:',
  'for ',
  '- ከ',
  ' ወደ ',
  'ከ ',
  'partnership',
  'paid ',
];

/// Every counterparty rule has a key (a test checks), or rules and keys would drift apart.
bool get counterpartyKeysAligned => _counterpartyKeys.length == _counterpartyRes.length;

// telebirr Amharic: "ከ NAME(2519…) … ተቀብለዋል" (from), "ለ NAME(2519…) … ልከዋል" (to). Which particle to look
// for follows the direction, so a name that itself starts with ከ or ለ is never cut.
final _amFrom = _re(r'(?:^|\s)ከ\s*([^\d(.።]{2,40}?)\s*\(');
final _amTo = _re(r'(?:^|\s)ለ\s*([^\d(.።]{2,40}?)\s*\(');

String? _counterparty(String body, String low, Direction dir) {
  for (var i = 0; i <= _counterpartyRes.length; i++) {
    final key = i < _counterpartyKeys.length ? _counterpartyKeys[i] : null;
    if (key != null && !low.contains(key)) continue;
    final r = i < _counterpartyRes.length ? _counterpartyRes[i] : (dir == Direction.credit ? _amFrom : _amTo);
    final m = r.firstMatch(body);
    if (m == null) continue;
    final name = _plainName(tidyName(m.group(1)!.replaceFirst(_nameTail, '')));
    if (name.isEmpty || _maskedOnly.hasMatch(name)) continue;
    final n = name.toLowerCase();
    if (n.startsWith('your ') || !_letter.hasMatch(name) || _channel.hasMatch(name)) continue;
    return name;
  }
  // "… has been credited with ETB 500.00 on 04/10/2026 from ABEBE KEBEDE." and "… debited with ETB 750.00
  // to Enat Bakery.": the last word on it, only in the part that tells the transaction, so that
  // "Welcome to Awash Bank" in a footer is never a person.
  final end = _afterStory.firstMatch(body)?.start ?? body.length;
  final m = (dir == Direction.credit ? _lastFrom : _lastTo).firstMatch(body.substring(0, end));
  if (m == null) return null;
  final name = _plainName(tidyName(m.group(1)!.replaceFirst(_nameTail, '')));
  return name.length < 2 || _channel.hasMatch(name) || _maskedOnly.hasMatch(name) ? null : name;
}

final _afterStory = _re(r'\bbal(?:ance)?\b|\bthank|\breceipt|\bfor any\b|\bdownload\b|\bcurrent\b|\bavailable\b');
// Case matters: a name starts with a capital, "to your account" does not.
final _lastFrom = RegExp(
  r"\b(?:from|FROM) ([A-Z][A-Za-z.&'/ -]{1,58}?)\s*(?:\(|\.(?:\s|$)|,|;| on | with | via | [Rr]ef| (?:has been |is )?(?:successfully )?completed|$)",
);
final _lastTo = RegExp(
  r"\b(?:to|TO) ([A-Z][A-Za-z.&'/ -]{1,58}?)\s*(?:\(|\.(?:\s|$)|,|;| on | with | via | [Rr]ef| (?:has been |is )?(?:successfully )?completed|$)",
);

// What banks glue onto a name: the route ("via IPS Commercial Bank of Ethiopia"), a payment number
// ("with payment Document Number"), a reference, the sending system ("BB Dashen Bank to Awash",
// "Commercial Bank Of Ethiopia-B2C - Abebe"), the wallet ("telebirr from ***1050 to Abebe") or a title.
final _nameTail = _re(
  r'\s*,\s*bill ref.*$|\s+(?:via ips\b|with (?:payment|reference|ref)|to awash\b|c2b\b).*$|\s*-\s*b2c$|\s+(?:account|wallet)(?: number| no\.?)?\s*:?\s*[\d*]{4,}.*$|\s+ref(?:erence)?(?: no)?\s*[:.].*$',
);
final _nameHead = _re(
  r'^(?:bb\s+|ips from\s+|.*?-\s*b2c\s*-\s*|\S+ from [\d*xX]+ to\s+|(?:mr|mrs|ms|miss|w/ro|w/t|ato|merchant)\.?\s+(?=\S)|dr\.?\s+(?=\S+\s+\S))',
);

// "from telebirr account number 2519… Ref No:26…", "from CBE account 1*****1234": the institution is
// all that is known of the sender.
final _walletOnly = _re(r'^(telebirr|CBE|M-PESA|[a-z]+ bank) (?:account|wallet)\b');

String _plainName(String n) {
  final own = _walletOnly.firstMatch(n);
  if (own != null) return own[1]!;
  final t = n.replaceFirst(_nameTail, '').replaceFirst(_nameHead, '').trim();
  return t.isEmpty ? n : t;
}

final _offerRe = _lo(
  r'\boffers?\b|\bup to (?:etb|birr|br)|\bup to [\d,.]+ ?(?:etb|birr|br)\b|\blimit (?:has been |is )?(?:increased|raised|upgraded)|'
  r'\bdiscount on\b|\bon (?:purchases|payments|transfers) (?:above|over|of)\b|\bper (?:day|week|share)\b|'
  // Not done yet: "will be debited on 13 Jan", "is about to", a quote or a reminder.
  r'\bwill be (?:debited|credited|charged|deducted|transferred|paid|withdrawn)\b|\babout to (?:send|pay|transfer)\b|'
  r'\bis scheduled to\b|\bcash ?out voucher\b|\bsecret code is\b|\bis now available\b|\byou can (?:now )?(?:get|borrow|receive|apply)\b|\bdial \*[\d*]+#? (?:to|and)\b|'
  r'\bbeing processed\b|\bwill be notified\b|\bvalid (?:until|till)\b|\bnext time\b|'
  r'\bdownload\b|\b(?:play ?store|app ?store)\b|\bfor more (?:info|information|details)\b|onelink\.to|'
  // Amharic adverts tell you what to do: download, borrow, open, become, transfer, deposit.
  r'እስከ [\d,.]+ ?ብር|ያግኙ|ይደውሉ|ያውርዱ|መተግበሪያ|ለበለጠ መረጃ|መበደር|ይበደሩ|ተጠቃሚ ይሁኑ|ደረጃዎች|ያድርጉ|ያስተላልፉ|ያስገቡ|ይክፈቱ|ዕድልዎን|ዕድሉ|'
  // "When you pay / buy a ticket / shop, from 1,000 birr up": a condition, not a payment made.
  r'ብር ጀምሮ|ሲፈፅሙ|ሲፈጽሙ|ሲከፍሉ|ሲቆርጡ|ሲገበዩ|ይጓዙ',
);
final _bill = RegExp(r'\bbills?\b');
final _moneyBack = RegExp(r'\b(?:refund(?:ed)?|revers(?:al|ed)|cashback|cash back)\b');
// How the money moved, not who sent it: never a name.
final _channel = _re(
  // The words after the figure, when the bank names nobody ("from 2519… with transaction number").
  r'^with\b|^account\b|^your$|^ref(?:erence)?\b|^other bank\b|^own (?:bank|account)\b|'
  r'^(?:mobile banking|internet banking|online banking|ussd|branch|teller|cash|transfer|own account)$|\batm\b|'
  r'^cash (?:deposit|withdrawal)\b|'
  // Awash cheque and interbank routing codes ("IR:PI0000…:ADDIS ABABA:CHQPNT") are not names.
  r'^ir:',
);
final _vowel = RegExp('[AEIOUY]');
final _twoCaps = RegExp('[A-Z]{2}');
final _lower = RegExp('[a-z]');
final _capsRun = RegExp(r'\b[A-Z]{3,}\s+[A-Z]{3,}\b');
final _nonCap = RegExp(r'[^A-Z]');
final _letter = RegExp(r'[A-Za-z\u1200-\u137F]');
final _leadId = RegExp(r'^(?:(?:merchant|agent|till)\s+)?[\d*xX+]{3,}\s*-?\s*', caseSensitive: false);
final _trailId = RegExp(r'(?:\s*\([^)]*\)?|[\s-]+\+?[\d*xX]{5,}|[\s,;:-]+)$');
final _acronyms = {
  'CBE',
  'EEU',
  'ATM',
  'POS',
  'PLC',
  'SC',
  'BR',
  'ETB',
  'BOA',
  'AA',
  'NGO',
  'MB',
  'GB',
  'TV',
  'II',
  'III',
  'LTD',
  'DSTV',
  'EELPA',
  'AAWSA',
  'UN',
  'USA',
  'UK',
};

/// A name as a person would write it: no phone or account number after it ("ABEBE KEBEDE 2517…",
/// "Biniam Daniel(2519****2966)"), single spaces, and words in capitals only when the bank shouted
/// the whole name ("SHOA SUPERMARKET" becomes "Shoa Supermarket"; "CBE" stays).
final _trailAccount = _re(r'\s+account$');

String tidyName(String raw) {
  var n = raw.replaceAll(_spaces, ' ').trim().replaceFirst(_leadId, '').trim();
  for (var i = 0; i < 4; i++) {
    final t = n.replaceFirst(_trailId, '').trim();
    if (t == n) break;
    n = t;
  }
  // "… Fee Collection account": the word "account" is the bank's, not part of the name.
  if (n.split(' ').length >= 3) n = n.replaceFirst(_trailAccount, '');
  // All in capitals, or two capitalised words in a row ("SAMUEL GEBREMEDHIN Shop"): shouting, not
  // acronyms, so each word gets a capital first letter. One short word like CMC stays.
  if ((n.contains(_twoCaps) && !n.contains(_lower)) || n.contains(_capsRun)) {
    n = n
        .split(' ')
        .map((w) {
          if (w.isEmpty || _acronyms.contains(w.replaceAll(_nonCap, '')) || w.contains(_digit)) return w;
          if (w.length <= 4 && !w.contains(_vowel)) return w; // CMC, PLC, BGI: letters, not a word
          return w[0] + w.substring(1).toLowerCase();
        })
        .join(' ');
  }
  return n;
}

final _refRes = <RegExp>[
  _re(r'^([A-Z0-9]{10}) confirmed\b'), // M-PESA puts it first
  _re(r'transaction (?:number|no\.?|id) is\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'transaction (?:number|reference(?: number)?)\s*(?:is)?\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'ግብይት ቁጥር(?:ዎ)?\s*[:፡]?\s*([A-Z0-9]{6,})'),
  _re(r'(?:Trans(?:action)?|Txn) (?:ID|No\.?|Ref\.?)\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'(?:መለያ ቁጥር|በደረሰኝ ቁጠር|ደረሰኝ ቁጥር|ማጣቀሻ)\s*[:፡]?\s*([A-Z0-9]{6,})'),
  _re(r'(?:^|[?&\s])(?:id|trx)=([A-Za-z0-9]{6,})'),
  _re(r'\b(FT[A-Z0-9]{8,})\b'),
  _re(r'\bRef(?:erence)?\.?(?:\s*(?:No|Num|Number)\b\.?)?\s*(?:is\b)?\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'https?://\S+/-?([A-Za-z0-9][A-Za-z0-9_-]{5,})(?:/pdf|/|\.pdf)?(?=[\s.&]|$)'),
];

// Links that are the same in every message (the bank's Telegram, a survey, an app store page)
// are not receipts; taken as a reference they made every later alert look like a duplicate.
final _sharedLink = _re(
  r'https?://(?:t\.me|telegram|(?:www\.)?facebook|fb\.|shorturl|bit\.ly|tinyurl|instagram|'
  r'tiktok|youtube|youtu\.be|twitter|x\.com|linkedin|play\.google|apps\.apple|wa\.me|onelink\.to|'
  r'app\.link|page\.link|bit\.do|rb\.gy|cutt\.ly)\S*',
);

String? _reference(String body) {
  final b = body.replaceAll(_sharedLink, ' ');
  for (final r in _refRes) {
    // A real reference has a digit in it; "awash_bank_official" or "survey" does not.
    for (final m in r.allMatches(b)) {
      if (_digit.hasMatch(m.group(1)!)) return m.group(1)!;
    }
  }
  return null;
}

// The user's own account number. "to account X (Name)" and, on money coming in,
// "from account X" belong to the other person and must never become an account here.
const _acctWord = r"(?:account|acc\.?|a/c)(?: no\.?| number)?\s*[('‘]?";
final _ownAcctRes = <RegExp>[
  _re('your (?:telebirr )?$_acctWord([0-9][0-9*xX]{3,})'),
  _re("\\b$_acctWord([0-9*xX][0-9*xX]{3,})[')’]?\\s*(?:has|is|was)\\b"),
  _re(r'A/C No\.?\s*([0-9*xX]{4,})'),
  _re(r'ሂሳብ ቁጥር(?:ዎ|ዎት)?\s*:?\s*([0-9][0-9*xX]{3,})'),
];
final _fromAcctRe = _re('from $_acctWord([0-9][0-9*xX]{3,})|from ([\\d*]{8,})/BANK');

String? _accountHint(String body, Direction direction) {
  for (final r in _ownAcctRes) {
    final m = r.firstMatch(body);
    if (m != null) return m.group(1)!;
  }
  if (direction == Direction.debit) {
    final m = _fromAcctRe.firstMatch(body);
    return m?.group(1) ?? m?.group(2);
  }
  return null;
}
