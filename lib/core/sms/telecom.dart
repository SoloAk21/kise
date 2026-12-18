/// Phone packages (data, voice, SMS) from Ethio telecom (994, 251994) and Safaricom messages.
///
/// Pure Dart. Packages are worked out from recent messages each time; nothing is stored.
library;

import 'providers.dart';

/// Senders whose package messages are read. Package messages are never transactions.
const telecomSenders = ['994', '251994', '8994', 'safaricom', 'safaricomet'];

bool isTelecomSender(String address) => telecomSenders.contains(normalizeSender(address));

enum PackageKind { data, voice, sms, other }

class PhonePackage {
  PhonePackage({
    required this.name,
    required this.kind,
    this.expires,
    this.usedPct,
    this.left,
    this.finished = false,
    required this.seen,
    this.purchase = false,
  });

  /// A purchase message (the package starts again); others only update it.
  final bool purchase;
  final String name;
  final PackageKind kind;
  DateTime? expires;

  /// Share used, 0–100, when the operator said so.
  int? usedPct;

  /// What is left, as the operator wrote it ("39.9 MB", "107 min").
  String? left;
  bool finished;
  DateTime seen;

  bool activeAt(DateTime now) => !finished && (expires == null || expires!.isAfter(now));
}

const _mon = {
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'aug': 8,
  'sep': 9,
  'oct': 10,
  'nov': 11,
  'dec': 12,
};

RegExp _re(String p) => RegExp(p, caseSensitive: false);

/// "2026-12-18 at 08:12:59", "18-12-2026 08:12:53" or "Dec 18, 2026 8:49:21 AM".
DateTime? _date(String s) {
  var m = _re(r'(\d{4})-(\d{1,2})-(\d{1,2})(?:\s*(?:at)?\s*(\d{1,2}):(\d{2})(?::(\d{2}))?)?').firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m[1]!),
      int.parse(m[2]!),
      int.parse(m[3]!),
      int.tryParse(m[4] ?? '') ?? 23,
      int.tryParse(m[5] ?? '') ?? 59,
      int.tryParse(m[6] ?? '') ?? 0,
    );
  }
  m = _re(r'(\d{1,2})-(\d{1,2})-(\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?)?').firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m[3]!),
      int.parse(m[2]!),
      int.parse(m[1]!),
      int.tryParse(m[4] ?? '') ?? 23,
      int.tryParse(m[5] ?? '') ?? 59,
      int.tryParse(m[6] ?? '') ?? 0,
    );
  }
  m = _re(r'([a-z]{3})[a-z]* (\d{1,2}), (\d{4})(?:\s+(\d{1,2}):(\d{2})(?::(\d{2}))?\s*(am|pm)?)?').firstMatch(s);
  if (m != null && _mon.containsKey(m[1]!.toLowerCase())) {
    var h = int.tryParse(m[4] ?? '') ?? 23;
    final pm = m[7]?.toLowerCase();
    if (pm == 'pm' && h < 12) h += 12;
    if (pm == 'am' && h == 12) h = 0;
    return DateTime(
      int.parse(m[3]!),
      _mon[m[1]!.toLowerCase()]!,
      int.parse(m[2]!),
      h,
      int.tryParse(m[5] ?? '') ?? 59,
      int.tryParse(m[6] ?? '') ?? 0,
    );
  }
  return null;
}

PackageKind _kind(String name, String hint) {
  final n = name.toLowerCase();
  if (n.contains('voice') || RegExp(r'\d\s*min').hasMatch(n)) return PackageKind.voice;
  if (n.contains('internet') || RegExp(r'\d\s*[mg]b').hasMatch(n) || n.contains('data') || n.contains('telegram')) {
    return PackageKind.data;
  }
  if (n.contains('sms')) return PackageKind.sms;
  final s = hint.toLowerCase();
  if (s.contains('internet') || s.contains('mb') || s.contains('gb')) return PackageKind.data;
  if (s.contains('voice') || s.contains('min')) return PackageKind.voice;
  if (s.contains('sms')) return PackageKind.sms;
  return PackageKind.other;
}

/// The package name without the operator's boilerplate ("from telebirr to be expired after 24 Hours").
String _name(String raw) => raw
    .replaceAll(_re(r'\s+from telebirr.*$'), '')
    .replaceAll(_re(r'\s+to be expired.*$'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// One package event from one message, or null for ads, OTPs and anything else.
PhonePackage? parsePackage(String body, DateTime at) {
  final b = body.replaceAll(RegExp(r'\s+'), ' ');
  if (_re(r'\botp\b|password|pin code').hasMatch(b)) return null;
  RegExpMatch? m;
  // "the new service offer <name> is added to your service number … will be expired on <date>"
  m = _re(
    r'new service offer (.+?) (?:from telebirr )?(?:to be expired after [^.]*? )?is added to your service number',
  ).firstMatch(b);
  if (m != null) {
    final n = _name(m[1]!);
    final exp = _re(r'will be expired on (.+?)(?:\. | Download|$)').firstMatch(b);
    return PhonePackage(
      name: n,
      kind: _kind(n, ''),
      expires: exp == null ? null : _date(exp[1]!),
      seen: at,
      purchase: true,
    );
  }
  // "You have received <name> … The package Will be expired on <date>"
  m = _re(r'you have received (.+?) from telebirr').firstMatch(b);
  if (m != null && _re(r'package will be expired on').hasMatch(b)) {
    final n = _name(m[1]!);
    final exp = _re(r'will be expired on (.+?)(?:\. | When|$)').firstMatch(b);
    return PhonePackage(
      name: n,
      kind: _kind(n, ''),
      expires: exp == null ? null : _date(exp[1]!),
      seen: at,
      purchase: true,
    );
  }
  // "You have used 75% of your Internet plan from <name> package. It will expire on <date>"
  m = _re(
    r'you have used (\d{1,3})% of your (\w+) plan from (.+) package\.(?: It will expire on (.+?)\.)?',
  ).firstMatch(b);
  if (m != null) {
    final n = _name(m[3]!);
    return PhonePackage(
      name: n,
      kind: _kind(n, m[2]!),
      usedPct: int.parse(m[1]!),
      expires: m[4] == null ? null : _date(m[4]!),
      seen: at,
    );
  }
  // "You have finished internet plan of your <name> package"
  m = _re(r'you have finished (\w+) plan of your (.+) package\.').firstMatch(b);
  if (m != null) {
    final n = _name(m[2]!);
    return PhonePackage(name: n, kind: _kind(n, m[1]!), finished: true, usedPct: 100, seen: at);
  }
  // "your remaining amount from <name> … is 39.951 MB with expiry date on <date>" (first package only)
  m = _re(
    r'remaining amount\s+from (.+?) is ([\d.,]+ ?(?:MB|GB|KB|minute|min|sms)[a-z]*(?: and \d+ second)?) with expiry date on (\S+ at \S+?)[;.]',
  ).firstMatch(b);
  if (m != null) {
    final n = _name(m[1]!);
    final left = m[2]!.replaceAll(_re(r' and \d+ second'), '').replaceAll(_re(r'minute'), 'min');
    return PhonePackage(name: n, kind: _kind(n, left), left: left, expires: _date(m[3]!), seen: at);
  }
  // "Your Weekly voice 174 Min from telebirr … will be expired on 2026-11-28 at 14:39:04"
  m = _re(r'your (.+?) from telebirr.*? will be expired on (\S+ at \S+?)\.').firstMatch(b);
  if (m != null) {
    final n = _name(m[1]!);
    return PhonePackage(name: n, kind: _kind(n, ''), expires: _date(m[2]!), seen: at);
  }
  // Safaricom: "your Daily Data Package balance is below 50 MBs. Expiry date is 2026-12-18 10:00"
  m = _re(r'your (.+?) balance is below ([\d.,]+ ?\w+?)s?\. Expiry date is (.+?)(?:\. | To |$)').firstMatch(b);
  if (m != null) {
    final n = _name(m[1]!);
    return PhonePackage(name: n, kind: _kind(n, m[2]!), left: '< ${m[2]}', expires: _date(m[3]!), seen: at);
  }
  return null;
}

/// The packages still running at [now], from [messages] as (body, received) pairs.
List<PhonePackage> activePackages(Iterable<(String, DateTime)> messages, DateTime now) {
  final byName = <String, PhonePackage>{};
  final sorted = [...messages]..sort((a, b) => a.$2.compareTo(b.$2));
  for (final (body, at) in sorted) {
    final p = parsePackage(body, at);
    if (p == null) continue;
    final key = p.name.toLowerCase();
    final cur = byName[key];
    // A new purchase restarts the package; later news updates it.
    if (cur == null || p.purchase) {
      byName[key] = p;
      continue;
    }
    cur.seen = p.seen;
    if (p.expires != null) cur.expires = p.expires;
    if (p.usedPct != null) cur.usedPct = p.usedPct;
    if (p.left != null) cur.left = p.left;
    // A later "remaining" or "used 75%" means a second copy of the package is still running.
    cur.finished = p.finished;
  }
  final out = byName.values.where((p) => p.activeAt(now)).toList()
    ..sort((a, b) => (a.expires ?? DateTime(9999)).compareTo(b.expires ?? DateTime(9999)));
  return out;
}
