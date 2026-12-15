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
  if (_isNotice(body)) return null;

  final amount = _amount(body);
  if (amount == null || amount <= 0) return null;

  final direction = _direction(body);
  if (direction == null) return null;

  final kind = _kind(body, direction);

  var fee = _sumAll(body, _feeRes);
  final vat = _first(body, _vatRes) ?? 0;
  final total = _first(body, _totalRes);
  if (fee == 0 && vat == 0 && total != null && total > amount) {
    fee = _round(total - amount); // "Including Service Charge + VAT … your total is ETB X"
  }

  return ParsedSms(
    providerId: providerId,
    direction: direction,
    kind: kind,
    amount: amount,
    fee: _round(fee),
    vat: _round(vat),
    balance: _first(body, _balanceRes),
    counterparty: _counterparty(body, direction),
    reference: _reference(body),
    accountHint: _accountHint(body),
  );
}

// ---------------------------------------------------------------------------
// Helpers

const _num = r'(-?\d[\d,]*(?:\.\d+)?|\.\d+)';
const _cur = r'(?:ETB|Birr|Br\.?)';

RegExp _re(String p) => RegExp(p, caseSensitive: false, unicode: true);

String _clean(String s) => s
    .replaceAll(RegExp(r'Link your Fayda[^\n]*', caseSensitive: false), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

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

double _sumAll(String body, List<RegExp> res) {
  var sum = 0.0;
  for (final r in res) {
    final m = r.firstMatch(body);
    if (m != null) sum += toAmount(m.group(1)!) ?? 0;
  }
  return sum;
}

final _noticeRe = _re(
  r'\b(otp|one[- ]time password|verification code|password|pin code|failed|unsuccessful|'
  r'insufficient|declined|was not successful|could not be completed)\b',
);

bool _isNotice(String body) => _noticeRe.hasMatch(body);

// Amount: the figure attached to the main verb, never the balance or the charge.
final _amountRes = <RegExp>[
  _re('(?:transferred|sent|paid|received|deposited|recharged|withdrawn|repaid|won|'
      'debited with|credited with|withdrawal of|debit transaction of|credit transaction of|'
      'transfer of|payment of|purchase of)\\s*$_cur\\s*$_num'),
  _re('credited by [^.]{1,80}? with\\s*$_cur\\s*$_num'),
  _re('(?:transfer of|sent|repaid|received|debited|credited|paid)\\s+$_num\\s*$_cur'),
  _re('(?:debited|credited)\\s+$_num'), // "debited 2000 on 2026-05-02"
  _re('$_num\\s*ብር\\s*(?:ለ|ከ)'), // M-PESA Amharic: "100.00 ብር ለ…" / "ከ…"
  _re('(?:received|credited)\\s+$_num'),
];

double? _amount(String body) {
  final v = _first(body, _amountRes);
  if (v != null) return v;
  // Fallback: first currency figure that is not a balance or a charge.
  for (final m in _re('$_cur\\s*$_num').allMatches(body)) {
    final before = body.substring(0, m.start).toLowerCase();
    final tail = before.length > 30 ? before.substring(before.length - 30) : before;
    if (tail.contains('balance') || tail.contains('charge') || tail.contains('vat') ||
        tail.contains('fee') || tail.contains('total')) {
      continue;
    }
    return toAmount(m.group(1)!);
  }
  return null;
}

final _debitWords = _re(
  r'(debited|have transferred|successfully transferred|transferred|have sent|you sent|have paid|you paid|'
  r'withdrawal|withdrawn|recharged|repaid|purchase|debit transaction|payment of|'
  r'deposited etb [\d,.]+ to|ልከዋል|ከፍለዋል|ተቀንሷል)',
);
final _creditWords = _re(
  r'(credited|have received|you received|received etb|received [\d,.]+|won etb|credit transaction|'
  r'reversed|refund|ተቀብለዋል|ገቢ ተደርጓል)',
);

/// The verb that appears first in the message decides the direction.
Direction? _direction(String body) {
  final d = _debitWords.firstMatch(body);
  final c = _creditWords.firstMatch(body);
  if (d == null && c == null) return null;
  if (d == null) return Direction.credit;
  if (c == null) return Direction.debit;
  return c.start < d.start ? Direction.credit : Direction.debit;
}

TxKind _kind(String body, Direction dir) {
  final b = body.toLowerCase();
  if (b.contains('airtime') || b.contains('recharg') || b.contains('የአየር ሰዓት')) return TxKind.airtime;
  if (RegExp(r'\batm\b').hasMatch(b) || b.contains('withdraw') || b.contains('cash out') || b.contains('agent')) {
    return TxKind.withdrawal;
  }
  if (b.contains('pay bill') || b.contains('bill payment') || b.contains('utility')) return TxKind.bill;
  if (b.contains('repaid') || b.contains('loan')) return TxKind.loan;
  if (b.contains('merchant') || RegExp(r'\bpos\b').hasMatch(b) || b.contains('purchase') || b.contains('have paid')) {
    return TxKind.payment;
  }
  if (b.contains('transfer') || b.contains('sent') || b.contains('received') || b.contains('ልከዋል') ||
      b.contains('ተቀብለዋል')) {
    return TxKind.transfer;
  }
  if (b.contains('deposit')) return TxKind.deposit;
  return TxKind.other;
}

final _feeRes = <RegExp>[
  _re('service (?:charge|fee)\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'),
  _re('\\bcharge\\s*[-:]\\s*$_cur?\\s*$_num'),
  _re('disaster recovery(?:\\s*\\(\\d+%\\))?\\s*(?:levy)?\\s*(?:of|is|:)?\\s*$_cur?\\s*$_num'),
  _re('EDRRF\\s*[-:]?\\s*$_cur?\\s*$_num'),
  _re('የአገልግሎት ክፍያ(?:ው)?\\s*$_num'),
];

final _vatRes = <RegExp>[
  _re('VAT(?:\\s*\\(\\d+%\\))?(?:\\s+on the service (?:fee|charge))?\\s*(?:of|is|-|:)?\\s*$_cur?\\s*$_num'),
];

final _totalRes = <RegExp>[
  _re('total (?:of|is|amount of|amount is)\\s*$_cur?\\s*$_num'),
];

final _balanceRes = <RegExp>[
  _re('balance(?: now)? (?:is|of)\\s*:?\\s*$_cur?\\s*$_num'),
  _re('balance\\s*:\\s*$_cur?\\s*$_num'),
  _re('ቀሪ ሒሳብ(?:ዎ)?(?: ዎ)?\\s*$_num'),
  _re('ቀሪ ሂሳብ(?:ዎ)?\\s*$_num'),
];

final _counterpartyRes = <RegExp>[
  _re(r'to account \S+ \(([^)]{2,60})\)'), // CBE transfer out
  _re(r'from account \S+ \(([^)]{2,60})\)'), // CBE transfer in
  _re(r'credited by ([^.]{2,60}?) with'),
  _re(r'transferred (?:ETB|Birr)\s*[\d,.]+ to ([^(]{2,60}?) \('), // telebirr
  _re(r'To \([^)]*\) - ([^.]{2,60}?) by'), // Awash wallet
  _re(r'Transfer of [\d,.]+ ETB to ([^-]{2,60}?) -'),
  _re(r'received (?:ETB )?[\d,.]+ (?:ETB )?from ([^(.]{2,60}?)(?: \(|\.| on )'),
  _re(r'paid (?:ETB )?[\d,.]+ (?:ETB )?to (?:pay bill for )?([^.]{2,60}?) on'),
  _re(r'deposited (?:ETB )?[\d,.]+ to [\d*]+ - ([^.]{2,60}?) on'),
  _re(r'ብር ለ\s*([^\d*]{2,60}?)\s+[\d*]{5,}'), // M-PESA Amharic
  _re(r'\bto ([A-Z][A-Za-z .&-]{1,58}?) on '),
  _re(r'\bfrom ([A-Z][A-Za-z .&-]{1,58}?) on '),
];

String? _counterparty(String body, Direction dir) {
  for (final r in _counterpartyRes) {
    final m = r.firstMatch(body);
    if (m == null) continue;
    final name = m.group(1)!.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (name.isEmpty || RegExp(r'^[\d*\s]+$').hasMatch(name)) continue;
    if (name.toLowerCase().startsWith('your ')) continue;
    return name;
  }
  return null;
}

final _refRes = <RegExp>[
  _re(r'transaction (?:number|no\.?|id) is\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'Transaction ID\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'መለያ ቁጥር\s*([A-Z0-9]{6,})'),
  _re(r'[?&](?:id|trx)=([A-Za-z0-9]{6,})'),
  _re(r'\b(FT[A-Z0-9]{8,})\b'),
  _re(r'\bRef(?:erence)?\.?(?:\s*No\.?)?\s*:?\s*([A-Z0-9]{6,})'),
  _re(r'https?://\S+/([A-Za-z0-9][A-Za-z0-9_-]{5,})(?:/pdf)?(?=[\s.]|$)'),
];

String? _reference(String body) {
  for (final r in _refRes) {
    final m = r.firstMatch(body);
    if (m != null) return m.group(1)!;
  }
  return null;
}

final _acctRes = <RegExp>[
  _re(r"(?:from|your) (?:telebirr )?(?:account|acc\.?|a/c)(?: no\.?)?\s*'?([0-9][0-9*xX]{3,})"),
  _re(r"\b(?:account|acc\.?|a/c)(?: no\.?)?\s*'?([0-9][0-9*xX]{3,})'?\s*(?:has|is|was)"),
  _re(r'A/C No\.?\s*([0-9*xX]{4,})'),
];

String? _accountHint(String body) {
  for (final r in _acctRes) {
    final m = r.firstMatch(body);
    if (m != null) return m.group(1)!;
  }
  return null;
}
