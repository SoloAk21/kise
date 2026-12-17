import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/analytics.dart';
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

  group('real phone formats', () {
    test('Awash alerts with a PIN safety footer are still read', () {
      final p = parseSms('Awash Bank', 'Dear Customer, ETB 12,000 has been credited to your account from Abel Tesfaye on : 2026-12-10 10:00:00  with Txn ID: 123456789012345 . Your available balance is now ETB 15,250.75. Receipt  Link: https://awashpay.awashbank.com:8080/-ABC. Contact center  8980.\n\nAlert: Awash Bank will never ask for your PIN, password, or OTP. Do not share your confidential information with anyone.')!;
      expect(p.direction, Direction.credit);
      expect(p.amount, 12000);
      expect(p.balance, 15250.75);
    });
    test('Awash sent and Telebirr transfer are debits', () {
      final a = parseSms('Awash Bank', 'Dear Customer, You have sent ETB 5,000 To (01320123456700) - Abel Tesfaye by Transaction ID: 123456789012345 charge- 2.00 VAT- 0.30 EDRRF 0.50 ETB Date 2026-12-10 10:00:00 . Your Available Balance is 10,250.75. Download the receipt by link https://awashpay.awashbank.com:8080/-ABC.\n\nAlert: Awash Bank will never ask for your PIN, password, or OTP.')!;
      expect(a.direction, Direction.debit);
      expect(a.amount, 5000);
      expect(a.balance, 10250.75);
      final t = parseSms('Awash Bank', 'Dear Customer; Telebirr Transfer of 500.00 ETB to Abel Tesfaye  - 251911223344 from 013201234567001/BANK,  Reason- Pay, Charge 1.00 VAT: 0.15 EDRRF 0.50 ETB. Your Balance is  ETB 750.25 . Receipt Link: https://awashpay.awashbank.com:8080/-XYZ.')!;
      expect(t.direction, Direction.debit);
      expect(t.amount, 500);
      expect(t.balance, 750.25);
    });
    test('Tsedey transfer (spelled Transfered) is a debit with its balance', () {
      final p = parseSms('Tsedey Bank', 'Dear ABEL TESFAYE, You have successfully Transfered 20000 ETB from 10001***00001 to ABEL TESFAYE KEBEDE account no 1******5 of  via USSD on  with Reference No: IPSO2612100001. Service fee(including 15% VAT) is 11.50. Your balance is 520.1234 ETB. Thank you for banking with Tsedey!')!;
      expect(p.direction, Direction.debit);
      expect(p.amount, 20000);
      expect(p.balance, closeTo(520.12, 0.01));
    });
    test('a CBE Fast Loan payout is money in, its repayment money out', () {
      final d = parseSms('CBE', 'Congratulations, Dear Abel Tesfaye. Your loan of ETB 3000.00 for 30 days has been disbursed successfully. Please repay ETB 3030.00 by 10 Jan, 2027. CBE Fast Loan.')!;
      expect(d.direction, Direction.credit);
      expect(d.amount, 3000);
      final r = parseSms('CBE', 'Dear Abel Tesfaye, ETB 3030.00 is paid on 09 Jan, 2027 for Loan Id 123456. CBE Fast Loan.')!;
      expect(r.direction, Direction.debit);
      expect(r.amount, 3030);
    });
    test('betting and shop brands are not read as the bank', () {
      expect(providerForSender('ZemenGEBEYA'), isNull);
      expect(providerForSender('Zemen Bank')!.id, 'zemen');
      expect(providerForSender('VisionFund')!.id, 'visionfund');
    });
  });

  group('real phone duplicates', () {
    const tg = ' For any complaint or enquiry, please call 8980. Subscribe to our official Telegram channel: https://t.me/awash_bank_official for more information.Please give us your feedback using the following link.https://shorturl.at/WISQB Awash Bank.';
    String cr(String amt, String bal) => 'Dear Customer, your Account 01320xxxxxx9800 has been Credited with ETB $amt. Your balance now is ETB $bal.$tg';
    test('a shared Telegram link is not a reference, so later alerts are not dropped', () {
      final r = open();
      r.importSms([sms(1, 'Awash Bank', cr('1,000.00', '1,000.00')), sms(2, 'Awash Bank', cr('500.00', '1,500.00'))]);
      expect(r.transactions(), hasLength(2));
      expect(r.accounts().single.balance, 1500);
      r.close();
    });
    test('the same alert sent twice minutes apart counts once', () {
      final r = open();
      r.importSms([sms(1, 'Awash Bank', cr('1,000.00', '1,000.00')), RawSms(id: 2, address: 'Awash Bank', body: cr('1,000.00', '1,000.00'), date: t0.add(const Duration(hours: 1, minutes: 10)))]);
      expect(r.transactions(), hasLength(1));
      r.close();
    });
    test('a message without an account number goes to the account whose balance it continues, despite unstated fees', () {
      final r = open();
      r.importSms([
        sms(1, 'Awash Bank', 'Dear Customer, your Account 01320xxxxxx9800 has been Credited with ETB 700,000.00. Your balance now is ETB 795,144.56.$tg'),
        sms(2, 'Awash Bank', 'Dear Customer, your Account 01320xxxxxx9801 has been Credited with ETB 10,000.00. Your balance now is ETB 15,504.88.$tg'),
        sms(3, 'Awash Bank', 'Dear Customer; Telebirr Transfer of 5,000.00 ETB to Abel Tesfaye  - 251911223344 from 01320/BANK,  Reason- Pay, Charge 5.00 . Your Balance is  ETB 10,498.88 . Receipt Link: https://awashpay.awashbank.com:8080/-7KQ1ABC2D.'),
      ]);
      final byHint = {for (final a in r.accounts()) a.numberHint.substring(a.numberHint.length - 4): a.balance};
      expect(byHint['9800'], 795144.56);
      expect(byHint['9801'], 10498.88);
      r.close();
    });
  });

  group('trash', () {
    test('a deleted transaction leaves the balance, comes back on restore, and is never re-imported', () {
      final r = open();
      final m1 = sms(1, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'));
      final m2 = RawSms(id: 2, address: 'Telebirr', body: 'Dear Abebe You have received ETB 50.00 from Sara Ali (2519****5678) on 04/11/2026 10:00:00. Your transaction number is DM33AB44CD.', date: t0.add(const Duration(hours: 3)));
      r.importSms([m1, m2]);
      final tele = r.transactions().firstWhere((t) => t.providerId == 'telebirr');
      r.deleteTx(tele.id);
      expect(r.transactions().where((t) => t.providerId == 'telebirr'), isEmpty);
      expect(r.trash(), hasLength(1));
      r.importSms([m1, m2]); // A rescan must not bring it back.
      expect(r.transactions().where((t) => t.providerId == 'telebirr'), isEmpty);
      r.restoreTx(tele.id);
      expect(r.transactions().where((t) => t.providerId == 'telebirr'), hasLength(1));
      r.deleteTx(tele.id);
      r.emptyTrash();
      expect(r.trash(), isEmpty);
      r.importSms([m2]);
      expect(r.transactions().where((t) => t.providerId == 'telebirr'), isEmpty);
      r.close();
    });
  });

  test('a bank the person stopped reading is skipped', () {
    final r = open();
    r.setSetting('muted_providers', 'cbe');
    r.importSms([sms(1, 'CBE', cbe('1*****4449', 'credited', '100.00', '1,000.00'))]);
    expect(r.transactions(), isEmpty);
    r.close();
  });

  test('a payment split across categories counts in each', () {
    final r = open();
    r.importSms([sms(1, 'CBE', cbe('1*****4449', 'debited', '1,000.00', '5,000.00'))]);
    final t = r.transactions().single;
    final cats = r.categories();
    final food = cats.firstWhere((c) => c.name == 'Food & groceries').id;
    final home = cats.firstWhere((c) => c.name == 'Rent & home').id;
    r.updateTx(t.copyWith(categoryId: food, splits: [(home, 400.0)]));
    final back = r.transactions().single;
    expect(back.splits, [(home, 400.0)]);
    final spend = {for (final e in spendByCategory(r.transactions(), back.occurredAt)) e.key: e.value};
    expect(spend[home], 400);
    expect(spend[food], closeTo(600 + back.fee + back.vat, 0.001));
    r.close();
  });
}
