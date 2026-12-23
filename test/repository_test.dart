import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/analytics.dart';
import 'package:kise/core/crypto/crypto.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

RawSms sms(int id, String from, String body, [DateTime? at]) =>
    RawSms(id: id, address: from, body: body, date: at ?? DateTime(2026, 12, 1, 10).add(Duration(hours: id)));

const cbeOut = 'Dear Abebe You have successfully transferred ETB400.00 from account 1**4449 to account '
    '1**7318 (Almaz Tesfaye). Service charge of ETB 0.50 and VAT(15%) of ETB0.08 and Disaster Recovery(5%) of '
    '0.03 with total of ETB400.61 .Your current balance is ETB49,700.84. Thanks for Banking with CBE.';
const teleIn = 'Dear Abebe You have received ETB 150.00 from Meron Haile (2519****1234) on 02/11/2026 18:20:10. '
    'Your transaction number is DK11AB22CD. Your current E-Money Account balance is ETB 850.00.';
const airtime = 'Dear Abebe You have recharged ETB 50.00 airtime for 251911223344 on 03/11/2026 09:00:00. '
    'Your transaction number is DL22XY33ZZ. Your current E-Money Account balance is ETB 800.00.';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kise_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  Repository openRepo([Uint8List? key]) {
    final r = Repository(openDatabase('${dir.path}/t.db', key ?? Uint8List(32)..fillRange(0, 32, 7)));
    r.seedIfEmpty();
    return r;
  }

  group('encryption at rest', () {
    test('file on disk is not readable and wrong key is refused', () {
      final key = randomBytes(32);
      final r = openRepo(key);
      r.importSms([sms(1, 'CBE', cbeOut)]);
      r.close();

      final raw = File('${dir.path}/t.db').readAsBytesSync();
      expect(String.fromCharCodes(raw).contains('Almaz'), isFalse);
      expect(String.fromCharCodes(raw.sublist(0, 15)), isNot('SQLite format 3'));

      expect(() => openDatabase('${dir.path}/t.db', randomBytes(32)), throwsA(isA<WrongKeyException>()));
      final again = Repository(openDatabase('${dir.path}/t.db', key));
      expect(again.transactions().single.counterparty, 'Almaz Tesfaye');
      again.close();
    });

    test('a database made with the all-zero key is re-encrypted with the real key', () {
      final path = '${dir.path}/z.db';
      final zero = Repository(openDatabase(path, Uint8List(32)));
      zero.importSms([sms(1, 'CBE', cbeOut)]);
      zero.close();

      final key = randomBytes(32);
      final fixed = Repository(openDatabaseRecovering(path, key));
      expect(fixed.transactions().single.counterparty, 'Almaz Tesfaye');
      fixed.close();

      expect(() => openDatabase(path, Uint8List(32)), throwsA(isA<WrongKeyException>()));
      final again = Repository(openDatabase(path, key));
      expect(again.transactions(), hasLength(1));
      again.close();
      expect(() => openDatabaseRecovering(path, randomBytes(32)), throwsA(isA<WrongKeyException>()));
    });
  });

  test('account hints keep only the digits after the mask', () {
    expect(Repository.normalizeHint('1*****5678'), '5678');
    expect(Repository.normalizeHint('1**5678'), '5678');
    expect(Repository.normalizeHint('2*93'), '93');
    expect(Repository.normalizeHint('1000123456789'), '6789');
    expect(Repository.normalizeHint(null), '');
  });

  group('import', () {
    test('parses, categorises, tracks balances and skips personal messages', () {
      final r = openRepo();
      final res = r.importSms([
        sms(1, 'CBE', cbeOut),
        sms(2, '127', teleIn),
        sms(3, '127', airtime),
        sms(4, '0911223344', 'You have received ETB 1000 from mom'),
        sms(5, 'CBE', 'Your OTP is 123456'),
      ]);
      expect(res.added, 3);
      expect(r.lastSmsId, 5);

      final txs = r.transactions();
      expect(txs.length, 3);
      final cats = {for (final c in r.categories()) c.id: c.name};
      final air = txs.firstWhere((t) => t.kind == TxKind.airtime);
      expect(cats[air.categoryId], 'Airtime & internet');
      final inflow = txs.firstWhere((t) => t.direction == Direction.credit);
      expect(cats[inflow.categoryId], 'Money received');

      final accts = r.accounts();
      expect(accts.length, 2);
      final cbe = accts.firstWhere((a) => a.providerId == 'cbe');
      expect(cbe.balance, 49700.84);
      expect(cbe.numberHint, '4449');
      final tele = accts.firstWhere((a) => a.providerId == 'telebirr');
      expect(tele.balance, 800.00); // latest message wins
      r.close();
    });

    test('importing twice does not duplicate', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut), sms(2, '127', teleIn)]);
      final second = r.importSms([sms(1, 'CBE', cbeOut), sms(2, '127', teleIn), sms(9, '127', teleIn)]);
      expect(second.added, 0);
      expect(second.duplicates, 3);
      expect(r.transactions().length, 2);
      r.close();
    });

    test('unreadable bank messages are kept for review', () {
      final r = openRepo();
      final res = r.importSms([sms(1, 'Dashen', 'Dear customer, ETB 5000 moved by standing order to branch 12. Your balance is ETB 1,200.00')]);
      expect(res.unrecognised, 1);
      expect(r.unparsed().single.$3, contains('standing order'));
      r.dismissUnparsed(1);
      expect(r.unparsed(), isEmpty);
      r.close();
    });

    test('messages unrecognised earlier are read again on the next import', () {
      final r = openRepo();
      const body = 'Acc 01*****1234 Amt 2,500.00 Birr Cr on 12-Dec-2026.';
      r.db.execute("INSERT INTO unparsed(sms_id, provider, body, received_at) VALUES (9, 'dashen', ?, 0)", [body]);
      final res = r.importSms([]);
      expect(res.added, 1);
      expect(r.unparsed(), isEmpty);
      expect(r.transactions().single.amount, 2500);
      r.close();
    });

    test('only our own accounts are created, never the other side of a transfer', () {
      final r = openRepo();
      r.importSms([
        sms(1, 'CBE', cbeOut),
        sms(2, 'CBE', 'Dear Abebe, You have received ETB 1,200.00 from account 1**9911 (Hana Girma). '
            'Your current balance is ETB 3,400.00.'),
      ]);
      expect(r.accounts().map((a) => a.numberHint), ['4449']);
      r.close();
    });

    test('a person filed by hand keeps that category next time; "rent" does not match "current"', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut)]);
      final out = r.categories().firstWhere((c) => c.name == 'Transfers out');
      expect(r.transactions().single.categoryId, out.id);
      final family = r.categories().firstWhere((c) => c.name == 'Family & gifts');
      r.updateTx(r.transactions().single.copyWith(categoryId: family.id));
      r.importSms([sms(2, 'CBE', cbeOut.replaceAll('400.00', '500.00').replaceAll('ETB400.61', 'ETB500.61'))]);
      expect(r.transactions().every((t) => t.categoryId == family.id), isTrue);
      r.close();
    });

    test('after a restore on a new phone, its inbox is read again without doubles or losses', () {
      final old = openRepo();
      old.importSms([sms(1, 'CBE', cbeOut), sms(2, '127', teleIn)]);
      final snap = old.snapshot();
      old.close();
      File('${dir.path}/t.db').deleteSync();

      final r = openRepo()..restore(snap);
      expect(r.lastSmsId, 0);
      // The new phone has the same two messages under other ids, plus a newer one whose id
      // was used by a different message on the old phone.
      final res = r.importSms([sms(7, 'CBE', cbeOut, DateTime(2026, 12, 1, 11)), sms(8, '127', teleIn,
          DateTime(2026, 12, 1, 12)), sms(1, '127', airtime, DateTime(2026, 12, 2))]);
      expect((res.added, res.duplicates), (1, 2));
      expect(r.transactions().length, 3);
      r.close();
    });

    test('a user rule beats built-in hints and recategorises history', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut)]);
      final rent = r.categories().firstWhere((c) => c.name == 'Rent & home');
      r.addRule('almaz', rent.id);
      expect(r.recategorize('almaz', rent.id), 1);
      expect(r.transactions().single.categoryId, rent.id);
      r.importSms([sms(2, 'CBE', cbeOut.replaceAll('400.00', '500.00').replaceAll('ETB400.61', 'ETB500.61'))]);
      expect(r.transactions().every((t) => t.categoryId == rent.id), isTrue);
      r.close();
    });

    test('LIKE wildcards in a rule pattern are literal', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut)]);
      expect(r.recategorize('%', r.categories().first.id), 0);
      r.close();
    });
  });

  group('snapshot and restore', () {
    test('round trip keeps everything and drops local-only secrets', () {
      final a = openRepo();
      a.importSms([sms(1, 'CBE', cbeOut), sms(2, '127', teleIn)]);
      a.setBudget(a.categories().first.id, 3000);
      a.saveGoal(name: 'New phone', target: 20000, saved: 5000);
      a.setSetting('auto_backup_key', 'secret');
      a.setSetting('theme', 'dark');
      final snap = a.snapshot();
      expect(snap.toString().contains('secret'), isFalse);
      a.close();

      final b = Repository(openDatabase('${dir.path}/other.db', randomBytes(32)))..seedIfEmpty();
      b.addManual(direction: Direction.debit, amount: 1, at: DateTime(2026));
      b.restore(snap);
      expect(b.transactions().length, 2);
      expect(b.goals().single.name, 'New phone');
      expect(b.budgets().single.monthlyLimit, 3000);
      expect(b.getSetting('theme'), 'dark');
      expect(b.getSetting('auto_backup_key'), isNull);
      b.close();
    });

    test('a broken snapshot leaves the database untouched', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut)]);
      final bad = r.snapshot();
      (bad['tables'] as Map)['transactions'] = [
        {'id': 1, 'provider': 'cbe', 'direction': 'debit', 'kind': 'other', 'amount': [1, 2], 'occurred_at': 1},
      ];
      expect(() => r.restore(bad), throwsA(isA<FormatException>()));
      expect(r.transactions().single.counterparty, 'Almaz Tesfaye');
      r.close();
    });

    test('snapshots from a newer schema are refused', () {
      final r = openRepo();
      final snap = r.snapshot()..['schema'] = 99;
      expect(() => r.restore(snap), throwsA(isA<FormatException>()));
      r.close();
    });
  });

  test('erase all', () {
    final r = openRepo();
    r.importSms([sms(1, 'CBE', cbeOut)]);
    r.eraseAll();
    expect(r.transactions(), isEmpty);
    expect(r.categories(), isNotEmpty); // built-ins come back
    r.close();
  });

  group('schema 2', () {
    test('a version 1 database is upgraded in place', () {
      final r = openRepo();
      r.saveGoal(name: 'Phone', target: 100, saved: 10);
      r.db.execute('DROP TABLE recurring;');
      r.db.execute('ALTER TABLE goals DROP COLUMN kind;');
      r.db.execute('ALTER TABLE goals DROP COLUMN account_ids;');
      r.db.execute('DROP TABLE loans; DROP TABLE circles; ALTER TABLE budgets DROP COLUMN rollover;');
      r.db.execute('ALTER TABLE accounts DROP COLUMN in_total; ALTER TABLE accounts DROP COLUMN whose; ALTER TABLE transactions DROP COLUMN deleted_at; ALTER TABLE transactions DROP COLUMN splits; ALTER TABLE transactions DROP COLUMN review; ALTER TABLE transactions DROP COLUMN filed;');
      r.db.execute('PRAGMA user_version = 1;');
      r.close();
      final again = openRepo();
      expect(again.goals().single.kind, GoalKind.manual);
      expect(again.recurring(), isEmpty);
      expect(again.loans(), isEmpty);
      again.close();
    });

    test('balance goals and recurring items round trip, including older backups', () {
      final a = openRepo();
      a.saveGoal(name: 'Emergency', target: 7000, kind: GoalKind.balance, accountIds: [1, 3]);
      a.saveRecurring(name: 'Rent', amount: 17000, intervalDays: 30, anchor: DateTime(2026, 11, 29));
      a.saveRecurring(name: 'rent', amount: 17500, intervalDays: 30, anchor: DateTime(2026, 12, 29));
      a.saveRecurring(name: 'Gym', amount: 150, intervalDays: 7, anchor: DateTime(2026, 12, 3),
          status: RecurringStatus.dismissed);
      expect(a.recurring().length, 2, reason: 'detected items are unique by name');
      final g = a.goals().single;
      expect(g.kind, GoalKind.balance);
      expect(g.accountIds, [1, 3]);

      final snap = a.snapshot();
      final b = Repository(openDatabase('${dir.path}/b.db', randomBytes(32)))..seedIfEmpty();
      b.restore(snap);
      expect(b.recurring().map((x) => x.status), containsAll(RecurringStatus.values));
      expect(b.goals().single.accountIds, [1, 3]);

      // A schema-1 backup has no kind/account_ids columns and no recurring table.
      final old = a.snapshot();
      old['schema'] = 1;
      final tables = old['tables'] as Map<String, dynamic>;
      tables.remove('recurring');
      for (final row in tables['goals'] as List) {
        (row as Map).remove('kind');
        row.remove('account_ids');
      }
      b.restore(old);
      expect(b.goals().single.kind, GoalKind.manual);
      a.close();
      b.close();
    });
  });

  test('loans, groups and rollover budgets survive backup and restore', () {
    final r = openRepo();
    r.saveLoan(person: 'Kebede', side: LoanSide.lent, amount: 1000, repaid: 200, started: DateTime(2026, 11, 1),
        due: DateTime(2026, 12, 20), note: 'school fees');
    r.saveCircle(name: 'Office equb', kind: CircleKind.equb, amount: 500, intervalDays: 30,
        anchor: DateTime(2026, 10, 5), members: 12, myTurn: DateTime(2027, 3, 5), paid: 3);
    final food = r.categories().firstWhere((c) => !c.isIncome).id;
    r.setBudget(food, 2000, rollover: true);
    final snap = r.snapshot();
    r.eraseAll();
    expect(r.loans(), isEmpty);
    r.restore(snap);
    final l = r.loans().single;
    expect((l.person, l.left, l.note), ('Kebede', 800.0, 'school fees'));
    final c = r.circles().single;
    expect((c.name, c.members, c.paid, c.myTurn), ('Office equb', 12, 3, DateTime(2027, 3, 5)));
    expect(r.budgets().single.rollover, isTrue);
    r.close();
  });

  test('a schema 2 backup restores into schema 3', () {
    final r = openRepo();
    final snap = r.snapshot();
    final tables = snap['tables'] as Map<String, dynamic>;
    tables.remove('loans');
    tables.remove('circles');
    final food = r.categories().firstWhere((c) => !c.isIncome).id;
    tables['budgets'] = [
      {'id': 1, 'category_id': food, 'monthly_limit': 900.0},
    ];
    r.restore({...snap, 'schema': 2});
    expect(r.budgets().single.rollover, isFalse);
    expect(r.loans(), isEmpty);
    r.close();
  });

  test('a schema 2 database is upgraded in place', () {
    final key = Uint8List(32)..fillRange(0, 32, 7);
    var db = openDatabase('${dir.path}/t.db', key);
    db.execute('DROP TABLE loans; DROP TABLE circles; ALTER TABLE budgets DROP COLUMN rollover; ALTER TABLE accounts DROP COLUMN in_total; ALTER TABLE accounts DROP COLUMN whose; ALTER TABLE transactions DROP COLUMN deleted_at; ALTER TABLE transactions DROP COLUMN splits; ALTER TABLE transactions DROP COLUMN review; ALTER TABLE transactions DROP COLUMN filed; PRAGMA user_version = 2;');
    db.close();
    final r = Repository(openDatabase('${dir.path}/t.db', key));
    r.seedIfEmpty();
    r.saveLoan(person: 'Almaz', side: LoanSide.borrowed, amount: 300, started: DateTime(2026, 12, 1));
    expect(r.loans().single.side, LoanSide.borrowed);
    r.setBudget(r.categories().first.id, 100, rollover: true);
    expect(r.budgets().single.rollover, isTrue);
    r.close();
  });

  group('balances', () {
    const teleNoBal = 'Dear Abebe You have received ETB 100.00 from Sara Ali (2519****5678) on 04/11/2026 10:00:00. '
        'Your transaction number is DM33AB44CD.';
    double? bal(Repository r) => r.accounts().singleWhere((a) => a.providerId == 'telebirr').balance;

    test('the newest message wins even when messages arrive out of order', () {
      final r = openRepo();
      r.importSms([sms(3, '127', airtime), sms(2, '127', teleIn)]);
      expect(bal(r), 800);
      r.importSms([sms(1, '127', teleIn.replaceAll('DK11AB22CD', 'DK00').replaceAll('850.00', '700.00'))]);
      expect(bal(r), 800, reason: 'an older message must not overwrite a newer balance');
      r.close();
    });

    test('a message without a balance moves the last known one', () {
      final r = openRepo();
      r.importSms([sms(1, '127', airtime)]);
      expect(bal(r), 800);
      r.importSms([sms(2, '127', teleNoBal)]);
      expect(bal(r), 900);
      r.close();
    });
  });

  group('own transfers', () {
    final t0 = DateTime(2026, 12, 1, 10);
    final teleIn400 = teleIn.replaceAll('150.00', '400.00');
    test('an out and an in of the same amount on two accounts minutes apart are left out of totals', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut, t0), sms(2, '127', teleIn400, t0.add(const Duration(minutes: 2)))]);
      expect(r.transactions().every((t) => t.excluded), isTrue);
      r.close();
    });
    test('the same amounts hours apart stay counted', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut, t0), sms(2, '127', teleIn400, t0.add(const Duration(hours: 3)))]);
      expect(r.transactions().any((t) => t.excluded), isFalse);
      r.close();
    });
  });

  group('whose account', () {
    final t0 = DateTime(2026, 12, 1, 10);
    final teleIn400 = teleIn.replaceAll('150.00', '400.00');
    int tele(Repository r) => r.accounts().singleWhere((a) => a.providerId == 'telebirr').id;

    test('every account starts as the person\'s own', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut, t0)]);
      expect(r.accounts().single.whose, Whose.mine);
      expect(r.transactions().single.apart, isFalse);
      r.close();
    });

    test('a business account leaves net worth and the month\'s figures but keeps its history', () {
      final r = openRepo();
      r.importSms([sms(2, '127', teleIn, t0)]);
      final id = tele(r);
      expect(summarize(r.transactions(), t0).income, 150);
      r.updateAccount(id, whose: Whose.business);
      final a = r.accounts().single;
      expect(a.whose, Whose.business);
      expect(a.apart, isTrue);
      expect(a.inTotal, isFalse);
      final txs = r.transactions();
      expect(txs.single.apart, isTrue);
      expect(summarize(txs, t0).income, 0);
      // Back to joint: still out of every figure until the person switches it on, then in all of them.
      r.updateAccount(id, whose: Whose.joint);
      expect(r.accounts().single.apart, isTrue);
      expect(summarize(r.transactions(), t0).income, 0);
      r.updateAccount(id, inTotal: true);
      expect(r.accounts().single.apart, isFalse);
      expect(summarize(r.transactions(), t0).income, 150);
      r.close();
    });

    test('money between the person\'s account and a business\'s stays counted on their side', () {
      final r = openRepo();
      r.importSms([sms(1, 'CBE', cbeOut, t0), sms(2, '127', teleIn400, t0.add(const Duration(minutes: 2)))]);
      expect(r.transactions().every((t) => t.excluded), isTrue); // paired as an own transfer
      r.updateAccount(tele(r), whose: Whose.business);
      var txs = r.transactions();
      expect(txs.any((t) => t.excluded), isFalse);
      // The CBE side is money out of the person's pocket; the business side is out of their figures.
      expect(summarize(txs, t0).expense, greaterThanOrEqualTo(400));
      expect(summarize(txs, t0).income, 0);
      // Marked back as theirs: paired again.
      r.updateAccount(tele(r), whose: Whose.mine);
      txs = r.transactions();
      expect(txs.every((t) => t.excluded), isTrue);
      r.close();
    });

    test('a transfer that arrives after the account is marked someone else\'s is not paired', () {
      final r = openRepo();
      r.importSms([sms(2, '127', teleIn, t0)]);
      r.updateAccount(tele(r), whose: Whose.other);
      r.importSms([
        sms(3, 'CBE', cbeOut, t0.add(const Duration(days: 1))),
        sms(4, '127', teleIn400, t0.add(const Duration(days: 1, minutes: 1))),
      ]);
      expect(r.transactions().any((t) => t.excluded), isFalse);
      r.close();
    });

    test('the choice survives a backup and restore', () {
      final a = openRepo();
      a.importSms([sms(2, '127', teleIn, t0)]);
      a.updateAccount(tele(a), whose: Whose.other);
      final snap = a.snapshot();
      a.close();
      final b = Repository(openDatabase('${dir.path}/b.db', Uint8List(32)..fillRange(0, 32, 9)))..seedIfEmpty();
      b.restore(snap);
      expect(b.accounts().single.whose, Whose.other);
      b.close();
    });
  });
}
