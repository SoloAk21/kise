// A mixed inbox: adverts and announcements (about half), look-alikes that move no money, and real
// transactions. Kise must read every real one exactly and none of the rest.
// KISE_NOISE=50000 flutter test test/noise_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';

import 'support/noise_corpus.dart';
import 'support/sms_corpus.dart';

void main() {
  final n = int.tryParse(Platform.environment['KISE_NOISE'] ?? '') ?? 6000;

  test('$n mixed messages: adverts, announcements and look-alikes are never money', () {
    final noise = NoiseCorpus(18), real = Corpus(1218), roll = Random(7);
    final count = <String, int>{}, wrongs = <String, List<String>>{};
    // KISE_DUMP=file writes every message (kind, sender, body) for checking the phone-side alert reader.
    final dumpPath = Platform.environment['KISE_DUMP'];
    final dump = dumpPath == null ? null : StringBuffer();
    String esc(String b) => b.replaceAll('\\', '\\\\').replaceAll('\n', '\\n').replaceAll('\t', ' ');
    for (var i = 0; i < n; i++) {
      if (roll.nextInt(100) < 25) {
        final s = real.next();
        count['real'] = (count['real'] ?? 0) + 1;
        final p = parseSms(s.sender, s.body);
        final ok = s.truth.direction == null ? p == null : p != null && p.amount == s.truth.amount;
        if (!ok) wrongs.putIfAbsent('real: ${s.template}', () => []).add(s.body);
        dump?.writeln('${s.truth.direction ?? 'none'}\t${s.sender}\t${esc(s.body)}');
        continue;
      }
      final s = noise.next();
      count[s.kind] = (count[s.kind] ?? 0) + 1;
      dump?.writeln('none\t${s.sender}\t${esc(s.body)}');
      final p = parseSms(s.sender, s.body);
      if (p != null) {
        wrongs.putIfAbsent('${s.kind}: ${s.template}', () => []).add('${p.direction.name} ${p.amount} ⟵ ${s.body}');
      } else if (whyNotParsed(s.body) == SmsClass.other && looksFinancial(s.body)) {
        // Not money, but it would sit in the person's "To check" list as if Kise had missed one.
        wrongs.putIfAbsent('to check: ${s.kind}: ${s.template}', () => []).add(s.body);
      }
    }
    if (dump != null) File(dumpPath!).writeAsStringSync(dump.toString());
    final bad = wrongs.values.fold<int>(0, (a, l) => a + l.length);
    final report = StringBuffer(
      '$n messages $count, ${n - bad} right (${((n - bad) / n * 100).toStringAsFixed(2)}%)\n',
    );
    for (final e in (wrongs.entries.toList()..sort((a, b) => b.value.length - a.value.length))) {
      report.writeln('  ${e.key}: ${e.value.length}, e.g. ${e.value.first.replaceAll('\n', '⏎')}');
    }
    // ignore: avoid_print
    print(report);
    expect(bad, 0, reason: report.toString());
  });
}
