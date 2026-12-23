// Runs Kise over a real "SMS Backup & Restore" file on the owner's own computer and prints only what a
// developer needs: counts, and the wording of messages with every name, number, sum and link left out.
//   KISE_BACKUP=folder-or-file flutter test test/backup_check_test.dart
// Without KISE_BACKUP only the privacy of the report itself is tested. Nothing is written to disk.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/balance_check.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/core/sms/reference.dart';
import 'package:kise/core/sms/secret_codes.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

final _sms = RegExp(r'<sms\s[^>]*?/>', dotAll: true);
final _attribute = RegExp(r'([\w-]+)="([^"]*)"');
final _entity = RegExp(r'&(#x?[0-9a-fA-F]+|amp|lt|gt|quot|apos);');

String _unescape(String s) => s.replaceAllMapped(_entity, (m) {
  final e = m[1]!;
  if (!e.startsWith('#')) return const {'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'"}[e]!;
  return String.fromCharCode(e.startsWith('#x') ? int.parse(e.substring(2), radix: 16) : int.parse(e.substring(1)));
});

/// The received messages, how many the file says it has, how many are in it, and whether it ends properly.
({List<RawSms> inbox, int? promised, int found, bool whole}) readBackup(String xml) {
  final inbox = <RawSms>[];
  var found = 0;
  for (final m in _sms.allMatches(xml)) {
    found++;
    final a = {for (final x in _attribute.allMatches(m[0]!)) x[1]!: x[2]!};
    if (a['type'] != '1') continue;
    inbox.add(
      RawSms(
        id: found,
        address: _unescape(a['address'] ?? ''),
        body: _unescape(a['body'] ?? ''),
        date: DateTime.fromMillisecondsSinceEpoch(int.tryParse(a['date'] ?? '') ?? 0),
      ),
    );
  }
  return (
    inbox: inbox,
    promised: int.tryParse(RegExp(r'<smses[^>]*\bcount="(\d+)"').firstMatch(xml)?.group(1) ?? ''),
    found: found + '<mms '.allMatches(xml).length,
    whole: xml.trimRight().endsWith('</smses>'),
  );
}

/// Turns messages into wordings. A word is only shown when Kise's own sources already contain it, or
/// when it is written small and stands in several messages; everything else becomes its shape.
class Shaper {
  Shaper(Iterable<String> bodies, String known) {
    for (final w in _word.allMatches(known)) {
      _known.add(w[0]!.toLowerCase());
    }
    _known.removeAll(_people);
    final seen = <String, int>{}, big = <String>{};
    for (final b in bodies) {
      for (final w in {for (final m in _word.allMatches(b)) m[0]!}) {
        if (w == w.toLowerCase() && w != w.toUpperCase()) {
          seen[w] = (seen[w] ?? 0) + 1;
        } else {
          big.add(w.toLowerCase());
        }
      }
    }
    // Never a word that is also written with a capital somewhere: that may be a name typed small.
    _common.addAll([
      for (final e in seen.entries)
        if (e.value >= 5 && !big.contains(e.key)) e.key,
    ]);
  }

  static final _word = RegExp(r'[A-Za-z]+|[\u1200-\u137F]+');
  static final _token = RegExp(
    r"https?://\S+|www\.\S+|\S+@\S+|\d[\d,]*(?:\.\d+)?|[A-Za-z]+|[\u1200-\u137F]+|\s+|.",
    dotAll: true,
  );
  static const _people = {
    'abebe', 'kebede', 'girma', 'hana', 'alemu', 'dawit', 'gebre', 'tola', 'almaz', 'selam', 'sample', 'person', //
    'አበበ', 'ከበደ', 'ሳራ', 'ሀና', 'ሃና', 'ግርማ', 'አልማዝ', 'ዳዊት', 'ሰላም',
  };
  final _known = <String>{}, _common = <String>{};

  String call(String body, [ParsedSms? p]) {
    var s = body;
    final name = p?.counterparty;
    if (name != null && name.length > 1) {
      s = s.replaceAll(RegExp(RegExp.escape(name).replaceAll(' ', r'\s+'), caseSensitive: false), '\uE000');
    }
    if (p?.reference case final r? when r.length > 3) s = s.replaceAll(r, '\uE001');
    final out = StringBuffer();
    var greeted = false;
    for (final m in _token.allMatches(s)) {
      final t = m[0]!;
      if (t == '\uE000') {
        out.write('{WHO}');
      } else if (t == '\uE001') {
        out.write('{REF}');
      } else if (t.contains('://') || t.startsWith('www.') || t.contains('@') && t.length > 1) {
        out.write('{URL}');
      } else if (t.trim().isEmpty) {
        out.write(t.contains('\n') ? '⏎' : ' ');
        continue;
      } else if (RegExp(r'^\d').hasMatch(t)) {
        final v = double.tryParse(t.replaceAll(',', ''));
        out.write(
          p == null || v == null
              ? t.replaceAll(RegExp(r'\d+'), '0')
              : v == p.amount
              ? '{AMT}'
              : v == p.balance
              ? '{BAL}'
              : v > 0 && (v == p.fee || v == p.vat)
              ? '{FEE}'
              : t.contains('.')
              ? '0.0'
              : '0',
        );
      } else if (_word.hasMatch(t)) {
        final w = t.toLowerCase();
        final title = const {'customer', 'mr', 'mrs', 'ms', 'ato', 'our', 'valued', 'ደንበኛ', 'ደንበኛችን'}.contains(w);
        if (greeted && !title) {
          out.write('{NAME}');
        } else if (_known.contains(w) || _common.contains(t)) {
          out.write(t);
        } else {
          out.write(t.codeUnitAt(0) > 0x1200 ? '{am}' : (t == w ? '{x}' : '{X}'));
        }
        greeted = w == 'dear' || w == 'ውድ' || (greeted && title);
        continue;
      } else {
        out.write(t);
      }
      greeted = false;
    }
    return out
        .toString()
        .replaceAll(RegExp(r'(?:\{(?:X|x|am|NAME)\}\s*){2,}'), '{X}+ ')
        .replaceAll(RegExp(r'0(?:[*xX]+0?)+|[*xX]{2,}0'), '{MASK}')
        .replaceAll(RegExp(' +'), ' ');
  }
}

String _known() => [
  File('test/support/wordings.json').readAsStringSync(),
  File('lib/core/sms/parser.dart').readAsStringSync(),
  File('lib/core/sms/providers.dart').readAsStringSync(),
].join('\n');

void main() {
  test('the report shows no name, number, sum or link', () {
    final bodies = [
      'Dear Biruktawit your Account 1*****7788 has been credited with ETB 4,321.09 from Zinash Worku. Your Current '
          'Balance is ETB 98,765.43. https://x.et/?id=FT26001ABCDE',
      for (var i = 0; i < 6; i++) 'ውድ ብሩክታዊት ወደ ዝናሽ ወርቁ 55.00 ብር ልከዋል zinash $i call Zinash on 0911000000',
    ];
    final shape = Shaper(bodies, _known());
    for (final b in bodies) {
      for (final s in [shape(b), shape(b, parseBody('cbe', b))]) {
        for (final secret in [
          'iruk',
          'inash',
          'ብሩክ',
          'ዝናሽ',
          'ወርቁ',
          'orku',
          '7788',
          '4,321',
          '98,765',
          '0911',
          'FT26',
          '55.0',
        ]) {
          expect(s.contains(secret), isFalse, reason: '$secret in $s');
        }
      }
    }
    expect(shape(bodies.first), contains('has been credited with ETB'));
  });

  final path = Platform.environment['KISE_BACKUP'];
  if (path == null) return;
  test('the backup', () {
    final files = FileSystemEntity.isDirectorySync(path)
        ? ([
            for (final f in Directory(path).listSync())
              if (f is File && f.path.toLowerCase().endsWith('.xml')) f,
          ]..sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync())))
        : [File(path)];
    final o = StringBuffer();
    if (files.isEmpty) fail('NO XML FILE');
    final backup = readBackup(utf8.decode(files.last.readAsBytesSync(), allowMalformed: true));
    final inbox = backup.inbox;
    o.writeln(
      '${files.length} xml file(s); newest ${files.last.lengthSync() ~/ 1024} KB; says ${backup.promised} messages, '
      'has ${backup.found}, ends properly: ${backup.whole}; ${inbox.length} received',
    );
    final mine = [
      for (final m in inbox)
        if (providerForSender(m.address) != null) m,
    ];
    final shape = Shaper([for (final m in inbox) m.body], _known());

    // Institutions Kise doesn't know: a named sender whose message reads like money moving.
    final strangers = <String, int>{}, theirWords = <String, int>{};
    for (final m in inbox) {
      if (providerForSender(m.address) != null || RegExp(r'^[+\d\s-]+$').hasMatch(m.address)) continue;
      if (isCodeMessage(m.body)) continue;
      final p = parseBody('cbe', m.body);
      if (p == null) continue;
      strangers[m.address] = (strangers[m.address] ?? 0) + 1;
      final s = '${m.address} ▸ ${shape(m.body, p)}';
      theirWords[s] = (theirWords[s] ?? 0) + 1;
    }
    o.writeln('senders Kise does not know that seem to report money: $strangers');

    final count = <String, Map<String, int>>{};
    final read = <String, (int, ParsedSms)>{}, unread = <String, int>{};
    final set = <String, int>{}, rest = <String, int>{};
    final wrongDay = <String, int>{};
    var slowest = 0;
    final watch = Stopwatch()..start();
    for (final m in mine) {
      final id = providerForSender(m.address)!.id;
      final from = watch.elapsedMicroseconds;
      final p = isCodeMessage(m.body) ? null : parseBody(id, m.body);
      if (watch.elapsedMicroseconds - from > slowest) slowest = watch.elapsedMicroseconds - from;
      final kind = isCodeMessage(m.body)
          ? 'code'
          : p != null
          ? 'read'
          : whyNotParsed(m.body) == SmsClass.other && looksFinancial(m.body)
          ? 'UNREAD'
          : whyNotParsed(m.body).name;
      final c = count.putIfAbsent(id, () => {});
      c[kind] = (c[kind] ?? 0) + 1;
      if (kind == 'code') continue;
      final s = '$id ▸ ${shape(m.body, p)}';
      if (p != null) {
        final meaning =
            '$s ⇒ ${p.direction.name} ${p.kind.name} ${p.confidence.name}'
            '${p.balance == null ? ' NOBAL' : ''}${p.fee + p.vat > 0 ? ' charges' : ''}'
            '${p.counterparty == null ? ' NONAME' : ''}${p.ownMove ? ' own' : ''}';
        read[meaning] = ((read[meaning]?.$1 ?? 0) + 1, p);
        if (referenceFits(id, p.reference, m.date, body: m.body, written: textDate(m.body)) == false) {
          wrongDay[s] = (wrongDay[s] ?? 0) + 1;
        }
      } else if (kind == 'UNREAD') {
        unread[s] = (unread[s] ?? 0) + 1;
      } else if (looksFinancial(m.body)) {
        set['$kind $s'] = (set['$kind $s'] ?? 0) + 1;
      } else {
        rest['$kind $s'] = (rest['$kind $s'] ?? 0) + 1;
      }
    }
    o.writeln('${mine.length} from institutions Kise knows; slowest message ${slowest / 1000} ms');
    count.forEach((k, v) => o.writeln('  $k $v'));

    void list(String title, Map<String, int> m, int most, [int width = 420]) {
      final l = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      o.writeln('\n== $title: ${l.length} wordings, ${l.fold(0, (a, e) => a + e.value)} messages');
      for (final e in l.take(most)) {
        o.writeln('${e.value}× ${e.key.length > width ? '${e.key.substring(0, width)}…' : e.key}');
      }
    }

    final r = Repository(openDatabase(':memory:', null))
      ..seedIfEmpty()
      ..reconcile();
    addTearDown(r.close);
    watch.reset();
    final res = r.importSms(inbox);
    r.reconcile();
    o.writeln('\nimported in ${watch.elapsedMilliseconds} ms: ${res.added} added, ${res.duplicates} doubles');
    final txs = r.transactions(), byId = {for (final t in txs) t.id: t};
    final bodies = {for (final m in inbox) m.id: m.body};
    final around = <String, int>{}, broken = <String, int>{}, silent = <String, int>{};
    for (final a in r.accounts()) {
      final events = [
        for (final t in txs.reversed)
          if (t.accountId == a.id) BalanceEvent.of(t),
      ];
      final h = checkBalances(a.id, events);
      final stated = events.where((e) => e.stated != null).length;
      final small = h.gaps.where((g) => g.quiet).length;
      o.writeln(
        '  account ${a.id} ${a.providerId}: ${events.length} transactions, $stated state a balance, '
        '${h.proven.length} proven by it, ${h.gaps.length} gaps ($small small), reliable ${h.reliable}'
        '${h.reliable ? '' : ' (${h.why})'}',
      );
      // A message without a balance: does the next balance count it?
      BalanceEvent? base;
      final since = <BalanceEvent>[];
      for (final e in h.order) {
        if (e.stated == null) {
          since.add(e);
          continue;
        }
        if (base != null && since.length == 1) {
          final off = e.stated! - base.stated! - e.change, x = since.single;
          final how = (off - x.change).abs() < 0.06
              ? 'counted'
              : off.abs() < 0.06
              ? 'NOT counted'
              : 'unclear';
          final raw = byId[x.id]!.raw!;
          final s = '${a.providerId} $how: ${shape(raw, parseBody(a.providerId, raw))}';
          silent[s] = (silent[s] ?? 0) + 1;
        }
        base = e;
        since.clear();
      }
      if (!h.reliable) {
        // Each balance against the one before it: what the difference equals says what was misread.
        final kinds = <String, int>{};
        BalanceEvent? last;
        var moved = 0.0, line = '';
        for (final e in events) {
          if (e.stated == null) {
            moved += e.change;
            line += '-';
            continue;
          }
          if (last != null) {
            final off = e.stated! - last.stated! - moved - e.change;
            bool eq(double a, double b) => (a - b).abs() < 0.06;
            final kind = off.abs() <= 0.5
                ? 'ok'
                : eq(off, -e.change)
                ? 'did not move'
                : eq(off, last.change - e.change)
                ? 'balance before'
                : eq(off, -2 * e.change)
                ? 'wrong way'
                : eq(off.abs(), e.charges)
                ? 'charges'
                : eq(off, -moved) && moved != 0
                ? 'messages between do not count'
                : off.abs() < 20
                ? 'under 20'
                : off > 0
                ? 'more than expected'
                : 'less than expected';
            kinds[kind] = (kinds[kind] ?? 0) + 1;
            line += kind == 'ok'
                ? '.'
                : (kind == 'less than expected' ? '<' : (kind.startsWith('more') ? '>' : kind[0]));
            if (kind != 'ok') {
              final raw = byId[e.id]!.raw!;
              final s = '${a.providerId} $kind: ${shape(raw, parseBody(a.providerId, raw))}';
              broken[s] = (broken[s] ?? 0) + 1;
            }
          }
          last = e;
          moved = 0;
        }
        o.writeln('     $kinds\n     ${line.length > 700 ? line.substring(line.length - 700) : line}');
      }
      for (final g in h.gaps) {
        final at = h.order.indexWhere((e) => e.id == g.afterId);
        final before = at > 0 ? byId[h.order[at - 1].id] : null, after = byId[g.afterId];
        String of(Tx? t) => t?.raw == null ? '-' : shape(t!.raw!, parseBody(t.providerId, t.raw!));
        final between = [
          for (final m in mine)
            if (providerForSender(m.address)!.id == a.providerId &&
                !m.date.isBefore(g.from) &&
                !m.date.isAfter(g.to) &&
                !isCodeMessage(m.body) &&
                parseBody(a.providerId, m.body) == null &&
                looksFinancial(m.body))
              shape(m.body),
        ];
        final size = g.amount.abs() < 20 ? 'under 20' : (g.amount == g.amount.roundToDouble() ? 'round' : 'odd');
        // The gap against the two messages beside it: equal to one of their figures says what was misread.
        final hint = [
          for (final (n, t) in [('before', before), ('after', after)])
            if (t != null) ...[
              if ((g.amount.abs() - t.amount).abs() < 0.02) '=$n.amount',
              if ((g.amount.abs() - 2 * t.amount).abs() < 0.02) '=2×$n.amount',
              if (t.fee + t.vat > 0 && (g.amount.abs() - t.fee - t.vat).abs() < 0.02) '=$n.charges',
            ],
        ].join(' ');
        final line =
            '${a.providerId} ${g.amount < 0 ? 'out' : 'in'} ${g.cause.name} $size $hint'
            '\n     before: ${of(before)}\n     after:  ${of(after)}'
            '${between.isEmpty ? '' : '\n     not read between: ${between.take(3).join('\n        ')}'}';
        around[line] = (around[line] ?? 0) + 1;
      }
    }
    list('messages of senders Kise does not know', theirWords, 30);
    list('balances that do not follow, unreliable accounts', broken, 60, 500);
    list('messages without a balance, against the next balance', silent, 40, 300);
    list('could be money but not read', unread, 60);
    list('gaps', around, 45, 1300);
    list('set aside (notice, advert) though it names a sum', set, 60, 330);
    list('not about money, says Kise', rest, 150, 260);
    list('transaction number from another day', wrongDay, 15);
    list('read', {for (final e in read.entries) e.key: e.value.$1}, 400, 480);
    expect(bodies, isNotEmpty);
    // ignore: avoid_print
    print(o);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
