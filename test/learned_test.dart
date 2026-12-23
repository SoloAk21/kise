import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/learned.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

// A made-up format no built-in rule knows.
String msg(String amount, String bal, String name) =>
    'Gebeya Pay: Br $amount moved into wallet 0042 by $name. Wallet now holds Br $bal. Ref 7781';

void main() {
  test('figures exclude references and keep thousands', () {
    expect(figuresIn('ETB 1,250.00 to FT26081847CZ, balance 300'), ['1,250.00', '300']);
  });

  test('a taught shape reads the next message of that shape and nothing else', () {
    final f = LearnedFormat.teach(
      provider: 'gebeya',
      body: msg('500.00', '1,700.00', 'Abebe'),
      direction: Direction.credit,
      amountAt: 0,
      balanceAt: 2,
    )!;
    final p = f.read('gebeya', msg('1,250.50', '2,950.50', 'Selam'))!;
    expect((p.direction, p.amount, p.balance, p.confidence), (Direction.credit, 1250.5, 2950.5, Confidence.medium));
    expect(f.read('other', msg('1', '2', 'X')), isNull);
    expect(f.read('gebeya', 'Gebeya Pay: win Br 500 every day! Dial *123# now. Ref 7781'), isNull);
    final back = LearnedFormat.decodeAll(LearnedFormat.encodeAll([f])).single;
    expect(back.read('gebeya', msg('10', '20', 'Hana'))!.amount, 10);
  });

  test('teaching stores the message and reads waiting ones of the same shape', () {
    final dir = Directory.systemTemp.createTempSync('kise_learn');
    final r = Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 7)))..seedIfEmpty();
    final t0 = DateTime(2026, 12, 1, 9);
    r.db.execute('INSERT INTO unparsed(sms_id, provider, body, received_at) VALUES (?, ?, ?, ?)', [
      1,
      'cbe',
      msg('500.00', '1,700.00', 'Abebe'),
      t0.millisecondsSinceEpoch,
    ]);
    r.db.execute('INSERT INTO unparsed(sms_id, provider, body, received_at) VALUES (?, ?, ?, ?)', [
      2,
      'cbe',
      msg('200.00', '1,900.00', 'Selam'),
      t0.add(const Duration(hours: 1)).millisecondsSinceEpoch,
    ]);
    final ok = r.teachFormat(
      1,
      provider: 'cbe',
      body: msg('500.00', '1,700.00', 'Abebe'),
      at: t0,
      direction: Direction.credit,
      amountAt: 0,
      balanceAt: 2,
    );
    expect(ok, isTrue);
    expect(r.unparsed(), isEmpty);
    final txs = r.transactions()..sort((a, b) => a.amount.compareTo(b.amount));
    // Read from a taught shape, so unsure, but 1,700 + 200 = 1,900: the balances prove it.
    expect([for (final t in txs) (t.amount, t.needsReview)], [(200.0, false), (500.0, false)]);
    expect(r.accounts().single.balance, 1900.0);
    r.close();
    dir.deleteSync(recursive: true);
  });
}
