// Reads millions of made-up messages on every core and checks each against the known answer.
//   dart compile exe tool/sms_stress.dart -o build/sms_stress && build/sms_stress 5000000 [seed]
// Exits 1 when anything is wrong. The share of each part:
//   corpus    invented messages in the banks' real wordings (test/support/sms_corpus.dart)
//   wordings  wordings collected from other projects, under every sender ID of every bank,
//             microfinance institution and wallet, roughened (test/support/wordings.dart)
//   noise     adverts, announcements and look-alikes that move no money
//   broken    real messages cut short, joined or scrambled: must never crash or take long
//   chains    account histories with lost, late, doubled and overtaking messages
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:kise/core/categorize/categorizer.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';

import '../test/support/chains.dart';
import '../test/support/noise_corpus.dart';
import '../test/support/sms_corpus.dart';
import '../test/support/wordings.dart';

typedef Part = ({
  Map<String, int> count,
  Map<String, int> wrong,
  Map<String, String> samples,
  int slowest,
  ChainResult chains,
});

Part _work(int n, int seed) {
  final count = <String, int>{}, wrong = <String, int>{}, samples = <String, String>{};
  var slowest = 0;
  final watch = Stopwatch()..start();
  ParsedSms? read(String sender, String body) {
    final from = watch.elapsedMicroseconds;
    final p = parseSms(sender, body);
    slowest = max(slowest, watch.elapsedMicroseconds - from);
    return p;
  }

  void check(String part, String what, String? miss, String body) {
    count[part] = (count[part] ?? 0) + 1;
    if (miss == null) return;
    wrong[part] = (wrong[part] ?? 0) + 1;
    if (samples.length < 40) samples.putIfAbsent('$part $what', () => '$miss ⟵ ${body.replaceAll('\n', '⏎')}');
  }

  final cats = [
    for (var i = 0; i < builtinCategories.length; i++)
      Category(id: i + 1, name: builtinCategories[i].$1, icon: '', color: 0, isIncome: builtinCategories[i].$5),
  ];
  final cz = Categorizer(rules: const [], categories: cats);
  final corpus = Corpus(seed), noise = NoiseCorpus(seed + 1), r = Random(seed + 2);

  for (var i = 0; i < n * 35 ~/ 100; i++) {
    final s = corpus.next(), t = s.truth, p = read(s.sender, s.body);
    String? miss;
    if (t.direction == null) {
      if (p != null) miss = 'read as ${p.direction.name} ${p.amount}';
    } else if (p == null) {
      miss = 'not read';
    } else {
      final cat = cz.categorize(counterparty: p.counterparty, text: s.body, direction: p.direction, kind: p.kind);
      final charges = double.parse((p.fee + p.vat).toStringAsFixed(2));
      final name = cat == null ? null : cats[cat - 1].name;
      final got = (p.direction.name, p.kind.name, p.amount, charges, p.balance, p.counterparty, name);
      final want = (t.direction, t.kind, t.amount, t.charges, t.balance, t.counterparty, t.category);
      if (got != want) miss = 'got $got want $want';
    }
    check('corpus', s.template, miss, s.body);
  }

  final wordings = Wording.load();
  // Telebirr's savings pot is told apart from the wallet, so its wordings stay its own.
  final senders = [
    for (final p in providers)
      if (p.holdsMoney && p.id != 'telebirr')
        for (final s in p.senders) (p.id, s),
  ];
  for (var i = 0; i < n * 30 ~/ 100; i++) {
    final w = wordings[i % wordings.length], f = fill(w, r), body = roughen(f.body, r);
    // Each wording under its own sender once and under every other in turn after that.
    final (id, sender) = w.provider == 'telebirr' || i < wordings.length
        ? (w.provider, null)
        : senders[(i ~/ wordings.length + i) % senders.length];
    final p = sender == null ? parseBody(id, body) : read(sender, body);
    final miss = p != null && p.providerId != id ? 'filed under ${p.providerId} not $id' : differs(w, f, p);
    check('wordings', w.text.substring(0, min(60, w.text.length)), miss, body);
  }

  for (var i = 0; i < n * 25 ~/ 100; i++) {
    final s = noise.next(), p = read(s.sender, s.body);
    String? miss;
    if (p != null) {
      miss = 'read as ${p.direction.name} ${p.amount}';
    } else if (whyNotParsed(s.body) == SmsClass.other && looksFinancial(s.body)) {
      miss = 'would sit in To check';
    }
    check('noise', '${s.kind} ${s.template}', miss, s.body);
  }

  for (var i = 0; i < n * 5 ~/ 100; i++) {
    final s = i.isEven ? corpus.next().body : fill(wordings[r.nextInt(wordings.length)], r).body;
    final cut = r.nextInt(s.length + 1);
    final body = switch (r.nextInt(5)) {
      0 => s.substring(0, cut),
      1 => s.substring(cut),
      2 => s + s,
      3 => String.fromCharCodes([for (final c in s.codeUnits) r.nextInt(25) == 0 ? 32 + r.nextInt(90) : c]),
      _ => s.substring(0, cut) + '1,2.3*' * r.nextInt(150) + s.substring(cut),
    };
    String? miss;
    try {
      final p = read(senders[i % senders.length].$2, body);
      if (p != null && !(p.amount > 0 && p.amount.isFinite && p.fee >= 0 && p.vat >= 0)) miss = 'read as ${p.amount}';
    } catch (e) {
      miss = 'crashed: $e';
    }
    check('broken', '${r.nextInt(9)}', miss, body);
  }

  final chains = runChains(n * 5 ~/ 100 ~/ 48, seed + 3);
  return (count: count, wrong: wrong, samples: samples, slowest: slowest, chains: chains);
}

Future<void> main(List<String> args) async {
  final n = args.isEmpty ? 1000000 : int.parse(args[0]);
  final seed = args.length > 1 ? int.parse(args[1]) : 1;
  final cores = Platform.numberOfProcessors;
  final watch = Stopwatch()..start();
  // Small pieces, so that no core waits for a slower one.
  final pieces = max(cores, n ~/ 100000), each = n ~/ pieces;
  var next = 0;
  final done = <Part>[];
  await Future.wait([
    for (var c = 0; c < cores; c++)
      () async {
        while (next < pieces) {
          final s = seed * 1000003 + 10 * next++;
          done.add(await Isolate.run(() => _work(each, s)));
        }
      }(),
  ]);
  final count = <String, int>{}, wrong = <String, int>{}, samples = <String, String>{}, chains = ChainResult();
  for (final p in done) {
    p.count.forEach((k, v) => count[k] = (count[k] ?? 0) + v);
    p.wrong.forEach((k, v) => wrong[k] = (wrong[k] ?? 0) + v);
    samples.addAll(p.samples);
    chains.add(p.chains);
  }
  final total = count.values.fold(chains.messages, (a, b) => a + b);
  stdout.writeln('$total messages in ${watch.elapsed.inSeconds} s, seed $seed');
  for (final k in count.keys) {
    stdout.writeln('  ${k.padRight(9)} ${count[k]} checked, ${wrong[k] ?? 0} wrong');
  }
  stdout.writeln('  chains    $chains');
  stdout.writeln('  slowest message ${done.map((p) => p.slowest).reduce(max) / 1000} ms');
  for (final e in samples.entries.take(60)) {
    stdout.writeln('  ✗ ${e.key}\n      ${e.value}');
  }
  if (wrong.isNotEmpty || !chains.good) exitCode = 1;
}
