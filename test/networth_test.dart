import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/categorize/categorizer.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

final t0 = DateTime(2026, 12, 1, 9);
RawSms sms(int id, String from, String body, [int minutes = 0]) =>
    RawSms(id: id, address: from, body: body, date: t0.add(Duration(hours: id, minutes: minutes)));

String cbe(String acct, String verb, String amount, String balance, {String ref = ''}) =>
    'Dear Abebe your Account $acct has been $verb with ETB $amount on 01/12/2026. '
    '${ref.isEmpty ? '' : 'Ref No $ref. '}Your Current Balance is ETB $balance. Thank you for Banking with CBE!';

const teleSent = 'Dear Abebe You have transferred ETB 260.00 to Selam Awoke (2519****9626) on 09/12/2026 08:07:05. '
    'Your transaction number is DJ90L0YWR6. The service fee is ETB 1.74 and 15% VAT on the service fee is ETB 0.26. '
    'Your current E-Money Account balance is ETB 6,338.90. To download your payment information please click this '
    'link: https://transactioninfo.ethiotelecom.et/receipt/DJ90L0YWR6. Thank you for using telebirr';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kise_nw'));
  tearDown(() => dir.deleteSync(recursive: true));
  Repository open() => Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 3)))..seedIfEmpty();
  double worth(Repository r) => r.accounts().fold(0.0, (t, a) => t + (a.balance ?? 0));
  String? cat(Repository r, Tx t) => r.categories().where((c) => c.id == t.categoryId).firstOrNull?.name;

  group('balance parsing', () {
    test('a loan or reward balance is never the account balance', () {
      final p = parseSms('127',
          'Dear Abebe You have received ETB 500.00 from Endekise loan. Your Endekise loan balance is ETB 500.00. '
          'Your current E-Money Account balance is ETB 1,350.00. Thank you for using telebirr')!;
      expect(p.balance, 1350);
      final only = parseSms('127', 'Dear Abebe You have repaid ETB 200.00 for your Endekise loan. '
          'Your outstanding loan balance is ETB 300.00. Thank you for using telebirr')!;
      expect(only.balance, isNull);
    });
  });

  group('net worth', () {
    test('one account masked two ways is counted once', () {
      final r = open();
      r.importSms([
        sms(1, 'CBE', cbe('1*****4449', 'debited', '100.00', '9,900.00')),
        sms(2, 'CBE', cbe('1*********49', 'credited', '600.00', '10,500.00')),
      ]);
      expect(r.accounts(), hasLength(1));
      expect(r.accounts().single.numberHint, '4449');
      expect(worth(r), 10500);
      r.close();
    });

    test('a message naming no account goes to the account whose balance it continues', () {
      final r = open();
      r.importSms([
        sms(1, 'CBE', cbe('1*****1111', 'credited', '1,000.00', '5,000.00')),
        sms(2, 'CBE', cbe('1*****2222', 'credited', '200.00', '800.00')),
        sms(3, 'CBE', 'Dear Abebe ETB 300.00 has been debited from your account on 01/12/2026. '
            'Your Current Balance is ETB 4,700.00. Thank you for Banking with CBE!'),
      ]);
      expect(r.accounts(), hasLength(2));
      final a1 = r.accounts().firstWhere((a) => a.numberHint == '1111');
      expect(a1.balance, 4700);
      expect(worth(r), 5500);
      r.close();
    });

    test('a late, older message without a balance does not move today\'s balance', () {
      final r = open();
      r.importSms([sms(5, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'))]);
      r.importSms([
        sms(2, 'CBE', 'Dear Abebe your Account 1*****4449 has been debited with ETB 50.00 on 01/12/2026. '
            'Thank you for Banking with CBE!'),
      ]);
      expect(worth(r), 1000);
      r.close();
    });

    test('a corrected balance holds, and later messages carry on from it', () {
      final r = open();
      r.importSms([sms(1, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'))]);
      final id = r.accounts().single.id;
      r.updateAccount(id, balance: 2500);
      expect(worth(r), 2500);
      r.reconcile();
      expect(worth(r), 2500, reason: 'restarting the app keeps the typed balance');
      r.close();
    });

    test('earlier duplicate accounts are merged and balances rebuilt on start', () {
      final r = open();
      r.importSms([sms(1, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'))]);
      // What an older build left behind: a second copy of the account with a stale balance.
      r.db.execute("INSERT INTO accounts(provider, label, number_hint, balance, balance_at) VALUES ('cbe', 'CBE', '', 700, 1)");
      r.db.execute("INSERT INTO accounts(provider, label, number_hint, balance, balance_at) VALUES ('cbe', 'CBE ••49', '49', 900, 2)");
      expect(worth(r), 2600);
      r.reconcile();
      expect(r.accounts(), hasLength(1));
      expect(worth(r), 1000);
      r.close();
    });
  });

  group('categories', () {
    test('the telebirr receipt link does not make a transfer "Airtime & internet"', () {
      final r = open();
      r.importSms([sms(1, '127', teleSent)]);
      expect(cat(r, r.transactions().single), 'Transfers out');
      r.close();
    });

    test('words in the other party\'s name win over words in the message', () {
      final r = open();
      final cz = Categorizer(rules: const [], categories: r.categories());
      final id = cz.categorize(
          counterparty: 'Shoa Supermarket',
          text: 'You have paid ETB 840.00 to Shoa Supermarket. Buy airtime and packages with telebirr!',
          direction: Direction.debit,
          kind: TxKind.payment);
      expect(r.categories().firstWhere((c) => c.id == id).name, 'Food & groceries');
      r.close();
    });

    test('categories Kise chose are re-filed; ones the person picked are kept', () {
      final r = open();
      r.importSms([sms(1, '127', teleSent), sms(2, '127', teleSent.replaceAll('DJ90L0YWR6', 'DJ90L0YWR7'))]);
      final cats = {for (final c in r.categories()) c.name: c.id};
      final txs = r.transactions();
      // As build 28 saved them: both "Airtime & internet"; the person then moved one to Family & gifts.
      r.db.execute('UPDATE transactions SET category_id = ?', [cats['Airtime & internet']]);
      r.db.execute('UPDATE transactions SET category_id = ? WHERE id = ?', [cats['Family & gifts'], txs.first.id]);
      r.deleteSetting('categories_v2');
      r.reconcile();
      final after = {for (final t in r.transactions()) t.id: cat(r, t)};
      expect(after[txs.first.id], 'Family & gifts');
      expect(after[txs.last.id], 'Family & gifts', reason: 'filed like the person filed Selam Awoke before');
      r.close();
    });
  });

  group('any bank', () {
    tearDown(() => setCustomSenders(const []));
    test('a sender the person marks as their bank is read, even one Kise has never seen', () {
      setCustomSenders([('KebeleBank', 'custom:Kebele Bank'), ('8899', 'amhara')]);
      expect(providerForSender('Kebele Bank')!.name, 'Kebele Bank');
      expect(providerForSender('8899')!.id, 'amhara');
      expect(allSenderAliases(), contains('kebelebank'));
      final r = open();
      r.importSms([sms(1, 'KebeleBank', cbe('1*****7777', 'credited', '2,000.00', '12,000.00'))]);
      expect(r.accounts().single.providerId, 'custom:Kebele Bank');
      expect(r.accounts().single.balance, 12000);
      r.close();
    });
    test('newly listed banks are recognised by their sender names', () {
      expect(providerForSender('AnbesaBank')!.id, 'anbesa');
      expect(providerForSender('GOH BANK')!.id, 'gohbetoch');
      expect(providerForSender('889')!.id, 'cbe');
      expect(providerForSender('0911223344'), isNull);
    });
  });

  group('net worth switch', () {
    test('an account left out of net worth keeps its balance but is not summed', () {
      final r = open();
      r.importSms([sms(1, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'))]);
      final id = r.accounts().single.id;
      r.updateAccount(id, inTotal: false);
      final a = r.accounts().single;
      expect(a.inTotal, isFalse);
      expect(a.balance, 1000);
      r.close();
    });
  });

  group('detailed categories', () {
    test('fuel goes to Car & fuel and a church gift to Charity & faith', () {
      final r = open();
      r.importSms([
        sms(1, '127', 'Dear Abebe You have paid ETB 1,500.00 to TotalEnergies Bole on 10/12/2026 08:00:00. '
            'Your transaction number is DQ11FUEL01. Your current E-Money Account balance is ETB 900.00.'),
        sms(2, '127', 'Dear Abebe You have transferred ETB 200.00 to Kidist Mariam Church (2519****1111) on '
            '10/12/2026 09:00:00. Your transaction number is DQ11CHUR02. Your current E-Money Account balance is ETB 700.00.'),
      ]);
      final byRef = {for (final t in r.transactions()) t.reference: cat(r, t)};
      expect(byRef['DQ11FUEL01'], 'Car & fuel');
      expect(byRef['DQ11CHUR02'], 'Charity & faith');
      r.close();
    });
  });
}
