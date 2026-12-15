import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Amharic translation covers every English string', () {
    Map<String, dynamic> load(String f) => jsonDecode(File('lib/l10n/$f').readAsStringSync()) as Map<String, dynamic>;
    final en = load('app_en.arb').keys.where((k) => !k.startsWith('@')).toSet();
    final am = load('app_am.arb').keys.where((k) => !k.startsWith('@')).toSet();
    expect(en.difference(am), isEmpty, reason: 'missing in Amharic');
    expect(am.difference(en), isEmpty, reason: 'unknown keys in Amharic');
  });

  test('placeholders match between languages', () {
    final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, dynamic>;
    final am = jsonDecode(File('lib/l10n/app_am.arb').readAsStringSync()) as Map<String, dynamic>;
    final ph = RegExp(r'\{(\w+)\}');
    for (final k in en.keys.where((k) => !k.startsWith('@'))) {
      final a = ph.allMatches(en[k] as String).map((m) => m.group(1)).toSet();
      final b = ph.allMatches(am[k] as String).map((m) => m.group(1)).toSet();
      expect(b, a, reason: k);
    }
  });
}
