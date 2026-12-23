import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/analytics/payment_check.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/official_links.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/secret_codes.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';

import 'support/noise_corpus.dart';
import 'support/sms_corpus.dart';

const codes = [
  'Your OTP is 123456',
  'Your OTP is 123456. Do not share it with anyone.',
  'Never share this. Your CBE verification code is 4821.',
  '123456 is your one time password for telebirr.',
  '552-104 is your verification code',
  'Dear customer, OTP 884213 for payment of ETB 500.00 to Ethio Mart. Valid for 5 minutes.',
  'Dear customer, your OTP for payment of ETB 1,500.00 to Ethio Mart is 884213, do not share it.',
  'OTP: 884213, never share it. You are paying ETB 500.00 to Ethio Mart.',
  'Your One Time Verification Passcode is 654321',
  'Dear Customer, Your AwashBirr Pro activation code is 123456 and expires at 15/Jul/2026 15:01.',
  'Your temporary PIN is 9081. Change it now.',
  'የማረጋገጫ ኮድዎ 482913 ነው። ለማንም አይስጡ።',
  'የእርስዎ ሚስጥር ቁጥር 4821 ነው',
];

const notCodes = [
  'Dear Abebe You have received ETB 150.00 from Meron Haile. Never share your PIN, call 8994 for help.',
  'You have sent ETB 2000 to Abel Tesfaye. Alert: Awash Bank will never ask for your PIN, password, or OTP. Call 8980',
  'Dear Customer, ETB 12000 has been credited to your account. Your balance is ETB 15250.75. Do not share your PIN.',
  'Your account 1000123456789 has been debited with ETB 4500.00',
];

RawSms sms(int id, String from, String body, [DateTime? at]) =>
    RawSms(id: id, address: from, body: body, date: at ?? DateTime(2026, 12, 1, 10).add(Duration(hours: id)));

String credit(double amount, double balance, String ref) =>
    'Dear Abebe You have received ETB ${amount.toStringAsFixed(2)} from Meron Haile (2519****1234) on 02/11/2026 18:20:10. '
    'Your transaction number is $ref. Your current E-Money Account balance is ETB ${balance.toStringAsFixed(2)}.';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kise_trust'));
  tearDown(() => dir.deleteSync(recursive: true));
  Repository open() => Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 7)))..seedIfEmpty();

  group('one-time codes', () {
    test('are recognised, and ordinary alerts are not', () {
      for (final c in codes) {
        expect(isCodeMessage(c), isTrue, reason: c);
      }
      for (final c in notCodes) {
        expect(isCodeMessage(c), isFalse, reason: c);
        expect(maskCodes(c), c);
      }
    });

    test('never reach the database, a backup or the unrecognised list', () {
      final r = open();
      r.importSms([for (var i = 0; i < codes.length; i++) sms(i + 1, 'CBE', codes[i])]);
      expect(r.transactions(), isEmpty);
      expect(r.unparsed(), isEmpty);
      final snap = r.snapshot().toString();
      for (final c in ['123456', '884213', '4821', '654321', '9081', '482913']) {
        expect(snap.contains(c), isFalse, reason: c);
      }
      r.close();
    });

    test('a code inside a real alert is blanked, the payment is kept', () {
      final r = open();
      const cash = 'Dear Abebe, you have sent ETB 500.00 for cardless withdrawal. Your secret code is 7731 . '
          'Your transaction number is DK11AB22CD. Your current balance is ETB 850.00.';
      r.importSms([sms(1, '127', cash)]);
      final t = r.transactions().single;
      expect(t.amount, 500);
      expect(t.reference, 'DK11AB22CD');
      expect(t.raw, contains('••••'));
      expect(r.snapshot().toString().contains('7731'), isFalse);
      // The same message read again is still known.
      expect(r.importSms([sms(1, '127', cash)]).added, 0);
      r.close();
    });

    test('codes kept by an older version are removed once', () {
      final r = open();
      r.importSms([sms(1, '127', credit(150, 850, 'DK11AB22CD'))]);
      r.db.execute("UPDATE transactions SET raw = raw || ' Your secret code is 7731'");
      r.db.execute("INSERT INTO unparsed VALUES (9, 'cbe', 'Your OTP for ETB 500 is 884213', 0)");
      r.deleteSetting('codes_v1');
      r.reconcile();
      expect(r.snapshot().toString().contains('7731'), isFalse);
      expect(r.unparsed(), isEmpty);
      r.close();
    });

    test('no real transaction in the big corpus is taken for a code or altered', () {
      final real = Corpus(77), noise = NoiseCorpus(78);
      final bad = <String>[];
      for (var i = 0; i < 20000; i++) {
        final s = real.next();
        if (s.truth.direction == null) continue;
        if (isCodeMessage(s.body)) bad.add('skipped: ${s.body}');
        final m = maskCodes(s.body);
        if (m != s.body && parseSms(s.sender, m)?.reference != parseSms(s.sender, s.body)?.reference) {
          bad.add('altered: $m');
        }
      }
      expect(bad.take(5), isEmpty, reason: '${bad.length}');
      for (var i = 0; i < 5000; i++) {
        maskCodes(noise.next().body); // Never throws.
      }
    });
  });

  group('is this payment real', () {
    late Repository r;
    setUp(() => r = open());
    tearDown(() => r.close());
    PaymentCheck newest() {
      final all = r.transactions();
      return checkPayment(all.first, all, shared: r.isShared(all.first.id));
    }

    test('the balance follows from the message before', () {
      r.importSms([sms(1, '127', credit(150, 850, 'DL11AB22CD'))]);
      expect(newest(), PaymentCheck.unknown);
      r.importSms([sms(2, '127', credit(200, 1050, 'DL21AB22CD'))]);
      expect(newest(), PaymentCheck.addsUp);
    });

    test('a made-up balance is noticed', () {
      r.importSms([sms(1, '127', credit(150, 850, 'DL11AB22CD')), sms(2, '127', credit(5000, 9000, 'DL21AB22CD'))]);
      expect(newest(), PaymentCheck.doesNotAddUp);
    });

    test('a transaction number from another day is noticed', () {
      // CC1…: 1 March 2025, on a message of December 2026.
      r.importSms([sms(1, '127', credit(150, 850, 'DL11AB22CD')), sms(2, '127', credit(200, 1050, 'CC11AB22CD'))]);
      expect(newest(), PaymentCheck.wrongDay);
      expect(r.transactions().first.needsReview, isTrue);
    });

    test('text shared from another app is never proof, also after a restore', () {
      final body = credit(200, 1050, 'DL21AB22CD');
      r.importSms([sms(1, '127', credit(150, 850, 'DL11AB22CD'))]);
      r.importText(body, parseBody('telebirr', body)!, DateTime(2026, 12, 2));
      expect(newest(), PaymentCheck.notFromSms);
      r.restore(r.snapshot());
      expect(newest(), PaymentCheck.notFromSms);
    });
  });

  test('receipt links: only the banks\' own sites open without a warning', () {
    for (final u in [
      'https://apps.cbe.com.et:100/?id=FT25',
      'https://transactioninfo.ethiotelecom.et/receipt/DK1',
      'https://awashpay.awashbank.com:8225/-E1',
      'https://cs.bankofabyssinia.com/slip/?trx=FT1',
    ]) {
      expect(isOfficialLink(u), isTrue, reason: u);
    }
    for (final u in [
      'https://cbe.com.et.win-prize.xyz/1',
      'https://notcbe.com.et/1',
      'https://cbe.com.et@evil.com/1',
      'http://apps.cbe.com.et/1',
      'https://evil.com/cbe.com.et/1',
    ]) {
      expect(isOfficialLink(u), isFalse, reason: u);
    }
  });
}
