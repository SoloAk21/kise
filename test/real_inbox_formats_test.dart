// Formats found by reading one owner's real inbox (6,412 messages, December 2026) against the parser.
// Names, numbers and references are made up; the wording is the bank's.
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';

void main() {
  ParsedSms read(String provider, String body) {
    final p = parseBody(provider, body);
    expect(p, isNotNull, reason: body);
    return p!;
  }

  test('rewards, lottery tickets and airtime bonuses are not money', () {
    for (final body in const [
      'Dear customer, \nYou have received 1 point and 1 lottery ticket.Lottery ID: PL2016100000000001.\nEthio telecom \nThank you for being with us.',
      'Dear customer\nYou have received 1 lottery ticket from your campaign participation.\nLottery ID: PL2066800000000002\nEthio telecom \nThank you for being with us.',
      'Dear  Abebe\nCongratulations! You have got ETB 23.05 bonus that is used for airtime and package purchase. Your current bonus account balance is ETB 24.05.\nThank you for using telebirr \nEthio telecom',
    ]) {
      expect(parseBody('telebirr', body), isNull, reason: body);
    }
  });

  test('credit reminders are notices, not unread money', () {
    const body =
        'Dear Abebe,   \nYour outstanding credit balance is ETB 1033.00 on 25/02/2026. Please deposit to your wallet account and pay your credit within the remaining 3 days to avoid the penalty fee.\n\nThank you for using telebirr\nEthio telecom in partnership with Siinqee Bank';
    expect(classifySms('telebirr', body), SmsClass.notice);
  });

  test('CBE S.charge and Disaster Fund are counted', () {
    final p = read(
      'cbe',
      'Dear Abebe, You have transfered ETB 360.00 to Hana Girma on 22/03/2026 at 19:22:01 from your account 1*********1234. Your account has been debited with a S.charge of ETB 0.50 and VAT(15%) of ETB0.08 and Disaster Fund (5%) of ETB0.03, with a total of ETB 360.61. Your Current Balance is ETB 18,540.88. Thank you for Banking with CBE! https://apps.cbe.com.et:100/?id=FT26081847CZ01491234',
    );
    expect((p.amount, p.fee, p.vat, p.counterparty), (360.0, 0.53, 0.08, 'Hana Girma'));
  });

  test('CBE total equal to the amount means the charges are inside it', () {
    final p = read(
      'cbe',
      'Dear  Abebe Kebede You have successfully transferred ETB 300.61 from account 1********1234 to account 1********2863 (Selam Bekele). Service charge of ETB 0.50 and VAT(15%) of ETB0.08 and Disaster Recovery(5%) of 0.03 with total of ETB300.61 .Your current balance is ETB119.69. Thanks for Banking with CBE.',
    );
    expect((p.amount, p.fee, p.vat), (300.0, 0.53, 0.08));
  });

  test('CBE levy printed straight after the service charge', () {
    final p = read(
      'cbe',
      'Dear Abebe your Account 1********1234 has been debited with ETB 502.1 including Service charge ETB1.75ETB0.09 and VAT(15%) ETB0.26. Your Current Balance is ETB 1313.84. Thank you for Banking with CBE!.',
    );
    expect((p.amount, p.fee, p.vat), (500.0, 1.84, 0.26));
  });

  test('Awash charges, levy typos and VAT-only messages', () {
    var p = read(
      'awash',
      'Dear Customer; Telebirr Transfer of 1,000.00 ETB to Abebe Kebede  - 251911000000 from 013200000000001/BANK,  Reason- Pay, Charge 5.00 VAT: 0.75 EDDRF 0.25 ETB. Your Balance is  ETB 11,520.48 . Receipt Link: https://awashpay.awashbank.com:8225/-2KF3XQJIA3-5CWIEV. Contact Center 8980.',
    );
    expect((p.amount, p.fee, p.vat, p.counterparty), (1000.0, 5.25, 0.75, 'Abebe Kebede'));
    p = read(
      'awash',
      'Dear Customer , You have transferred to other bank ETB  1,500  To 1000000000001 (SELAM BEKELE) In Commercial Bank of Ethiopia with charge of 9.00 VAT: 1.35  EDDRF 0.45 ETB. Your available Balance is  ETB 21,856.00. Receipt Link: https://awashpay.awashbank.com:8225/-2KF2K8A3SK-5BU91M.',
    );
    expect((p.amount, p.fee, p.vat, p.counterparty), (1500.0, 9.45, 1.35, 'Selam Bekele'));
    p = read(
      'awash',
      'Dear Customer , You have transferred to other bank ETB  2,500  To 1000000000002 (MR HANA GIRMA ALEMU) In Commercial Bank of Ethiopia VAT: 2.25. Your available Balance is  ETB 198,470.00. Receipt Link: https://awashpay.awashbank.com:8225/-2KF1MDZPIU-5AYHRY.',
    );
    expect((p.amount, p.fee, p.vat, p.counterparty), (2500.0, 15.0, 2.25, 'Hana Girma Alemu'));
  });

  test('names lose the route, payment numbers and sending systems', () {
    String? who(String provider, String body) => read(provider, body).counterparty;
    expect(
      who(
        'awash',
        'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB 15000.00 on 2026-03-13 13:10:01 by SELAM BEKELE via IPS Commercial Bank of Ethiopia. Your balance now is ETB 354181.72.',
      ),
      'Selam Bekele',
    );
    expect(
      who(
        'awash',
        'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB 100000.00 on 2025-10-18 11:10:48 by BB DASHEN BANK to Awash with refNum 061445499517. Your balance now is ETB 101181.09.',
      ),
      'Dashen Bank',
    );
    expect(
      who(
        'telebirr',
        'Dear Abebe\nYou have paid ETB 646.33 to Ethiopian Electric Utility with Payment number 100000000001 on 14/11/2025 13:16:18. The service fee is  ETB 2.00 and  15% VAT on the service fee is ETB 0.30. Your transaction number is CKE35ZVKQ1\nYour current telebirr balance is ETB 7,471.80.',
      ),
      'Ethiopian Electric Utility',
    );
    expect(
      who(
        'mpesa',
        'Dear Abebe, you have received 200.00 Birr from  Commercial Bank Of Ethiopia-B2C  - Selam Bekele   on 8/11/25 at 11:06 PM. Transaction number is TK8679H0V2. Your current M-PESA balance is 215.00 Birr.',
      ),
      'Selam Bekele',
    );
    expect(
      who(
        'mpesa',
        'Dear Abebe, you have received 100.00 Birr from Hana Girma Alemu-251707***996 on 28/6/25 at 11:28 AM. Transaction number TFS1WVA0AX. Your current  M-PESA balance is 100.00 Birr.',
      ),
      'Hana Girma Alemu',
    );
    expect(
      who(
        'telebirr',
        'Dear Abebe\nYou have paid ETB 500.00 for Service Fee from 840533 - KALDIS COFFEE BOLE on 29/08/2026 11:10:45. Your transaction number is  DHT99E0OBL. Your current balance is ETB 857.24.',
      ),
      'Kaldis Coffee Bole',
    );
    expect(
      who(
        'tsedey',
        'Dear ABEBE KEBEDE, you have successfully transferred ETB 1,000.00 to telebirr from *********1050 to Selam Bekele on 2026-03-27 at 12:25 PM.  With Bank Ref. TFTO1566317517. Your Available Balance is ETB 36,159.08.',
      ),
      'Selam Bekele',
    );
  });

  test('Hibret account-to-account credit, Tsehay short balance, Tsedey fee with VAT', () {
    var p = read(
      'hibret',
      'Dear customer, Please be informed that ETB 1 Acount To Acount Transaction is made to your account 628041*******017 . Available Balance : 3.23 Current Balance : 3.23  .For further queries please call 995. United, We Prosper!',
    );
    expect((p.direction, p.amount, p.balance), (Direction.credit, 1.0, 3.23));
    p = read(
      'tsehay',
      'Birr 100.00 Cash deposit has been made to A/c No. ****87 on 14 MAR 26 Date. by SD. The A/c Available Bal. is Birr 100.00 and the transaction Br. code is ET0010013, Thank you for Banking with Tsehay Bank S.C.!',
    );
    expect((p.amount, p.balance, p.confidence), (100.0, 100.0, Confidence.high));
    p = read(
      'tsedey',
      'Dear ABEBE KEBEDE, You have successfully Transfered 10000 ETB from 23821***01050 to SELAM BEKELE account no 2******0 of  via USSD on  with Reference No: IPSO1616672899. Service fee(including 15% VAT) is 57.5. Your Available balance is 23091.3000 ETB.',
    );
    expect((p.amount, p.fee, p.balance), (10000.0, 57.5, 23091.3));
  });

  test('build 46: fee payments, prepaid, agent cash-in, bundles, Awash names, loan fees', () {
    var p = read(
      'telebirr',
      'Dear Abebe\nYou have paid one-time fee of ETB 100.00 for Mastercard Digital Prepaid Card issuance to 600001 - Master Card Prepaid Card Issuance Fee Collection account on 15/12/2026 14:05:10.Your transaction number is  DLA0BCDEFG. Your current balance is ETB 1,850.00.\nThank you for using telebirr\nEthio telecom',
    );
    expect((p.direction, p.kind, p.amount, p.balance, p.counterparty), (
      Direction.debit,
      TxKind.payment,
      100.0,
      1850.0,
      'Master Card Prepaid Card Issuance Fee Collection',
    ));
    // "Prepaid" holds "repaid": it is not a loan.
    p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 85.00 for Postpaid to Prepaid on 10/11/2026 09:15:00. Your transaction number is  DKA11BCD22. Your current balance is ETB 312.40.\nThank you for using telebirr\nEthio telecom',
    );
    expect(p.kind, isNot(TxKind.loan));
    p = read(
      'telebirr',
      'Dear Abebe\nYour telebirr account  251900000000 has been credited with ETB 7,000.00 on 01/12/2026 10:00:00 via telebirr agent 123456. Your transaction number is DKB22CDE33. Your current balance is ETB 7,506.74.',
    );
    expect((p.direction, p.kind), (Direction.credit, TxKind.deposit));
    p = read(
      'mpesa',
      'Dear Abebe, you have bought a Safaricom bundle of 5.00 Birr for 251700000000 on 1/7/26 at 3:00 PM. Transaction number TFA1B2CDEF. Your current M-PESA balance is 95.00 Birr.',
    );
    expect((p.kind, p.amount, p.balance), (TxKind.airtime, 5.0, 95.0));
    for (final (title, name) in const [('Mrs', 'Selam Kebede Alemayehu'), ('Miss', 'Hana Girma Tesfaye')]) {
      p = read(
        'awash',
        'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB 15000.00 on 2026-08-01 10:00:00 by $title $name via IPS Commercial Bank of Ethiopia. Your balance now is ETB 52000.00. For any complaint or enquiry, please call 8980. Awash Bank.',
      );
      expect((p.kind, p.counterparty), (TxKind.transfer, name));
    }
    p = read(
      'awash',
      'Dear Customer, your Account 01230xxxxxx4321 has been Credited with ETB 230000.00 on 2026-08-01 10:00:00 by IR:PI00000000AB1CDE:ADDIS ABABA:CHQPNT. Your balance now is ETB 260000.00. Awash Bank.',
    );
    expect(p.counterparty, isNull);
    p = read(
      'cbe',
      'Dear Abebe your loan of ETB 4,950.00 has been disbursed to your account 1********1234. Disaster Response Fee(1%) of ETB 50.00 from total Loan Amount ETB 5,000.00. Your current balance is ETB 5,300.00. Thanks for Banking with CBE.',
    );
    expect((p.kind, p.amount, p.fee), (TxKind.loan, 4950.0, 50.0));
  });

  test('build 46: greetings, Fayda notices and adverts are never put up for checking', () {
    for (final body in const [
      'ውድ ደንበኛችን\nእንኳን ለ2018 ዓ.ም አዲስ ዓመት በሠላም አደረስዎ!\nአዋሽ ባንክ',
      'ውድ ደንበኛችን ⏎የቴሌብር አካውንትዎን ከዲጂታል መታወቂያ (ፋይዳ) ቁጥርዎ ጋር ያስተሳስሩ! ባለ16 አሀዝ ቁጥርዎን ያስገቡ። ኢትዮ ቴሌኮም',
      'ሕብረት ባንክ እንኳን ለብርሃነ መስቀሉ በዓል በሰላም አደረስዎ፡፡ የ10% ተጨማሪ ጉርሻ ያገኛሉ፡፡',
      'Dear Customer, Your AwashBirr Pro activation code is 123456 and expires at 15/Jul/2026 15:01.',
    ]) {
      expect(looksFinancial(body), isFalse, reason: body);
    }
    expect(looksFinancial('You have paid ETB 100.00 for something'), isTrue);
    expect(looksFinancial('100.00 ብር ለአበበ ተልኳል'), isTrue);
    expect(
      whyNotParsed('Dear Customer, Get a 5 Birr reward in your M-PESA account when you buy airtime. Enjoy exclusive discounts and bonuses'),
      SmsClass.promo,
    );
    expect(whyNotParsed('Dear Customer\nThe bank returns a processing failure response.'), SmsClass.failed);
    expect(whyNotParsed('Your One Time Verification Passcode is 654321'), SmsClass.security);
  });

  test('build 46: an invisible character between two charges, and a levy only the total shows', () {
    var p = read(
      'cbe',
      'Dear Abebe your Account 1********1234 has been debited with ETB 502.1 including Service charge ETB1.75\uF8FDETB0.09 and VAT(15%) ETB0.26. Your Current Balance is ETB 1313.84. Thank you for Banking with CBE!',
    );
    expect((p.amount, p.fee, p.vat), (500.0, 1.84, 0.26));
    p = read(
      'cbe',
      'Dear Abebe your Account 1*********1234 has been debited with ETB120.00. Service Charge of ETB0.50 and VAT(15%) of ETB0.08 with a total of ETB120.61. Your Current Balance is ETB 18,901.49. Thank you for Banking with CBE!',
    );
    expect((p.amount, p.fee, p.vat), (120.0, 0.53, 0.08));
    p = read('telebirr', 'Dear Abebe You have re\u200Bceived ETB 50.00 from Hana Girma(2519****1234) on 01/12/2026 10:00:00. Your transaction number is DK12AB34CD. Your current E-Money Account balance is ETB 150.00.');
    expect((p.direction, p.amount, p.counterparty), (Direction.credit, 50.0, 'Hana Girma'));
  });

  test('build 55: a long package name, names after a till number and between two accounts', () {
    var p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 25.00 for package Weekly Birr 25 for 84Min from telebirr to be expired after 7 days with 42Min night package bonus purchase made for 911223344 on 01/12/2026 10:00:00. Your transaction number is DL12AB34CD. Your current balance is ETB 150.00.',
    );
    expect((p.kind, p.amount, p.balance), (TxKind.airtime, 25.0, 150.0));
    expect(p.counterparty, startsWith('Weekly Birr 25'));
    p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 300.00 for\n1234 - SAMPLE TRADING System PLC service on 01/12/2026 10:00:00. Your transaction number is DL12AB34CE. Your current balance is ETB 150.00.',
    );
    expect(p.counterparty, contains('Trading System PLC'));
    p = read(
      'tsedey',
      'Dear Customer, You have Transfered 500.00 ETB from 1*****1234 to HANA GIRMA account no 1*****5678. Service fee(including 0% VAT) is 0.00. Your Available balance is 1,500.00',
    );
    expect((p.direction, p.amount, p.balance, p.counterparty), (Direction.debit, 500.0, 1500.0, 'Hana Girma'));
    p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 400.00 for Fayda Card Printing Service on 01/12/2026 10:00:00. Your Pick up Location is Addis Ababa. Your transaction number is DL12AB34CF. Your current balance is ETB 150.00.',
    );
    expect((p.kind, p.counterparty), (TxKind.payment, 'Fayda Card Printing Service'));
    p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 5.00 for package purchase made for 911223344 on 01/12/2026 10:00:00. Your transaction number is DL12AB34CG. Your current balance is ETB 150.00.',
    );
    expect((p.kind, p.counterparty), (TxKind.airtime, null));
    p = read(
      'cbebirr',
      'Dear Abebe, you paid 250.00Br. to 123456 - The Sample Office of Ethiopia in the General Head Payment on 01/12/26 10:00Txn ID DL12AB34CH.Your CBE Birr account balance is 90.00Br. Thank you!',
    );
    expect((p.kind, p.amount, p.balance), (TxKind.payment, 250.0, 90.0));
    expect(p.counterparty, startsWith('The Sample Office'));
    p = read(
      'telebirr',
      'Dear Abebe\nYou have paid ETB 90.00 for goods purchased from 1234 - SAMPLE SHOP on 01/12/2026 10:00:00. Your transaction number is DT2AGENTJ5. Your current balance is ETB 150.00.',
    );
    expect(p.kind, TxKind.payment, reason: 'a word inside a transaction number');
  });
}
