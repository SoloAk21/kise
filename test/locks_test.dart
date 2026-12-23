import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/backup/backup_codec.dart';
import 'package:kise/core/crypto/crypto.dart';
import 'package:kise/core/csv/xlsx_export.dart';
import 'package:kise/core/export/locked_files.dart';

const _pw = 'Blue-tree 47 coffee!';

/// A small PDF with what Android's writer produces: a stream, escaped strings and a classic table.
Uint8List _pdf({String length = '44', String extra = ''}) {
  const content = 'BT /F1 12 Tf 40 60 Td (CBE 1,234.50) Tj ET\n ';
  return latin1.encode('%PDF-1.4\n%\u00d3\u00eb\n'
      '1 0 obj\n<</Title (Kise \\(a\\) \\101 (b))\n/Producer <4B69 7365>>>\nendobj\n'
      '2 0 obj\n<</Type /Catalog\n/Pages 3 0 R>>\nendobj\n'
      '3 0 obj\n<</Type /Pages /Count 1 /Kids [4 0 R]>>\nendobj\n'
      '4 0 obj\n<</Type /Page /Parent 3 0 R /MediaBox [0 0 595 842] /Contents 5 0 R>>\nendobj\n'
      '5 0 obj\n<</Length $length>> stream\n${content.substring(0, 44)}\nendstream\nendobj\n$extra'
      'xref\n0 6\n0000000000 65535 f \ntrailer\n<</Size 6 /Root 2 0 R /Info 1 0 R>>\nstartxref\n9\n%%EOF\n');
}

void main() {
  const kdf = KdfParams.testing;
  final snapshot = {'format': 'kise-snapshot', 'n': 7};

  group('backup password', () {
    Future<Uint8List> file(String secret, String recovery) async => BackupCodec.encode(
      snapshot,
      secret,
      kdf: kdf,
      locks: [
        await BackupLock.seal(BackupLock.password, 'my long password', secret, kdf: kdf),
        await BackupLock.seal(BackupLock.recovery, recovery, secret, kdf: kdf),
      ],
    );

    test('the phone key, the password and the recovery key each open the file', () async {
      final recovery = generateRecoveryKey();
      final f = await file('secret-one', recovery);
      expect(await BackupCodec.decode(f, 'secret-one'), snapshot);
      for (final typed in ['my long password', recovery, recovery.toLowerCase().replaceAll('-', ' ')]) {
        expect(await BackupCodec.secretFor(f, typed), 'secret-one', reason: typed);
      }
      for (final typed in ['my long passwore', 'My long password', '', recovery.substring(1), 'secret-one']) {
        expect(await BackupCodec.secretFor(f, typed), isNull, reason: typed);
      }
    });

    test('the file shows neither the secret, the password nor the recovery key', () async {
      final recovery = generateRecoveryKey();
      final text = latin1.decode(await file('secret-one', recovery));
      for (final s in ['secret-one', 'my long password', recovery, 'kise-snapshot']) {
        expect(text.contains(s), isFalse);
      }
    });

    test('the header stays small enough for older versions, which ignore the locks', () async {
      final secret = base64UrlEncode(randomBytes(32));
      final locks = [
        await BackupLock.seal(BackupLock.password, 'p' * 200, secret, kdf: kdf),
        await BackupLock.seal(BackupLock.recovery, generateRecoveryKey(), secret, kdf: kdf),
      ];
      final f = await BackupCodec.encode(snapshot, secret, kdf: kdf, locks: locks);
      expect(ByteData.sublistView(f, 8, 12).getUint32(0), lessThan(1500));
      expect(BackupCodec.inspect(f).locks, hasLength(2));
    });

    test('a file without a password has no locks, and damaged locks are left out', () async {
      final f = await BackupCodec.encode(snapshot, 'x', kdf: kdf);
      expect(BackupCodec.inspect(f).locks, isEmpty);
      expect(await BackupCodec.secretFor(f, 'x'), isNull);
      expect(BackupLock.listFrom([1, {'k': 'pw'}, {'k': 'pw', 's': '', 'b': '', 'm': 1 << 30, 't': 1, 'p': 1}]), isEmpty);
    });

    test('changing a lock inside the file is noticed', () async {
      final f = await file('secret-one', generateRecoveryKey());
      final at = latin1.decode(f).indexOf('"locks"') + 30;
      f[at] = f[at] == 0x41 ? 0x42 : 0x41;
      await expectLater(BackupCodec.decode(f, 'secret-one'), throwsA(isA<BackupException>()));
    });
  });

  test('weak export passwords are refused and generated ones pass', () {
    for (final p in ['1234', '19901225', 'password', 'aaaaaaaaaaaaaaaa', '0911223344', 'short-1A!', 'የይለፍ ቃል የይለፍ ቃል']) {
      expect(exportPasswordOk(p), isFalse, reason: p);
    }
    for (final p in [_pw, 'river lamp goat window', generateRecoveryKey()]) {
      expect(exportPasswordOk(p), isTrue, reason: p);
    }
  });

  group('locked PDF', () {
    test('nothing readable is left and an unexpected layout is refused', () async {
      final locked = latin1.decode(await lockPdf(_pdf(), _pw));
      for (final s in ['CBE', '1,234.50', 'Title (', '4B69']) {
        expect(locked.contains(s), isFalse, reason: s);
      }
      expect(locked, contains('/Encrypt'));
      expect(locked, contains('/CFM/AESV3'));
      for (final bad in [_pdf(length: '40'), _pdf(extra: 'junk\n'), latin1.encode('hello')]) {
        await expectLater(lockPdf(bad, _pw), throwsA(isA<FormatException>()));
      }
    });

    test('a stream length kept in its own object is followed', () async {
      final locked = latin1.decode(await lockPdf(_pdf(length: '6 0 R', extra: '6 0 obj\n44\nendobj\n'), _pw));
      expect(locked, contains('/Length 64'));
    });
  });

  test('locked zip: hides the contents and has the AES-256 markers', () async {
    final data = utf8.encode('date,amount\n' * 500);
    final z = await lockedZip('kise.csv', data, _pw);
    expect(latin1.decode(z).contains('date,amount'), isFalse);
    expect(ByteData.sublistView(z).getUint16(8, Endian.little), 99);
    // Extra field: AE-2, strength 3 (AES-256), deflate.
    expect(z.sublist(30 + 8, 30 + 8 + 11), [0x01, 0x99, 7, 0, 2, 0, 0x41, 0x45, 3, 8, 0]);
    expect(await lockedZip('kise.csv', data, _pw), isNot(z), reason: 'random salt');
  });

  test('locked Excel: an Office container with nothing of the workbook in it', () async {
    final book = storedZip({'xl/workbook.xml': utf8.encode('CBE 1,234.50')});
    final x = await lockXlsx(book, _pw);
    expect(x.sublist(0, 8), [0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1]);
    expect(latin1.decode(x).contains('CBE'), isFalse);
    expect(latin1.decode(x), contains('spinCount="100000"'));
    expect(x.length % 512, 0);
  });
}
