/// Messages in wordings collected from what 24 public Ethiopian finance projects say banks and wallets
/// send, and read through by hand. Some are those projects' own mock-ups, not messages a bank sent. `wordings.json` keeps only the wording: every name, account, phone, reference, date-coded
/// number and sum is a placeholder, filled here with invented ones.
///
/// Each row: provider, direction, kind, charges, balance printed, counterparty ("W": the {W} name),
/// reference printed, own account printed, text. Placeholders: {A} amount, {B} balance, {T} amount
/// and charges, {R} reference, {L} link code, {N} own account, {W} other side, {P} {M} phone, {G}
/// greeted name, {C} another code, {D} another number.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:kise/core/model/models.dart';

class Wording {
  Wording(List<Object?> r)
    : provider = r[0]! as String,
      direction = r[1]! as String,
      kind = r[2]! as String,
      charges = (r[3]! as num).toDouble(),
      balance = r[4]! as bool,
      counterparty = r[5] as String?,
      reference = r[6]! as bool,
      account = r[7]! as bool,
      text = r[8]! as String;
  final String provider, direction, kind, text;
  final double charges;
  final bool balance, reference, account;
  final String? counterparty;

  static List<Wording> load([String path = 'test/support/wordings.json']) => [
    for (final r in jsonDecode(File(path).readAsStringSync()) as List) Wording(r as List<Object?>),
  ];
}

/// A filled-in message and what must be read from it.
class Filled {
  const Filled(this.body, this.amount, this.balance, this.counterparty, this.reference, this.account);
  final String body;
  final double amount;
  final double? balance;
  final String? counterparty, reference, account;
}

const _first = [
  'Abebe',
  'Hana',
  'Meron',
  'Dawit',
  'Tigist',
  'Yonas',
  'Chaltu',
  'Fatuma',
  'Gebre',
  'Lensa',
  'Ahmed',
  'Saron',
];
const _last = ['Kebede', 'Girma', 'Bekele', 'Tadesse', 'Tolosa', 'Hussein', 'Alemu', 'Worku', 'Desta', 'Haile'];
const _caps = 'ABCDEFGHJKLMNPQRSTUVWXYZ';

final _slot = RegExp(r'\{([A-Z])\}');

Filled fill(Wording w, Random r) {
  T pick<T>(List<T> l) => l[r.nextInt(l.length)];
  String digits(int n) => [for (var i = 0; i < n; i++) i == 0 ? 1 + r.nextInt(9) : r.nextInt(10)].join();
  String code(int n) =>
      [for (var i = 0; i < n; i++) i.isOdd ? '${r.nextInt(10)}' : _caps[r.nextInt(_caps.length)]].join();
  double sum(int max) => (exp(r.nextDouble() * log(max)) * 100).roundToDouble() / 100;
  // Above the charges, so that "including" never leaves nothing.
  final amount =
      ((w.charges * 3 + 5 + sum(400000)) * (r.nextBool() ? 1 : 100)).roundToDouble() / (r.nextBool() ? 1 : 100);
  final a = amount > 9e6 ? 9000.0 + r.nextInt(900) : amount;
  var balance = sum(9000000);
  if ((balance - a).abs() < 1) balance += 7;
  final name = '${pick(_first)} ${pick(_last)}';
  final shown = r.nextInt(3) == 0 ? name.toUpperCase() : name;
  final ref = pick([() => 'FT26${100 + r.nextInt(250)}${code(5)}', () => code(10), () => '${code(4)}${digits(6)}'])();
  final account = pick(['1*****', '1000****', '0132****']) + digits(4);
  // One style in one message, as banks print them.
  final commas = r.nextInt(4) != 0, cents = r.nextInt(5) != 0;
  String money(double v) {
    final whole = v == v.roundToDouble();
    var s = cents || !whole ? v.toStringAsFixed(2) : v.toStringAsFixed(0);
    if (!whole && r.nextInt(12) == 0 && s.endsWith('0')) s = s.substring(0, s.length - 1); // "61.5"
    if (!commas) return s;
    final parts = s.split('.');
    final g = parts[0].replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',');
    return parts.length == 1 ? g : '$g.${parts[1]}';
  }

  final body = w.text.replaceAllMapped(
    _slot,
    (m) => switch (m[1]) {
      'A' => money(a),
      'B' => money(balance),
      'T' => money((a * 100 + w.charges * 100).roundToDouble() / 100),
      'R' => ref,
      'L' => code(9),
      'N' => account,
      'W' => shown,
      'P' => '2519${digits(8)}',
      'M' => '2519****${digits(4)}',
      'G' => pick(_first),
      'C' => code(10),
      'D' => digits(10),
      _ => m[0]!,
    },
  );
  return Filled(
    body,
    a,
    w.balance ? balance : null,
    w.counterparty == 'W' ? name : w.counterparty,
    w.reference ? ref : null,
    w.account ? account : null,
  );
}

/// What phones and gateways do to a message without changing what it says.
String roughen(String s, Random r) => switch (r.nextInt(9)) {
  0 => s.replaceAll('. ', '.\n'),
  1 => s.replaceAll(' ', r.nextBool() ? '  ' : '\u00A0'),
  2 => '\u200E$s\u200B',
  3 => '$s\r\n\r\n',
  4 => s.replaceFirst(' with ETB ', ' withETB ').replaceFirst(' is ETB ', ' isETB '),
  5 => '$s Alert: never share your PIN, password or OTP with anyone.',
  6 => s.replaceAll('credited', 'CREDITED').replaceAll('debited', 'DEBITED').replaceAll('Credited', 'credited'),
  7 => s.replaceAll(RegExp(r'(?<=\s)ETB (?=\d)'), 'ETB'),
  _ => s,
};

/// Null when [p] is what [f] says, otherwise the field that is not.
String? differs(Wording w, Filled f, ParsedSms? p) {
  if (p == null) return 'not read';
  if ((p.amount - f.amount).abs() > 0.001) return 'amount ${p.amount} not ${f.amount}';
  if (p.direction.name != w.direction) return 'direction ${p.direction.name}';
  if (((p.balance ?? -1e9) - (f.balance ?? -1e9)).abs() > 0.001) return 'balance ${p.balance} not ${f.balance}';
  if ((p.fee + p.vat - w.charges).abs() > 0.011) return 'charges ${p.fee + p.vat} not ${w.charges}';
  if (p.kind.name != w.kind) return 'kind ${p.kind.name} not ${w.kind}';
  if (p.counterparty != f.counterparty) return 'name ${p.counterparty} not ${f.counterparty}';
  if (f.reference != null && p.reference != f.reference) return 'reference ${p.reference} not ${f.reference}';
  if (f.account != null && p.accountHint != f.account) return 'account ${p.accountHint} not ${f.account}';
  return null;
}
