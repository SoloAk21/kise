import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/backup/backup_codec.dart';
import 'package:kise/core/crypto/crypto.dart';

void main() {
  test('wipe zeroes a key and tolerates read-only buffers', () {
    final k = Uint8List.fromList([1, 2, 3]);
    wipe(k);
    expect(k, [0, 0, 0]);
    expect(() => wipe(Uint8List.fromList([4, 5]).asUnmodifiableView()), returnsNormally);
  });

  final snapshot = {
    'format': 'kise-snapshot',
    'schema': 1,
    'tables': {
      'transactions': [
        {'id': 1, 'amount': 400.0, 'counterparty': 'Almaz Tesfaye', 'raw': 'You have transferred ETB 400'},
      ],
    },
  };

  test('round trip with the right passphrase', () async {
    final file = await BackupCodec.encode(snapshot, 'correct horse battery', kdf: KdfParams.testing);
    final back = await BackupCodec.decode(file, 'correct horse battery');
    expect(back, snapshot);
  });

  test('ciphertext does not contain the data', () async {
    final file = await BackupCodec.encode(snapshot, 'correct horse battery', kdf: KdfParams.testing);
    final text = latin1.decode(file, allowInvalid: true);
    expect(text.contains('Almaz'), isFalse);
    expect(text.contains('transferred'), isFalse);
    expect(text.startsWith('KISEBK01'), isTrue);
  });

  test('wrong passphrase fails', () async {
    final file = await BackupCodec.encode(snapshot, 'correct horse battery', kdf: KdfParams.testing);
    expect(
      () => BackupCodec.decode(file, 'wrong horse battery'),
      throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.wrongPassphraseOrDamaged)),
    );
  });

  test('every flipped byte is detected', () async {
    final file = await BackupCodec.encode(snapshot, 'pw-0123456789', kdf: KdfParams.testing);
    // Flip one byte in the header, in the nonce and in the ciphertext/tag.
    for (final pos in [20, file.length - 40, file.length - 1]) {
      final copy = Uint8List.fromList(file);
      copy[pos] ^= 0x01;
      await expectLater(BackupCodec.decode(copy, 'pw-0123456789'), throwsA(isA<BackupException>()));
    }
  });

  test('two backups of the same data differ (random salt and nonce)', () async {
    final a = await BackupCodec.encode(snapshot, 'pw-0123456789', kdf: KdfParams.testing);
    final b = await BackupCodec.encode(snapshot, 'pw-0123456789', kdf: KdfParams.testing);
    expect(a, isNot(equals(b)));
  });

  test('not a backup', () {
    expect(() => BackupCodec.inspect(Uint8List.fromList(utf8.encode('hello world, not a backup'))),
        throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.notABackup)));
  });

  test('hostile KDF parameters are refused before any work', () async {
    final file = await BackupCodec.encode(snapshot, 'pw-0123456789', kdf: KdfParams.testing);
    // Rewrite the header to ask for 4 GiB of memory and fix up the length prefix.
    final huge = latin1.decode(file).replaceFirst('"m":1024', '"m":4194304');
    final bytes = Uint8List.fromList(latin1.encode(huge));
    final len = ByteData.sublistView(bytes, 8, 12);
    len.setUint32(0, len.getUint32(0) + 3);
    expect(() => BackupCodec.inspect(bytes),
        throwsA(isA<BackupException>().having((e) => e.error, 'error', BackupError.badParameters)));
  });

  test('header is readable before the passphrase', () async {
    final when = DateTime.utc(2026, 12, 14, 12);
    final file = await BackupCodec.encode(snapshot, 'pw-0123456789', kdf: KdfParams.testing, now: when);
    final info = BackupCodec.inspect(file);
    expect(info.created, when);
    expect(info.kdf.memoryKiB, 1024);
  });

  test('auto backups made with a stored key open with the passphrase', () async {
    final salt = randomBytes(16);
    final key = await deriveKey('auto-pass-123', salt, KdfParams.testing);
    final file = await BackupCodec.encodeWithKey(
        snapshot, Uint8List.fromList(await key.extractBytes()), salt, KdfParams.testing);
    expect(await BackupCodec.decode(file, 'auto-pass-123'), snapshot);
  });

  test('recovery key format and strength meter', () {
    final k = generateRecoveryKey();
    expect(RegExp(r'^([A-Z2-9]{4}-){5}[A-Z2-9]{4}$').hasMatch(k), isTrue);
    expect(estimateBits('abc'), lessThan(45));
    expect(estimateBits(k), greaterThan(70));
  });
}
