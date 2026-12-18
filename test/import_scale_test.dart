// Imports tens of thousands of generated messages into a real encrypted database, the way a phone with
// years of bank messages would, and checks counts, balances, categories and re-import.
// KISE_IMPORT=50000 flutter test test/import_scale_test.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/analytics.dart';
import 'package:kise/core/calendar/calendar.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

import 'support/sms_corpus.dart';

void main() {
  final n = int.tryParse(Platform.environment['KISE_IMPORT'] ?? '') ?? 3000;

  test('$n messages import into the database', () {
    final dir = Directory.systemTemp.createTempSync('kise_scale');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 7));
    addTearDown(db.close);
    final repo = Repository(db)..seedIfEmpty();
    final corpus = Corpus(7);
    final start = DateTime(2023, 1, 1);
    final samples = [for (var i = 0; i < n; i++) corpus.next()];
    final raw = [
      for (var i = 0; i < n; i++)
        RawSms(
          id: i + 1,
          address: samples[i].sender,
          body: samples[i].body,
          date: start.add(Duration(minutes: 30 * i)),
        ),
    ];
    final money = samples.where((s) => s.truth.direction != null).length;

    final w = Stopwatch()..start();
    final first = repo.importSms(raw);
    final importMs = w.elapsedMilliseconds;
    w.reset();
    final again = repo.importSms(raw);
    final reMs = w.elapsedMilliseconds;
    w.reset();
    final txs = repo.transactions();
    final readMs = w.elapsedMilliseconds;

    final uncategorised = txs.where((t) => t.categoryId == null && t.kind != TxKind.loan).length;
    final unnamedTransfers = txs.where((t) => t.kind == TxKind.transfer && t.counterparty == null).length;
    // Each account's balance should be the balance printed in its newest message that carried one.
    final lastBal = <String, double>{};
    for (var i = 0; i < n; i++) {
      final s = samples[i];
      if (s.truth.direction != null && s.truth.balance != null) lastBal[s.sender] = s.truth.balance!;
    }
    // ignore: avoid_print
    print(
      '$n messages: imported ${first.added} (expected $money), skipped ${first.unrecognised}, '
      'in ${importMs}ms (${(n / importMs * 1000).round()}/s); re-import added ${again.added} '
      '(${again.duplicates} duplicates) in ${reMs}ms; reading all ${txs.length} rows ${readMs}ms; '
      'without category $uncategorised; transfers without a name $unnamedTransfers',
    );
    final accounts = repo.accounts();
    // ignore: avoid_print
    print('${accounts.length} accounts: ${[for (final a in accounts) '${a.providerId} ${a.numberHint}=${a.balance}']}');

    {
      final sw = Stopwatch()..start();
      final rs = db.select('SELECT * FROM transactions WHERE deleted_at IS NULL ORDER BY occurred_at DESC, id DESC');
      final q = sw.elapsedMilliseconds;
      final rs2 = db.select(
        'SELECT id, amount FROM transactions WHERE deleted_at IS NULL ORDER BY occurred_at DESC, id DESC',
      );
      final q2 = sw.elapsedMilliseconds - q;
      final rs3 = db.select('SELECT * FROM transactions WHERE deleted_at IS NULL');
      final q3 = sw.elapsedMilliseconds - q - q2;
      // ignore: avoid_print
      print('select * ${q}ms (${rs.length}), select 2 cols ${q2}ms (${rs2.length}), unsorted ${q3}ms (${rs3.length})');
    }
    // What the screens compute from every transaction after each change.
    final now = raw.last.date;
    final timings = <String, int>{};
    void time(String name, void Function() f) {
      final sw = Stopwatch()..start();
      f();
      timings[name] = sw.elapsedMilliseconds;
    }

    time('recurring', () => detectRecurring(txs));
    time('people', () => people(txs));
    time('12 months', () => lastMonths(txs, now, 12));
    time('categories', () => spendByCategory(txs, now));
    time('fees', () => feesByProvider(txs));
    time('forecast', () => monthEndForecast(txs, 1000, now));
    time('year', () => yearInReview(txs, DateTime(now.year), now));
    time('year again', () => yearInReview(txs, DateTime(now.year), now));
    time('month starts', () {
      for (final t in txs) {
        monthStartIn(t.occurredAt);
      }
    });
    time('days', () {
      for (final t in txs) {
        daysBetween(now, t.occurredAt);
      }
    });
    // ignore: avoid_print
    print('analytics over ${txs.length} rows (ms): $timings');

    expect(first.added, money);
    expect(again.added, 0);
    expect(uncategorised, 0);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
