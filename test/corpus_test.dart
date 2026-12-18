// Reads tens of thousands of generated messages (real wordings, random names, sums and spacing) and
// checks every field against the known answer. KISE_CORPUS=50000 flutter test test/corpus_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/categorize/categorizer.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';

import 'support/sms_corpus.dart';

void main() {
  final n = int.tryParse(Platform.environment['KISE_CORPUS'] ?? '') ?? 3000;
  final cats = [
    for (var i = 0; i < builtinCategories.length; i++)
      Category(id: i + 1, name: builtinCategories[i].$1, icon: '', color: 0, isIncome: builtinCategories[i].$5),
  ];
  final cz = Categorizer(rules: const [], categories: cats);

  test('$n generated messages read exactly', () {
    final corpus = Corpus(2026);
    final seen = <String, int>{};
    final wrong = <String, List<String>>{};
    final watch = Stopwatch()..start();
    for (var i = 0; i < n; i++) {
      final s = corpus.next();
      seen[s.template] = (seen[s.template] ?? 0) + 1;
      final p = parseSms(s.sender, s.body);
      final t = s.truth;
      String? miss;
      if (t.direction == null) {
        if (p != null) miss = 'read as ${p.direction.name} ${p.amount}';
      } else if (p == null) {
        miss = 'not read';
      } else {
        final cat = cz.categorize(counterparty: p.counterparty, text: s.body, direction: p.direction, kind: p.kind);
        final got = (
          p.direction.name,
          p.kind.name,
          p.amount,
          double.parse((p.fee + p.vat).toStringAsFixed(2)),
          p.balance,
          p.counterparty,
          cat == null ? null : cats[cat - 1].name,
        );
        final want = (t.direction, t.kind, t.amount, t.charges, t.balance, t.counterparty, t.category);
        if (got != want) miss = 'got $got\n      want $want';
      }
      if (miss != null) wrong.putIfAbsent(s.template, () => []).add('$miss\n      ${s.body.replaceAll('\n', '⏎')}');
    }
    watch.stop();
    final bad = wrong.values.fold<int>(0, (a, l) => a + l.length);
    final report = StringBuffer()
      ..writeln(
        '$n messages in ${watch.elapsedMilliseconds} ms '
        '(${(n / watch.elapsedMicroseconds * 1e6).round()} per second), ${n - bad} exact '
        '(${((n - bad) / n * 100).toStringAsFixed(2)}%)',
      );
    for (final e in wrong.entries) {
      report.writeln('  ${e.key}: ${e.value.length}/${seen[e.key]} wrong, e.g. ${e.value.first}');
    }
    // ignore: avoid_print
    print(report);
    expect(bad, 0, reason: report.toString());
  });
}
