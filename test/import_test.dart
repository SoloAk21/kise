import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/csv/csv_export.dart';
import 'package:kise/core/csv/statement_import.dart';
import 'package:kise/core/csv/xlsx_export.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

final t0 = DateTime(2026, 12, 1, 9);
RawSms sms(int id, String from, String body) => RawSms(
  id: id,
  address: from,
  body: body,
  date: t0.add(Duration(hours: id)),
);

const teleSent =
    'Dear Abebe You have transferred ETB 260.00 to Selam Awoke (2519****9626) on 09/12/2026 08:07:05. '
    'Your transaction number is DJ90L0YWR6. The service fee is ETB 1.74 and 15% VAT on the service fee is ETB 0.26. '
    'Your current E-Money Account balance is ETB 6,338.90. To download your payment information please click this '
    'link: https://transactioninfo.ethiotelecom.et/receipt/DJ90L0YWR6. Thank you for using telebirr';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kise_imp'));
  tearDown(() => dir.deleteSync(recursive: true));
  Repository open() => Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 5)))..seedIfEmpty();

  group('message classes and confidence', () {
    test('failed payments, codes and adverts are told apart', () {
      expect(classifySms('telebirr', teleSent), SmsClass.transaction);
      expect(
        classifySms('cbe', 'Your transfer of ETB 500.00 to Selam failed due to insufficient balance.'),
        SmsClass.failed,
      );
      expect(classifySms('cbe', 'Your OTP for CBE Birr is 123456. Do not share it.'), SmsClass.security);
      expect(
        classifySms('telebirr', 'Send money with telebirr and win ETB 10,000 in our holiday campaign!'),
        SmsClass.promo,
      );
      expect(classifySms('telebirr', 'ውድ ደንበኛ ክፍያዎ አልተሳካም። ETB 200.00'), SmsClass.failed);
    });

    test('a full alert is sure, a bare one is shown for checking', () {
      expect(parseSms('127', teleSent)!.confidence, Confidence.high);
      final bare = parseSms('CBE', 'ETB 300.00 Dr on your account 01/12/2026')!;
      expect(bare.confidence, Confidence.medium);
    });

    test('adverts and failed payments never reach the unread list', () {
      final r = open();
      r.importSms([
        sms(1, '127', 'Send money with telebirr and win ETB 10,000 in our holiday campaign!'),
        sms(2, 'CBE', 'Your transfer of ETB 500.00 to Selam failed due to insufficient balance.'),
      ]);
      expect(r.unparsed(), isEmpty);
      expect(r.transactions(), isEmpty);
      r.close();
    });

    test('an unsure transaction waits for a look, and a correction clears it', () {
      final r = open();
      r.importSms([sms(1, 'CBE', 'ETB 300.00 Dr on your account 01/12/2026')]);
      final t = r.transactions().single;
      expect(t.needsReview, isTrue);
      r.correctTx(t.id, amount: 350, direction: Direction.debit);
      final back = r.transactions().single;
      expect(back.needsReview, isFalse);
      expect(back.amount, 350);
      r.importSms([sms(2, 'CBE', 'ETB 50.00 Dr on your account 02/12/2026')]);
      final second = r.transactions().firstWhere((x) => x.amount == 50);
      r.markReviewed(second.id);
      expect(r.transactions().where((x) => x.needsReview), isEmpty);
      r.close();
    });
  });

  group('receipts, dates and shared text', () {
    test('the receipt link is kept, shared links are not', () {
      expect(receiptUrl(teleSent), 'https://transactioninfo.ethiotelecom.et/receipt/DJ90L0YWR6');
      expect(receiptUrl('Credited ETB 5. Join us https://t.me/awash_bank_official 2026'), isNull);
      expect(
        receiptUrl('See https://apps.cbe.com.et:100/?id=FT26341ABCDE12345678.'),
        'https://apps.cbe.com.et:100/?id=FT26341ABCDE12345678',
      );
    });

    test('dates in the usual bank formats', () {
      expect(textDate('on 09/12/2026 08:07:05.'), DateTime(2026, 12, 9, 8, 7, 5));
      expect(textDate('2026-12-16 21:45'), DateTime(2026, 12, 16, 21, 45));
      expect(textDate('16-Dec-2026'), DateTime(2026, 12, 16));
      expect(textDate('Dec 16, 2026 at 9:45 PM'), DateTime(2026, 12, 16, 21, 45));
      expect(textDate('16.12.2026'), DateTime(2026, 12, 16));
      expect(textDate('31/02/2026'), isNull);
      expect(textDate('ETB 1,250.00'), isNull);
    });

    test('the provider is found from the text', () {
      expect(detectProvider(teleSent), 'telebirr');
      expect(detectProvider('Commercial Bank of Ethiopia receipt FT123'), 'cbe');
      expect(detectProvider('CBE Birr: you paid ETB 20'), 'cbebirr');
      expect(detectProvider('paid 20 birr'), 'cash');
    });

    test('shared text that its SMS already brought in is not added twice', () {
      final r = open();
      r.importSms([sms(1, '127', teleSent)]);
      final p = parseBody(detectProvider(teleSent), teleSent)!;
      expect(r.importText(teleSent, p, DateTime(2026, 12, 9, 8, 7)), isFalse);
      expect(r.transactions(), hasLength(1));
      final other = teleSent.replaceAll('DJ90L0YWR6', 'DJ90L0ZZZ1').replaceAll('260.00', '90.00');
      expect(r.importText(other, parseBody('telebirr', other)!, DateTime(2026, 12, 9, 9)), isTrue);
      expect(r.transactions(), hasLength(2));
      r.close();
    });
  });

  group('statement import', () {
    test('CSV with debit and credit columns, quotes and semicolons', () {
      final rows = rowsFromTable(
        parseDelimited(
          'Bank statement\n'
          'Date;Description;Debit;Credit;Balance\n'
          '01/12/2026;"Transfer to Selam; rent";1,500.00;;3,500.00\n'
          '02/12/2026;Salary;;20,000.00;23,500.00\n',
        ),
      );
      expect(rows, hasLength(2));
      expect(rows[0].direction, Direction.debit);
      expect(rows[0].amount, 1500);
      expect(rows[0].details, 'Transfer to Selam; rent');
      expect(rows[1].direction, Direction.credit);
      expect(rows[1].balance, 23500);
    });

    test('signed amounts and a Dr/Cr column', () {
      final rows = rowsFromTable(
        parseDelimited(
          'Txn Date\tNarrative\tAmount\tDr/Cr\n'
          '2026-12-01\tATM\t500.00\tDR\n2026-12-02\tRefund\t(20.00)\t\n2026-12-03\tDeposit\t100\tCR\n',
        ),
      );
      expect(rows.map((r) => r.direction), [Direction.debit, Direction.debit, Direction.credit]);
      expect(rows.map((r) => r.amount), [500, 20, 100]);
    });

    test("Kise's own CSV and Excel exports read back", () {
      final txs = [
        Tx(
          id: 1,
          accountId: 1,
          providerId: 'cbe',
          direction: Direction.debit,
          kind: TxKind.payment,
          amount: 120,
          fee: 2,
          occurredAt: DateTime(2026, 12, 5, 10, 30),
          counterparty: 'Shoa',
          reference: 'FT1234567890',
        ),
        Tx(
          id: 2,
          accountId: 1,
          providerId: 'cbe',
          direction: Direction.credit,
          kind: TxKind.transfer,
          amount: 900,
          occurredAt: DateTime(2026, 12, 6, 8),
          counterparty: 'Meron',
        ),
      ];
      final csv = rowsFromTable(
        parseDelimited(transactionsToCsv(txs, categoryName: (_) => '', providerName: (p) => p)),
      );
      expect(csv.map((r) => (r.direction, r.amount)), [(Direction.debit, 120.0), (Direction.credit, 900.0)]);
      expect(csv.first.at, DateTime(2026, 12, 5, 10, 30));
      expect(csv.first.reference, 'FT1234567890');

      final xlsx = rowsFromTable(
        parseXlsx(
          transactionsToXlsx(
            txs,
            categoryName: (_) => '',
            accountName: (_) => 'CBE',
            header: const [
              'Date',
              'Account',
              'In',
              'Out',
              'Fees',
              'Balance',
              'Details',
              'Category',
              'Reference',
              'Note',
            ],
          ),
        ),
      );
      expect(xlsx.map((r) => (r.direction, r.amount)), [(Direction.debit, 120.0), (Direction.credit, 900.0)]);
      expect(xlsx.first.at, DateTime(2026, 12, 5, 10, 30));
    });

    test('PDF lines: direction from the balance, newest first, opening balance, wrapped details', () {
      final rows = rowsFromLines([
        'Commercial Bank of Ethiopia  Account statement',
        'Date Particulars Reference Debit Credit Balance',
        '03/12/2026 Salary December FT26337AB12CD 20,000.00 24,000.00',
        '02/12/2026 Transfer to Selam Awoke FT26336XY98ZZ 1,000.00 4,000.00',
        '   for rent',
        '01/12/2026 Opening balance 5,000.00',
      ]);
      expect(rows, hasLength(2));
      final byDay = {for (final r in rows) r.at.day: r};
      expect(byDay[3]!.direction, Direction.credit);
      expect(byDay[3]!.amount, 20000);
      expect(byDay[2]!.direction, Direction.debit);
      expect(byDay[2]!.reference, 'FT26336XY98ZZ');
      expect(byDay[2]!.details, contains('for rent'));
    });

    test('rows its SMS already brought in are skipped, the rest are added', () {
      final r = open();
      r.importSms([
        sms(
          1,
          'CBE',
          'Dear Abebe your Account 1*****4449 has been debited with ETB 1,000.00 on 01/12/2026. '
              'Your Current Balance is ETB 4,000.00. Thank you for Banking with CBE!',
        ),
      ]);
      final acct = r.accounts().single.id;
      final rows = [
        StatementRow(at: DateTime(2026, 12, 1), amount: 1000, direction: Direction.debit, details: 'Transfer'),
        StatementRow(at: DateTime(2026, 11, 28), amount: 250, direction: Direction.debit, details: 'Shoa supermarket'),
      ];
      expect(r.statementDuplicates(rows, acct), {0});
      expect(r.importStatement(rows, acct), 1);
      expect(r.transactions(), hasLength(2));
      expect(r.importStatement(rows, acct), 0); // Importing the same file again adds nothing.
      r.close();
    });
  });

  test('PDF lines with one figure use its sign or Dr/Cr', () {
    final rows = rowsFromLines([
      '10/12/2026 POS purchase Shoa -640.50',
      '11/12/2026 Salary December Cr 25,000.00',
      '12/12/2026 Something 300.00',
    ]);
    expect(rows.map((r) => (r.direction, r.amount, r.balance)).toList(), [
      (Direction.debit, 640.5, null),
      (Direction.credit, 25000.0, null),
    ]);
  });

  group('telebirr credit lines', () {
    const repaid =
        'Dear Abebe have successfully paid a credit amount of  ETB 72.31 on 2026-12-08 09:51:48. '
        'Your current outstanding credit amount ETB 0.00  Thank you for using telebirr Ethio telecom';
    const used =
        'Dear Abebe transaction is successfully completed using Endekise. You have used ETB 449.29 credit '
        'amount on this transaction. The service fee is ETB 11.23 and the daily fee will be 3.15 depending on your '
        'credit limit. Your outstanding amount is ETB 460.52 with due date of 2027-01-07 00:00:00. Your Contract '
        'number is 38202602. Thank you for using telebirr';
    const lent =
        'Dear Abebe, Your credit request with AB12CD34 contract number is successful. The credit amount is '
        'ETB 1,000.00 and facilitation fee ETB 20.00 with due date 20/12/2026. Your current available credit limit '
        'ETB1,440.89. Thank you for using telebirr';
    const paidOff =
        'Dear Abebe, Your outstanding credit amount has been paid successfully.  The paid amount is ETB '
        '4,556.00, your monthly outstanding amount is ETB 0.00. Thank you for using telebirr';

    test('repaying is money out, borrowing is money in, spending on credit moves no wallet money', () {
      final r1 = parseSms('127', repaid)!;
      expect((r1.direction, r1.kind, r1.amount), (Direction.debit, TxKind.loan, 72.31));
      final r2 = parseSms('127', paidOff)!;
      expect((r2.direction, r2.kind, r2.amount), (Direction.debit, TxKind.loan, 4556.0));
      final r3 = parseSms('127', lent)!;
      expect((r3.direction, r3.kind, r3.amount, r3.fee), (Direction.credit, TxKind.loan, 1000.0, 20.0));
      expect(r3.confidence, Confidence.high);
      expect(parseSms('127', used), isNull);
      expect(classifySms('telebirr', used), SmsClass.notice);
      expect(
        parseSms('127', 'Dear Abebe have received ETB 100.00 airtime from telebirr agent 12345 on 12/11/2026.'),
        isNull,
      );
    });

    test('an update fills in names and categories older versions left blank', () {
      final r = open();
      const siinqee =
          'Dear Solomon, Your outstanding credit amount has been paid successfully. The paid amount is ETB '
          '1,052.00, your monthly outstanding amount is ETB 0.00 Thank you for using telebirr Ethio telecom in '
          'partnership with Siinqee Bank';
      const received =
          'Dear Solomon You have received ETB 500.00 from Biniam Daniel(2519****2966) on 17/12/2026 '
          '09:39:29. Your transaction number is DLH6OFVHWM. Your current E-Money Account balance is ETB 4,027.69.';
      r.importSms([sms(1, '127', siinqee), sms(2, '127', received)]);
      r.db.execute('UPDATE transactions SET category_id = NULL, counterparty = NULL');
      r.setSetting('parser_version', '33');
      r.reconcile();
      final names = {for (final c in r.categories()) c.id: c.name};
      final got = {for (final t in r.transactions()) t.amount: (t.counterparty, names[t.categoryId])};
      expect(got[1052.0], ('Siinqee Bank', 'Loan repayment'));
      expect(got[500.0], ('Biniam Daniel', 'Money received'));
      r.close();
    });

    test('a telebirr loan and its wallet credit are one loan, not income, and counted once', () {
      const loan =
          'Dear Abebe, Your credit request with DF91Q6100X contract number is successful. The credit amount is '
          'ETB 1,500.00 and facilitation fee ETB 45.00 with due date 09/07/2026. Thank you for using telebirr '
          'Ethio telecom in partnership with Dashen Bank';
      const credited =
          'Dear Abebe Your telebirr account has been credited with ETB 1,500.00. Your current telebirr E-Money '
          'Account balance is ETB 1,861.09. Thank you for using telebirr Ethio telecom';
      for (final order in [
        [
          RawSms(id: 1, address: '127', body: credited, date: t0),
          RawSms(id: 2, address: '127', body: loan, date: t0.add(const Duration(seconds: 20))),
        ],
        [
          RawSms(id: 1, address: '127', body: loan, date: t0),
          RawSms(id: 2, address: '127', body: credited, date: t0.add(const Duration(seconds: 9))),
        ],
      ]) {
        final r = open();
        r.importSms(order);
        final txs = r.transactions();
        expect(txs, hasLength(1));
        expect((txs.single.kind, txs.single.excluded, txs.single.counterparty), (TxKind.loan, true, 'Dashen Bank'));
        expect(r.accounts().single.balance, 1861.09);
        // The next update reads every stored message again: the folded loan must stay a loan.
        r.setSetting('parser_version', '1');
        r.reconcile();
        final again = r.transactions();
        expect(again, hasLength(1));
        expect((again.single.kind, again.single.excluded, again.single.counterparty), (
          TxKind.loan,
          true,
          'Dashen Bank',
        ));
        final names = {for (final c in r.categories()) c.id: c.name};
        expect(names[again.single.categoryId], 'Loan received');
        expect(r.accounts().single.balance, 1861.09);
        r.close();
      }
    });

    test('CBE Fast Loan: the loan notice and the account message are one loan, both ways', () {
      const lent =
          'Congratulations, Dear Abebe Kebede. Your loan of ETB 5000.00 for 30 days has been disbursed successfully. '
          'Please repay ETB 5300.00 by 12 Jan, 2027.\nCBE Fast Loan.';
      const credited =
          'Dear Abebe Kebede your loan of ETB 4,950.00 has been disbursed to your account 1********1234. Disaster '
          'Response Fee(1%) of ETB 50.00 from total Loan Amount ETB 5,000.00. Your current balance is ETB 5,300.00. '
          'Thanks for Banking with CBE.';
      const debited =
          'Dear Abebe Kebede A debit transaction of ETB 5,300.00 has occurred on your account 1********1234. Service '
          'charge of ETB 0.00 and VAT(15%) of ETB 0.00 and Disaster Recovery(5%) of 0.00 with total of ETB 5,300.00. '
          'Your current balance is ETB 20,100.00. Thanks for Banking with CBE.';
      const repaid = 'Dear Abebe Kebede, ETB 5300.00 is paid on 12 Jan, 2027 for Loan Id 123456.\nCBE Fast Loan.';
      final r = open();
      r.importSms([
        RawSms(id: 1, address: 'CBE', body: credited, date: t0),
        RawSms(id: 2, address: 'CBE', body: lent, date: t0.add(const Duration(seconds: 18))),
        RawSms(id: 3, address: 'CBE', body: debited, date: t0.add(const Duration(days: 30))),
        RawSms(id: 4, address: 'CBE', body: repaid, date: t0.add(const Duration(days: 30, seconds: 3))),
      ]);
      final txs = r.transactions();
      expect(txs, hasLength(2));
      expect(txs.every((t) => t.kind == TxKind.loan && t.excluded), isTrue);
      expect(r.accounts().single.balance, 20100.0);
      r.setSetting('parser_version', '1');
      r.reconcile();
      expect(r.transactions().every((t) => t.kind == TxKind.loan && t.excluded), isTrue);
      expect(r.accounts().single.balance, 20100.0);
      r.close();
    });

    test('a payment an older version read as a loan ("Prepaid") is counted again after the update', () {
      const prepaid =
          'Dear Abebe\nYou have paid ETB 85.00 for Postpaid to Prepaid on 10/11/2026 09:15:00. Your transaction number '
          'is  DKA11BCD22. Your current balance is ETB 312.40.\nThank you for using telebirr\nEthio telecom';
      final r = open();
      r.importSms([sms(1, '127', prepaid)]);
      r.db.execute("UPDATE transactions SET kind = 'loan', is_excluded = 1");
      r.setSetting('parser_version', '1');
      r.reconcile();
      final t = r.transactions().single;
      expect((t.kind == TxKind.loan, t.excluded), (false, false));
      r.close();
    });

    test('greetings and notices older versions put up for checking are cleared', () {
      final r = open();
      r.db.execute(
        'INSERT INTO unparsed(sms_id, provider, body, received_at) VALUES (5, ?, ?, 1)',
        ['telebirr', 'ውድ ደንበኛችን የቴሌብር አካውንትዎን ከፋይዳ ቁጥርዎ ጋር ያስተሳስሩ! ባለ16 አሀዝ ቁጥርዎን ያስገቡ። ኢትዮ ቴሌኮም'],
      );
      r.importSms(const []);
      expect(r.unparsed(), isEmpty);
      r.close();
    });

    test('an update removes adverts older versions counted as money', () {
      final r = open();
      const advert =
          'Congratulations! You have received a loan offer of ETB 5,000.00. Dial *127# to accept. Ethio '
          'telecom in partnership with Siinqee Bank';
      r.importSms([sms(1, '127', teleSent)]);
      // As an older version stored it: an advert read as a loan received.
      r.db.execute(
        'INSERT INTO transactions(sms_id, provider, direction, kind, amount, occurred_at, raw) '
        "VALUES (99, 'telebirr', 'credit', 'loan', 5000, 1, ?)",
        [advert],
      );
      r.setSetting('parser_version', '35');
      r.reconcile();
      expect(r.transactions().map((t) => t.amount), [260.0]);
      r.close();
    });

    test('an update fixes names older versions cut short, and keeps names the person typed', () {
      final r = open();
      r.importSms([
        sms(
          1,
          '127',
          'ውድ ደንበኛችን ለ ከበደ ግርማ(2519****8272) 270.00 ብር ልከዋል። የግብይት ቁጥርዎ DGV4DZFPQA ነው። ቀሪ ሂሳብዎ 4,840.00 ብር ነው።',
        ),
        sms(
          2,
          'CBE',
          'Dear Kidist your Account 1*******4669 has been debited with ETB 1,839.00 at FRESH CORNER CMC (POS) '
              'on 04/12/2026. Your Current Balance is ETB 27439.00.',
        ),
        sms(3, '127', teleSent),
      ]);
      r.db.execute("UPDATE transactions SET counterparty = 'በደ ግርማ' WHERE amount = 270");
      r.db.execute("UPDATE transactions SET counterparty = 'Fresh Corner Cmc' WHERE amount = 1839");
      r.db.execute("UPDATE transactions SET counterparty = 'My sister' WHERE amount = 260");
      r.setSetting('parser_version', '34');
      r.reconcile();
      final got = {for (final t in r.transactions()) t.amount: t.counterparty};
      expect(got, {270.0: 'ከበደ ግርማ', 1839.0: 'Fresh Corner CMC', 260.0: 'My sister'});
      r.close();
    });

    test('rows stored the old way are corrected after the update', () {
      final r = open();
      r.importSms([sms(1, '127', repaid), sms(2, '127', used)]);
      // As an older parser stored them: the repayment as money in, the credit spending as a row.
      r.db.execute("UPDATE transactions SET direction = 'credit', kind = 'other' WHERE amount = 72.31");
      r.db.execute(
        'INSERT INTO transactions(account_id, sms_id, provider, direction, kind, amount, occurred_at, raw) '
        "SELECT account_id, 2, 'telebirr', 'credit', 'other', 449.29, occurred_at, ? FROM transactions LIMIT 1",
        [used],
      );
      r.setSetting('parser_version', '31');
      r.reconcile();
      final txs = r.transactions();
      expect(txs, hasLength(1));
      expect((txs.single.direction, txs.single.kind, txs.single.excluded), (Direction.debit, TxKind.loan, true));
      r.close();
    });
  });
}
