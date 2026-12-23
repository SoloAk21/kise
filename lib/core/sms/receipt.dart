/// Reads a bank or wallet receipt the person shared into Kise: a CBE receipt PDF, a telebirr
/// receipt page shared as text, or any receipt laid out as "Label  value" lines. Kise never opens
/// the link itself; the person opens it in their browser and shares or downloads the result.
///
/// Pure Dart. Labels follow the receipts banks print (CBE "Reference No. (VAT Invoice No)",
/// telebirr "Credited Party name", "Settled Amount"...), matched loosely because PDF text comes out
/// with the value on the same line or the next one.
library;

import 'parser.dart' show textDate, toAmount;

class Receipt {
  const Receipt({
    this.reference,
    this.amount,
    this.fee = 0,
    this.vat = 0,
    this.total,
    this.at,
    this.payer,
    this.payerAccount,
    this.receiver,
    this.receiverAccount,
    this.reason,
    this.provider,
  });

  final String? reference;
  final double? amount;
  final double fee;
  final double vat;
  final double? total;
  final DateTime? at;
  final String? payer;
  final String? payerAccount;
  final String? receiver;
  final String? receiverAccount;
  final String? reason;

  /// "cbe", "telebirr"... when the receipt names its issuer.
  final String? provider;

  /// Enough to match or add a transaction: a reference, or an amount.
  bool get useful => reference != null || amount != null;
}

// Each field and the labels it goes by, longest first so "Payer account" wins over "Payer".
const _labels = <String, List<String>>{
  'payerAccount': [
    'payer telebirr no',
    'payer account',
    'payer acc',
    'sender account',
    'from account',
    'debited account',
  ],
  'receiverAccount': [
    'credited party account no',
    'credited party account',
    'receiver account',
    'beneficiary account',
    'to account',
    'credited account',
  ],
  'payer': ['payer name', 'sender name', 'payer', 'sender', 'from'],
  'receiver': [
    'credited party name',
    'receiver name',
    'beneficiary name',
    'receiver',
    'beneficiary',
    'credited party',
    'to',
  ],
  'reference': [
    'reference no. (vat invoice no)',
    'reference no',
    'reference number',
    'transaction reference',
    'receipt no',
    'invoice no',
    'transaction id',
    'transaction number',
    'ref no',
    'reference',
  ],
  'at': ['payment date & time', 'payment date', 'transaction date', 'date & time', 'value date', 'date'],
  'reason': ['reason / type of service', 'reason', 'narrative', 'remark', 'purpose', 'description', 'payment reason'],
  'total': [
    'total amount debited from customers account',
    'total paid amount',
    'total amount',
    'total debited',
    'total',
  ],
  'vat': ['15% vat on commission', 'service fee vat', 'vat'],
  'fee': ['commission or service charge', 'service charge', 'service fee', 'commission', 'charge', 'fee'],
  'amount': ['transferred amount', 'settled amount', 'transaction amount', 'paid amount', 'amount'],
};

final _amountRe = RegExp(r'(?:ETB|Birr|Br\.?)?\s*(\d[\d,]*(?:\.\d+)?)\s*(?:ETB|Birr|Br)?', caseSensitive: false);
final _refRe = RegExp(r'\b(FT[A-Z0-9]{8,}|[A-Z]{2,4}\d[A-Z0-9]{6,}|[A-Z0-9]{10,12})\b');

/// What a receipt says, from its text lines; null when nothing receipt-like is in it.
Receipt? readReceipt(List<String> rawLines) {
  final lines = [
    for (final l in rawLines)
      if (l.trim().isNotEmpty) l.replaceAll('\u00a0', ' ').replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];
  if (lines.isEmpty) return null;
  final all = lines.join('\n').toLowerCase();
  final found = <String, String>{};
  String? lastParty; // CBE prints "Payer / Account / Receiver / Account": the account follows its party.
  String valueAt(int i, String label) {
    var rest = lines[i].substring(label.length).replaceFirst(RegExp(r'^[\s.:\-–]+'), '').trim();
    if (rest.isEmpty && i + 1 < lines.length && _labelOf(lines[i + 1].toLowerCase()) == null) rest = lines[i + 1];
    return rest;
  }

  for (var i = 0; i < lines.length; i++) {
    final low = lines[i].toLowerCase();
    if (_starts(low, 'account') && lastParty != null) {
      final field = lastParty == 'payer' ? 'payerAccount' : 'receiverAccount';
      final v = valueAt(i, 'account');
      if (v.isNotEmpty) found.putIfAbsent(field, () => v);
      continue;
    }
    final hit = _labelOf(low);
    if (hit == null) continue;
    final (field, label) = hit;
    if (field == 'payer' || field == 'receiver') lastParty = field;
    if (found.containsKey(field)) continue;
    final v = valueAt(i, label);
    // "VAT Invoice / Customer Receipt" is a heading, not the VAT: money fields need a figure.
    if (_money.contains(field) && !RegExp(r'\d').hasMatch(v)) continue;
    if (v.isNotEmpty) found[field] = v;
  }
  double? amt(String? s) {
    if (s == null) return null;
    final m = _amountRe.firstMatch(s);
    return m == null ? null : toAmount(m.group(1)!);
  }

  String? clean(String? s) {
    final t = s?.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    return t == null || t.isEmpty || t == '-' ? null : t;
  }

  final refText = found['reference'];
  final ref = refText == null ? null : _refRe.firstMatch(refText.toUpperCase())?.group(1);
  final amount = amt(found['amount']);
  final total = amt(found['total']);
  if (ref == null && amount == null && total == null) return null;
  final provider = all.contains('commercial bank of ethiopia') || all.contains('cbe')
      ? 'cbe'
      : all.contains('telebirr') || all.contains('ethio telecom') || all.contains('ethiotelecom')
      ? 'telebirr'
      : all.contains('abyssinia')
      ? 'boa'
      : all.contains('awash')
      ? 'awash'
      : all.contains('dashen')
      ? 'dashen'
      : null;
  return Receipt(
    reference: ref,
    amount: amount ?? total,
    fee: amt(found['fee']) ?? 0,
    vat: amt(found['vat']) ?? 0,
    total: total,
    at: found['at'] == null ? null : _receiptDate(found['at']!),
    payer: clean(found['payer']),
    payerAccount: clean(found['payerAccount']),
    receiver: clean(found['receiver']),
    receiverAccount: clean(found['receiverAccount']),
    reason: clean(found['reason']),
    provider: provider,
  );
}

const _money = {'amount', 'total', 'fee', 'vat'};

bool _starts(String low, String name) =>
    low.startsWith(name) && (low.length == name.length || !RegExp(r'[a-z]').hasMatch(low[name.length]));

/// The field a line starts with, and the label as written, longest label first.
(String, String)? _labelOf(String low) {
  (String, String)? best;
  for (final MapEntry(key: field, value: names) in _labels.entries) {
    for (final n in names) {
      if (_starts(low, n) && (best == null || n.length > best.$2.length)) best = (field, n);
    }
  }
  return best;
}

/// CBE receipts print US-style "5/17/2025, 2:44:00 PM" (month first); others use the day-first
/// dates the SMS parser already reads.
DateTime? _receiptDate(String s) {
  final m = RegExp(
    r'(\d{1,2})/(\d{1,2})/(\d{4}),?\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AP]M)',
    caseSensitive: false,
  ).firstMatch(s);
  if (m == null) return textDate(s);
  final month = int.parse(m[1]!), day = int.parse(m[2]!);
  if (month > 12 || day > 31) return textDate(s);
  var hour = int.parse(m[4]!) % 12;
  if (m[7]!.toUpperCase() == 'PM') hour += 12;
  return DateTime(int.parse(m[3]!), month, day, hour, int.parse(m[5]!), int.parse(m[6] ?? '0'));
}
