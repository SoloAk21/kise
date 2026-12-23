// Every collected wording, filled in and roughened many times over.
// KISE_WORDINGS=200 flutter test test/wordings_test.dart (times each); millions: tool/sms_stress.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/parser.dart';

import 'support/wordings.dart';

void main() {
  final times = int.tryParse(Platform.environment['KISE_WORDINGS'] ?? '') ?? 12;
  final all = Wording.load();
  test('${all.length} collected wordings, $times times each', () {
    final r = Random(5), wrong = <int, (int, String)>{};
    for (var i = 0; i < all.length; i++) {
      for (var k = 0; k < times; k++) {
        final f = fill(all[i], r);
        final body = k == 0 ? f.body : roughen(f.body, r);
        final miss = differs(all[i], f, parseBody(all[i].provider, body));
        if (miss != null) wrong[i] = ((wrong[i]?.$1 ?? 0) + 1, '$miss ⟵ ${body.replaceAll('\n', '⏎')}');
      }
    }
    final report = [for (final e in wrong.entries) '#${e.key} ${e.value.$1}/$times ${e.value.$2}'].join('\n');
    expect(wrong, isEmpty, reason: report);
  });
}
