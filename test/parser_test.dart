import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/redact.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';

// Fixture messages follow the wording real banks use (collected from open-source
// parser projects' test fixtures). Names, numbers and references are made up.
void main() {
  group('sender filter', () {
    test('known senders map to providers', () {
      expect(providerForSender('CBE')!.id, 'cbe');
      expect(providerForSender('127')!.id, 'telebirr');
      expect(providerForSender('Awash Bank')!.id, 'awash');
      expect(providerForSender('BoA')!.id, 'boa');
      expect(providerForSender('M-PESA')!.id, 'mpesa');
      expect(providerForSender('DashenBank')!.id, 'dashen');
    });

    test('personal numbers and unknown senders are ignored', () {
      expect(providerForSender('0911223344'), isNull);
      expect(providerForSender('+251911223344'), isNull);
      expect(providerForSender('0711223344'), isNull);
      expect(providerForSender('MOM'), isNull);
      expect(providerForSender(''), isNull);
      expect(parseSms('0911223344', 'You have received ETB 500.00 from Abebe'), isNull);
    });
  });

  group('CBE', () {
    test('transfer out with charges, VAT, levy, balance and receipt', () {
      const sms = 'Dear  Abebe Kebede You have successfully transferred ETB400.00 from account '
          '1**4449 to account 1**7318 (Almaz Tesfaye). Service charge of ETB 0.50 and VAT(15%) of '
          'ETB0.08 and Disaster Recovery(5%) of 0.03 with total of ETB400.61 .Your current balance is '
          'ETB49,700.84. Thanks for Banking with CBE. https://mbreciept.cbe.com.et/v2-hfHCxHyR90zec7I8nEPo';
      final p = parseSms('CBE', sms)!;
      expect(p.providerId, 'cbe');
      expect(p.direction, Direction.debit);
      expect(p.kind, TxKind.transfer);
      expect(p.amount, 400.00);
      expect(p.fee, 0.53); // 0.50 service + 0.03 disaster levy
      expect(p.vat, 0.08);
      expect(p.balance, 49700.84);
      expect(p.counterparty, 'Almaz Tesfaye');
      expect(p.accountHint, '1**4449');
      expect(p.reference, 'v2-hfHCxHyR90zec7I8nEPo');
    });

    test('debit with combined charge total', () {
      const sms = 'Dear Abebe your Account 1*****5678 has been debited with ETB 5,000.00 on 02-Dec-2026. '
          'Including Service Charge + VAT(15%) your total is ETB 5,080.50. Your Current Balance is '
          'ETB 12,000.00. Thank you for Banking with CBE!';
      final p = parseSms('CBE', sms)!;
      expect(p.direction, Direction.debit);
      expect(p.amount, 5000);
      expect(p.balance, 12000);
      expect(p.accountHint, '1*****5678');
      expect(p.fee + p.vat, closeTo(80.50, 0.001));
    });

    test('credit by named sender', () {
      const sms = 'Dear Abebe your Account 1*****5678 has been Credited by Selam Bekele with ETB 2,500.00. '
          'Your Current Balance is ETB 14,500.00. Thank you for Banking with CBE!';
      final p = parseSms('CBE', sms)!;
      expect(p.direction, Direction.credit);
      expect(p.amount, 2500);
      expect(p.counterparty, 'Selam Bekele');
      expect(p.balance, 14500);
    });

    test('received from account', () {
      const sms = 'Dear Abebe, You have received ETB 1,200.00 from account 1**9911 (Hana Girma) to your '
          'account 1**4449. Your current balance is ETB 3,400.00.';
      final p = parseSms('CBE', sms)!;
      expect(p.direction, Direction.credit);
      expect(p.amount, 1200);
      expect(p.counterparty, 'Hana Girma');
      expect(p.accountHint, '1**4449', reason: "the sender's account is not one of ours");
    });

    test('money in from another account never names that account as ours', () {
      const sms = 'Dear Abebe, You have received ETB 700.00 from account 1**9911 (Hana Girma). '
          'Your current balance is ETB 3,400.00.';
      expect(parseSms('CBE', sms)!.accountHint, isNull);
    });

    test('short formats: amount before the currency, Dr/Cr and deposits', () {
      final a = parseBody('dashen', 'Acc 01*****1234 Amt 2,500.00 Birr Cr on 12-Dec-2026. Bal: ETB 9,000.00')!;
      expect((a.direction, a.amount), (Direction.credit, 2500));
      final b = parseBody('awash', 'Dear Customer, ETB 300.00 has been deposited to your account 0132***00.')!;
      expect((b.direction, b.amount, b.accountHint), (Direction.credit, 300, '0132***00'));
      final c = parseBody('nib', 'Acc 7***12 Dr ETB 1,200.00 POS purchase. Balance: ETB 4,000.00')!;
      expect((c.direction, c.amount, c.balance), (Direction.debit, 1200, 4000));
    });

    test('ATM withdrawal', () {
      const sms = 'Dear Abebe, an ATM withdrawal of ETB1500.00 was made from your account 1*****5678. '
          'Service charge of ETB 5.00 and VAT(15%) of ETB0.75. Your current balance is ETB 900.00.';
      final p = parseSms('CBE', sms)!;
      expect(p.direction, Direction.debit);
      expect(p.kind, TxKind.withdrawal);
      expect(p.amount, 1500);
      expect(p.fee, 5);
      expect(p.vat, 0.75);
      expect(p.balance, 900);
    });

    test('OTP and failed notices are skipped', () {
      expect(parseSms('CBE', 'Your OTP is 123456. Do not share it.'), isNull);
      expect(parseSms('CBE', 'Your transfer of ETB 300.00 failed due to insufficient balance.'), isNull);
      expect(parseSms('CBE', 'Dear customer, visit our new branch at Bole.'), isNull);
    });
  });

  group('telebirr', () {
    test('transfer out', () {
      const sms = 'Dear Abebe You have transferred ETB 260.00 to Selam Awoke (2519****9626) on '
          '09/10/2026 08:07:05. Your transaction number is DJ90L0YWR6. The service fee is  ETB 1.74 '
          'and  15% VAT on the service fee is ETB 0.26. Your current E-Money Account balance is ETB '
          '6,338.90. To download your payment information please click this link: '
          'https://transactioninfo.ethiotelecom.et/receipt/DJ90L0YWR6. Thank you for using telebirr';
      final p = parseSms('127', sms)!;
      expect(p.providerId, 'telebirr');
      expect(p.direction, Direction.debit);
      expect(p.kind, TxKind.transfer);
      expect(p.amount, 260);
      expect(p.fee, 1.74);
      expect(p.vat, 0.26);
      expect(p.balance, 6338.90);
      expect(p.counterparty, 'Selam Awoke');
      expect(p.reference, 'DJ90L0YWR6');
    });

    test('received from person', () {
      const sms = 'Dear Abebe You have received ETB 150.00 from Meron Haile (2519****1234) on '
          '02/11/2026 18:20:10. Your transaction number is DK11AB22CD. Your current E-Money Account '
          'balance is ETB 850.00. Thank you for using telebirr';
      final p = parseSms('127', sms)!;
      expect(p.direction, Direction.credit);
      expect(p.amount, 150);
      expect(p.counterparty, 'Meron Haile');
      expect(p.reference, 'DK11AB22CD');
      expect(p.balance, 850);
    });

    test('airtime recharge', () {
      const sms = 'Dear Abebe You have recharged ETB 50.00 airtime for 251911223344 on 03/11/2026 '
          '09:00:00. Your transaction number is DL22XY33ZZ. Your current E-Money Account balance is '
          'ETB 800.00.';
      final p = parseSms('127', sms)!;
      expect(p.direction, Direction.debit);
      expect(p.kind, TxKind.airtime);
      expect(p.amount, 50);
    });

    test('short form', () {
      final p = parseSms('127', 'Dear Ephrem, You have transferred ETB 250.00. Your transaction number is DEV6HKJX7K.')!;
      expect(p.amount, 250);
      expect(p.reference, 'DEV6HKJX7K');
    });

    test('cash out at agent', () {
      const sms = 'Your telebirr account 251911223344 has been debited with ETB 1,000.00 on '
          '04/11/2026 10:00:00 at telebirr Agent 12345. Your transaction number is DM33AA44BB.';
      final p = parseSms('telebirr', sms)!;
      expect(p.direction, Direction.debit);
      expect(p.kind, TxKind.withdrawal);
      expect(p.amount, 1000);
    });
  });

  group('other banks', () {
    test('Bank of Abyssinia debit', () {
      const sms = 'Dear Abebe, your account 2*93 was debited with ETB 300.00. Available Balance: '
          'ETB 113,349.37 Ref FT26272208DB83593';
      final p = parseSms('BoA', sms)!;
      expect(p.providerId, 'boa');
      expect(p.direction, Direction.debit);
      expect(p.amount, 300);
      expect(p.balance, 113349.37);
      expect(p.reference, 'FT26272208DB83593');
    });

    test('Awash wallet send with charge and VAT', () {
      const sms = 'You have sent ETB 1,400 To (0134xxx500) - Kebede Alemu by Transaction ID: 2601AB778 '
          'charge- 1.00 VAT- 0.15 Date 2026-01-12 22:18:07 . Your Available Balance is ETB 2,100.00';
      final p = parseSms('Awash', sms)!;
      expect(p.direction, Direction.debit);
      expect(p.amount, 1400);
      expect(p.fee, 1);
      expect(p.vat, 0.15);
      expect(p.counterparty, 'Kebede Alemu');
      expect(p.reference, '2601AB778');
      expect(p.balance, 2100);
    });

    test('Awash received', () {
      final p = parseSms('AwashBank', 'Dear Abebe, you have received 50.00 from Awash Bank-Tigist.Thank You!')!;
      expect(p.direction, Direction.credit);
      expect(p.amount, 50);
    });

    test('Dashen debit with sub-birr amount', () {
      const sms = "Dear Customer, your Account '5*****21' has been debited with ETB .90 to Ethio telecom "
          'on 12-Dec-2026. Your current balance is ETB 1,234.10.';
      final p = parseSms('Dashen', sms)!;
      expect(p.amount, 0.90);
      expect(p.direction, Direction.debit);
      expect(p.balance, 1234.10);
    });

    test('Berhan new format without currency', () {
      final p = parseSms('BerhanBank', 'A/C No. 1234***89 debited 2000 on 02-05-2026 Ref. FT2612AB34CD.')!;
      expect(p.amount, 2000);
      expect(p.direction, Direction.debit);
      expect(p.accountHint, '1234***89');
    });

    test('M-PESA Amharic transfer', () {
      const sms = 'Dear Abebe, 100.00 ብር ለ Tigist Mamo 251711***123 በ 12/12/2026 ላይ ልከዋል። '
          'የገንዘብ ዝውውር መለያ ቁጥር UIO6P2QVDY ነው። የአገልግሎት ክፍያ 1.00 ብር ነው። '
          'አሁን ያልዎት የM-PESA ቀሪ ሒሳብ 900.00 ብር ነው።';
      final p = parseSms('M-PESA', sms)!;
      expect(p.providerId, 'mpesa');
      expect(p.direction, Direction.debit);
      expect(p.amount, 100);
      expect(p.counterparty, 'Tigist Mamo');
      expect(p.reference, 'UIO6P2QVDY');
      expect(p.fee, 1);
      expect(p.balance, 900);
    });
  });

  group('robustness', () {
    test('amount helper', () {
      expect(toAmount('1,234.50'), 1234.5);
      expect(toAmount('.90'), 0.9);
      expect(toAmount('-2930.75'), 2930.75);
      expect(toAmount('abc'), isNull);
    });

    test('never throws on random input (fuzz)', () {
      final rnd = Random(42);
      const alphabet = 'ETBetb0123456789.,() -*:/ብርለdebitcreditransferedbalanceVAT%\n';
      for (var i = 0; i < 5000; i++) {
        final len = rnd.nextInt(300);
        final s = String.fromCharCodes(
            List.generate(len, (_) => alphabet.codeUnitAt(rnd.nextInt(alphabet.length))));
        expect(() => parseSms('CBE', s), returnsNormally);
      }
    });

    test('very long messages are rejected quickly', () {
      final s = 'debited with ETB 1 ' * 500;
      expect(parseSms('CBE', s), isNull);
    });
  });

  test('redacted samples keep amounts and wording but drop private details', () {
    const body = 'Dear Abebe Kebede You have received ETB 1,250.00 from Almaz Tesfaye (2519****1234) to account '
        '1000123456789 on 02/11/2026 18:20:10. Your transaction number is DK11AB22CD. '
        'Your balance is ETB 3,400.50. https://cbe.et/r?id=55';
    final r = redactSms(body);
    for (final gone in ['Abebe', 'Almaz', '2519****1234', '1000123456789', 'DK11AB22CD', 'https']) {
      expect(r.contains(gone), isFalse, reason: gone);
    }
    for (final kept in ['ETB 1,250.00', 'ETB 3,400.50', '02/11/2026 18:20:10', 'Dear NAME', 'from NAME']) {
      expect(r.contains(kept), isTrue, reason: kept);
    }
  });
}
