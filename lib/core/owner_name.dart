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
