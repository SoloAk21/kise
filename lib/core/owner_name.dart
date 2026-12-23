/// Works out the person's own name from their bank and wallet messages, so the profile fills itself.
///
/// Banks greet the account holder ("Dear Abel", "Dear ABEL TESFAYE,") and money moved between the
/// person's own accounts names them in full ("to ABEL TESFAYE KEBEDE account no ..."). The first name
/// is the greeting spelling seen most often; the full name is the longest name, starting with that
/// first name, that the messages agree on. Spellings that differ by case or by one letter count as
/// the same name, and the spelling seen most often wins.
library;

import 'model/models.dart';

final _greeting = RegExp(r"\bDear\s+([A-Za-z][A-Za-z'.-]+(?:[ \t]+[A-Za-z][A-Za-z'.-]+){0,3})");

/// Greeting words that are not a name.
const _notNames = {
  'customer',
  'customers',
  'valued',
  'esteemed',
  'sir',
  'madam',
  'client',
  'member',
  'user',
  'subscriber',
  'account',
  'holder',
  'beneficiary',
  'mr',
  'mrs',
  'ms',
  'w/ro',
  'ato',
  'all',
  'you',
  'your',
  'card',
};

/// Words that end a name in a greeting ("Dear Abel your Account ...", "Dear Abel You have ...").
const _stop = {
  'your',
  'you',
  'the',
  'have',
  'has',
  'thank',
  'thanks',
  'we',
  'a',
  'an',
  'transaction',
  'account',
  'etb',
  'birr',
  'on',
  'at',
  'with',
  'is',
  'from',
  'to',
  'for',
  'this',
  'congratulations',
  'welcome',
  'please',
  'kindly',
  'successfully',
  'dear',
  'and',
  'of',
  'in',
  'via',
  'by',
  'payment',
};

String _title(String w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase();

List<String> _words(String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// Same name allowing one letter's difference ("Solomon" / "Solomen", "Tesfaye" / "Tesfay").
bool _alike(String a, String b) {
  a = a.toLowerCase();
  b = b.toLowerCase();
  if (a == b) return true;
  if ((a.length - b.length).abs() > 1 || a.length < 4 || b.length < 4) return false;
  var i = 0, j = 0, edits = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      i++;
      j++;
      continue;
    }
    if (++edits > 1) return false;
    if (a.length > b.length) {
      i++;
    } else if (b.length > a.length) {
      j++;
    } else {
      i++;
      j++;
    }
  }
  return edits + (a.length - i) + (b.length - j) <= 1;
}

/// The name in a greeting, title-cased, or null when the bank wrote "Dear Customer".
List<String>? greetingName(String text) {
  final m = _greeting.firstMatch(text);
  if (m == null) return null;
  final out = <String>[];
  for (final w in _words(m.group(1)!)) {
    final bare = w.replaceAll(RegExp(r'[.,;:!]+$'), '');
    if (bare.isEmpty || _stop.contains(bare.toLowerCase())) break;
    if (_notNames.contains(bare.toLowerCase())) return null;
    out.add(_title(bare));
    if (bare != w) break; // "Dear ABEL TESFAYE," ends at the comma.
  }
  return out.isEmpty ? null : out;
}

/// The person's name from their messages, or null when the messages don't say.
String? ownerName(Iterable<Tx> txs) {
  final greetings = <List<String>>[];
  final parties = <List<String>>[];
  for (final t in txs) {
    if (t.manual) continue;
    final raw = t.raw;
    if (raw != null) {
      final g = greetingName(raw);
      if (g != null) greetings.add(g);
    }
    final cp = t.counterparty?.trim();
    if (cp != null && cp.isNotEmpty && !RegExp(r'\d').hasMatch(cp)) {
      final w = _words(cp).map(_title).toList();
      if (w.length >= 2 && w.length <= 4) parties.add(w);
    }
  }
  if (greetings.isEmpty) return null;

  // First name: group alike spellings, take the biggest group, then its most common spelling.
  String? first;
  {
    final counts = <String, int>{};
    for (final g in greetings) {
      counts[g.first] = (counts[g.first] ?? 0) + 1;
    }
    var best = 0;
    for (final k in counts.keys) {
      final group = counts.entries.where((e) => _alike(e.key, k)).fold(0, (a, e) => a + e.value);
      if (group > best || (group == best && counts[k]! > counts[first]!)) {
        best = group;
        first = k;
      }
    }
    // Most common spelling inside the winning group.
    first = (counts.entries.where((e) => _alike(e.key, first!)).toList()..sort((a, b) => b.value - a.value)).first.key;
  }

  // Full name: greetings that give more than the first name, plus people the person paid or was paid by
  // whose name starts like the greeting (money between their own accounts). A name from the other party
  // only counts when it is seen at least twice, or when it extends a full greeting.
  final full = <String, int>{};
  void add(List<String> w, int weight) {
    if (w.length < 2 || !_alike(w.first, first!)) return;
    final key = [first, ...w.skip(1)].join(' ');
    full[key] = (full[key] ?? 0) + weight;
  }

  for (final g in greetings) {
    add(g, 3);
  }
  final fromGreetings = {...full.keys};
  final partyCounts = <String, int>{};
  for (final p in parties) {
    if (!_alike(p.first, first)) continue;
    final key = [first, ...p.skip(1)].join(' ');
    partyCounts[key] = (partyCounts[key] ?? 0) + 1;
  }
  partyCounts.forEach((k, n) {
    final extends_ = fromGreetings.any((g) => k.startsWith('$g '));
    if (n >= 2 || extends_) full[k] = (full[k] ?? 0) + n;
  });
  if (full.isEmpty) return first;

  // Merge alike spellings of the same surname and keep the best-supported one.
  final keys = full.keys.toList()..sort((a, b) => full[b]! - full[a]!);
  bool same(String a, String b) {
    final x = a.split(' '), y = b.split(' ');
    final n = x.length < y.length ? x.length : y.length;
    for (var i = 1; i < n; i++) {
      if (!_alike(x[i], y[i])) return false;
    }
    return true;
  }

  final top = keys.first;
  var support = 0;
  for (final k in keys) {
    if (same(k, top)) support += full[k]!;
  }
  // Prefer the longest consistent name ("Abel Tesfaye Kebede" over "Abel Tesfaye") once it has support.
  var name = top;
  for (final k in keys) {
    if (same(k, top) && k.split(' ').length > name.split(' ').length && full[k]! >= 2) name = k;
  }
  return support > 0 ? name : first;
}

/// What an account's own messages say about whose it is, when they say anything.
enum WhoseGuess {
  /// The bank greets a company, shop or group ("Dear ABC TRADING PLC").
  business,

  /// The bank greets two people ("Dear ABEBE KEBEDE AND/OR SARA ALI").
  joint,

  /// The bank greets someone other than the person, by a different name. Filed as
  /// someone else's, and marked to be confirmed while few messages say so.
  someoneElse,
}

// The greeting line up to its first comma, full stop or new line.
final _greetLine = RegExp(r'\bDear\s+([A-Za-z][^,:;!\n]{0,80})');

const _titles = {'mr', 'mrs', 'ms', 'miss', 'dr', 'w/ro', 'wro', 'ato', 'w/rt', 'sir', 'madam'};

/// Words that name a company, shop or group, never a person.
final _businessWord = RegExp(
  r'\b(?:plc|p\.l\.c|s\.?c|share company|ltd|limited|trading|enterprises?|import|export|industr(?:y|ies)|'
  r'manufacturing|construction|association|church|mosque|cooperative|co-?op|union|foundation|ngo|'
  r'hotel|restaurant|cafe|pharmacy|clinic|hospital|school|academy|college|agency|services|solutions|'
  r'consult(?:ing|ancy)?|technolog(?:y|ies)|logistics|transport|motors|group|company|corp(?:oration)?|inc|'
  r'idd?ir|edir|equb|iqub)\b',
  caseSensitive: false,
);

// Two names joined: "ABEBE KEBEDE AND SARA ALI", "Abebe & Sara", "ABEBE OR SARA", "ABEBE/SARA".
final _twoNames = RegExp(r"^[A-Za-z'.-]+(?:\s+[A-Za-z'.-]+){0,3}\s*(?:\band\b|\bor\b|&|/)\s*[A-Za-z'.-]{2,}",
    caseSensitive: false);

/// Reads the greetings in one account's messages ([raws], newest first) and guesses whose account
/// it is. [ownerFirst] is the person's own first name, when known; [ownerFather] their father's
/// name, so another Abebe isn't taken for them. Null when nothing points away
/// from the person: most accounts greet "Dear Customer" or the person themselves.
WhoseGuess? guessWhose(Iterable<String> raws, String? ownerFirst, [String? ownerFather]) {
  var named = 0, other = 0, joint = 0;
  for (final raw in raws) {
    final line = _greetLine.firstMatch(raw)?.group(1)?.split(RegExp(r'\.\s')).first.trim();
    if (line == null || line.isEmpty) continue;
    // Cut the line where the message itself starts ("Dear Abebe your account ...").
    final words = <String>[];
    for (final w in line.split(RegExp(r'\s+'))) {
      final lw = w.toLowerCase().replaceAll(RegExp(r'[.,]+$'), '');
      if (lw != 'and' && lw != 'or' && _stop.contains(lw)) break;
      words.add(w);
    }
    // "Dear Mr Abebe", "Dear Miss Peniel": the title is not the name.
    while (words.isNotEmpty && _titles.contains(words.first.toLowerCase().replaceAll('.', ''))) {
      words.removeAt(0);
    }
    if (words.isEmpty || _notNames.contains(words.first.toLowerCase())) continue;
    final name = words.join(' ');
    if (_businessWord.hasMatch(name)) return WhoseGuess.business;
    named++;
    if (_twoNames.hasMatch(name)) joint++;
    String letters(String w) => w.replaceAll(RegExp(r'[^A-Za-z]'), '');
    if (ownerFirst == null) continue;
    if (!sameFirstName(letters(words.first), ownerFirst)) {
      other++;
    } else if (ownerFather != null && words.length > 1 && _otherFather(letters(words[1]), ownerFather)) {
      other++;
    }
  }
  if (named == 0) return null;
  if (joint * 2 > named) return WhoseGuess.joint;
  // Most of its greetings name someone else, and more than once: not the person's own account.
  if (other >= 2 && other * 10 >= named * 6) return WhoseGuess.someoneElse;
  return null;
}

/// The name an account's messages greet, as written ("Meron", "ABC Trading Plc"), or null.
String? greetedName(Iterable<String> raws) {
  for (final raw in raws) {
    final g = greetingName(raw);
    if (g != null) return g.join(' ');
  }
  return null;
}

/// The one person a message greets ("Dear YOHANNES TADESSE," gives Yohannes / Yohannes Tadesse),
/// or null for "Dear Customer", a company, two people, a title alone or no greeting.
({String first, String full})? greetedPerson(String raw) {
  final line = _greetLine
      .firstMatch(raw)
      ?.group(1)
      ?.replaceFirst(RegExp(r'^(?:mr|mrs|ms|miss|dr|w/ro|w/t|ato)\.?\s+', caseSensitive: false), '')
      .split(RegExp(r'\.\s'))
      .first
      .trim();
  if (line == null || line.isEmpty) return null;
  final words = <String>[];
  for (final w in line.split(RegExp(r'\s+'))) {
    final lw = w.toLowerCase().replaceAll(RegExp(r'[.,]+$'), '');
    if (lw != 'and' && lw != 'or' && _stop.contains(lw)) break;
    words.add(w);
    if (words.length == 4) break;
  }
  while (words.isNotEmpty && _titles.contains(words.first.toLowerCase().replaceAll('.', ''))) {
    words.removeAt(0);
  }
  if (words.isEmpty || _notNames.contains(words.first.toLowerCase())) return null;
  final name = words.join(' ');
  if (_businessWord.hasMatch(name) || _twoNames.hasMatch(name)) return null;
  final clean = [
    for (final w in words)
      if (w.replaceAll(RegExp(r"[^A-Za-z'-]"), '').length > 1) _title(w.replaceAll(RegExp(r"[^A-Za-z'-]"), '')),
  ];
  if (clean.isEmpty || clean.first.length < 3) return null;
  return (first: clean.first, full: clean.join(' '));
}

/// Clearly another father's name: not an initial, a spelling slip, or the same sounds spelled another way.
bool _otherFather(String a, String b) =>
    a.length > 2 && b.length > 2 && !sameFirstName(a, b) && nameSounds(a) != nameSounds(b);

// The consonant of each row of the Ethiopic alphabet from U+1200, eight letters a row; '-' has none.
const _geezRows = 'hlhmsrsskkkkbvtchhnn-kkkkw-zzyddjgggtcpssfp';

/// The consonants of a name, so one written in Ge'ez letters can be compared with the bank's Latin
/// spelling: "ሰለሞን" and "Solomon" both give "slmn". W and Y count only at the start, because Latin
/// spellings use them for vowels; a starting vowel is "a".
String nameSounds(String name) {
  final out = StringBuffer();
  void add(String c, bool start) {
    if (c == '-') {
      if (start) out.write('a');
    } else if (start || (c != 'w' && c != 'y' && c != 'h')) {
      out.write(c);
    }
  }

  if (RegExp('[\u1200-\u1357]').hasMatch(name)) {
    var start = true;
    for (final u in name.runes) {
      if (u < 0x1200 || u > 0x1357) continue;
      add(_geezRows[(u - 0x1200) >> 3], start);
      start = false;
    }
    return out.toString();
  }
  final latin = name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z]'), '')
      .replaceAll('ph', 'f')
      .replaceAll(RegExp('sh|ts|tz'), 's')
      .replaceAll('ch', 'c')
      .replaceAll(RegExp('kh|q'), 'k')
      .replaceAll('zh', 'z')
      .replaceAllMapped(RegExp(r'([a-z])\1+'), (m) => m[1]!);
  for (var i = 0; i < latin.length; i++) {
    add('aeiou'.contains(latin[i]) ? '-' : latin[i], i == 0);
  }
  return out.toString();
}

/// The greeted first name that sounds like [typed] (a name in Ge'ez letters), the most used first.
String? greetedLike(String typed, Iterable<String> raws) {
  final want = nameSounds(typed);
  if (want.length < 2) return null;
  final counts = <String, int>{};
  for (final raw in raws) {
    final g = greetedPerson(raw)?.first;
    if (g != null && nameSounds(g) == want) counts[g] = (counts[g] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

/// Whether [a] and [b] are the same first name: alike spellings (Solomon / Solomen) or one cut
/// short (Sol / Solomon, Yoni stays different from Yohannes).
bool sameFirstName(String a, String b) {
  final x = a.toLowerCase(), y = b.toLowerCase();
  if (_alike(x, y)) return true;
  final short = x.length < y.length ? x : y, long = x.length < y.length ? y : x;
  return short.length >= 3 && long.startsWith(short);
}
