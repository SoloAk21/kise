import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/receipt.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

// Made-up people and numbers, laid out the way the banks' receipts print (PDF text comes out with
// the value on the label's line or on the next one).
const cbeReceipt = '''
Commercial Bank of Ethiopia
VAT Invoice / Customer Receipt
Customer Name: ABEBE KEBEDE
Payment / Transaction Information
Payer
ABEBE KEBEDE
Account
1****5678
Receiver
SELAM TADESSE
Account
1****4321
Payment Date & Time
12/9/2026, 8:07:00 AM
Reference No. (VAT Invoice No)
FT26343ABCDE
Reason / Type of service
rent for December done via Mobile
Transferred Amount
5,000.00 ETB
Commission or Service Charge
10.00 ETB
15% VAT on Commission
1.50 ETB
Total amount debited from customers account
5,011.50 ETB
''';

const teleReceipt = '''
telebirr
Transaction information
Payer Name Abebe Kebede
Payer telebirr no. 2519****1234
Credited Party name Selam Awoke
Credited party account no 2519****9626
transaction status Completed
Invoice No. DJ90L0YWR6
Payment date 09-12-2026 08:07:05
Settled Amount 260.00 Birr
Service fee 1.74 Birr
Service fee VAT 0.26 Birr
Total Paid Amount 262.00 Birr
''';

void main() {
  test('CBE receipt: parties, accounts, reason, fees', () {
    final r = readReceipt(cbeReceipt.split('\n'))!;
    expect(r.provider, 'cbe');
    expect(r.reference, 'FT26343ABCDE');
    expect(r.amount, 5000);
    expect(r.fee, 10);
    expect(r.vat, 1.5);
    expect(r.total, 5011.5);
    expect(r.payer, 'ABEBE KEBEDE');
    expect(r.payerAccount, '1****5678');
    expect(r.receiver, 'SELAM TADESSE');
    expect(r.receiverAccount, '1****4321');
    expect(r.reason, 'rent for December done via Mobile');
    expect(r.at?.day, 9);
  });

  test('telebirr receipt page shared as text', () {
    final r = readReceipt(teleReceipt.split('\n'))!;
    expect(r.provider, 'telebirr');
    expect(r.reference, 'DJ90L0YWR6');
    expect(r.amount, 260);
    expect(r.fee, 1.74);
    expect(r.vat, 0.26);
    expect(r.payer, 'Abebe Kebede');
    expect(r.receiver, 'Selam Awoke');
    expect(r.receiverAccount, '2519****9626');
  });

  test('ordinary text and SMS are not receipts', () {
    expect(readReceipt(['Hello, see you at 5']), isNull);
    expect(
      readReceipt(['Dear Abebe your account 1****5678 has been debited with ETB 500.00. Ref FT26343ABCDE']),
      isNull,
    );
    expect(readReceipt([]), isNull);
  });

  group('applied to a stored transaction', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('kise_rcpt'));
    tearDown(() => dir.deleteSync(recursive: true));
    Repository open() =>
        Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 5)))..seedIfEmpty();

    test('matched by reference; adds name, note and fees; keeps what is there', () {
      final repo = open();
      repo.importSms([
        RawSms(
          id: 1,
          address: 'CBE',
          date: DateTime(2026, 12, 9, 8, 7),
          body:
              'Dear Abebe your Account 1*****5678 has been debited with ETB5,000.00. '
              'Your Current Balance is ETB 20,000.00. Thank you for Banking with CBE! '
              'https://apps.cbe.com.et:100/?id=FT26343ABCDE15678',
        ),
      ]);
      final r = readReceipt(cbeReceipt.split('\n'))!;
      final t = repo.receiptMatch(r);
      expect(t, isNotNull);
      expect(t!.amount, 5000);
      final changed = repo.applyReceipt(t, r);
      expect(changed, containsAll(['name', 'note']));
      final after = repo.receiptMatch(r)!;
      expect(after.counterparty, isNotNull);
      expect(after.note, 'rent for December done via Mobile');
      // Second time: nothing new.
      expect(repo.applyReceipt(after, r).where((c) => c != 'account'), isEmpty);
      repo.close();
    });

    test('no match when nothing fits', () {
      final repo = open();
      expect(repo.receiptMatch(readReceipt(teleReceipt.split('\n'))!), isNull);
      repo.close();
    });
  });
}
