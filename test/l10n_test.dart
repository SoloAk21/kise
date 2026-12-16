import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const languages = ['am', 'om', 'ti', 'so'];

Map<String, dynamic> load(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final en = load('en');
  final keys = en.keys.where((k) => !k.startsWith('@')).toSet();

  for (final lang in languages) {
    test('$lang covers every English string', () {
      final other = load(lang).keys.where((k) => !k.startsWith('@')).toSet();
      expect(keys.difference(other), isEmpty, reason: 'missing in $lang');
      expect(other.difference(keys), isEmpty, reason: 'unknown keys in $lang');
    });

    test('$lang placeholders match English', () {
      final other = load(lang);
      final ph = RegExp(r'\{(\w+)\}');
      for (final k in keys) {
        final a = ph.allMatches(en[k] as String).map((m) => m.group(1)).toSet();
        final b = ph.allMatches(other[k] as String).map((m) => m.group(1)).toSet();
        expect(b, a, reason: '$lang $k');
      }
    });
  }
}
