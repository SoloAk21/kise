import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/crypto/crypto.dart';
import 'package:kise/security/key_manager.dart';

/// Stands in for the Android Keystore: XOR with a secret pad, plus a marker.
class FakeWrapper implements KeyWrapper {
  final pad = randomBytes(64);
  bool wiped = false;
  @override
  Future<Uint8List> wrap(Uint8List d) async => Uint8List.fromList([0xAA, for (var i = 0; i < d.length; i++) d[i] ^ pad[i % 64]]);
  @override
  Future<Uint8List> unwrap(Uint8List d) async {
    if (wiped || d.first != 0xAA) throw StateError('keystore key gone');
    return Uint8List.fromList([for (var i = 1; i < d.length; i++) d[i] ^ pad[(i - 1) % 64]]);
  }

  @override
  Future<void> reset() async => wiped = true;
}

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('kise_keys'));
  tearDown(() => dir.deleteSync(recursive: true));

  KeyManager km(FakeWrapper w) => KeyManager(w, File('${dir.path}/keys.json'), kdf: KdfParams.testing);

  test('device mode: key survives restart, never stored in clear', () async {
    final w = FakeWrapper();
    final key = await km(w).create(appLock: true);
    final onDisk = File('${dir.path}/keys.json').readAsStringSync();
    expect(onDisk.contains(String.fromCharCodes(key)), isFalse);
    final again = await km(w).unlock();
    expect(again, key);
    expect(km(w).load().appLock, isTrue);
  });

  test('passphrase mode needs the passphrase', () async {
    final w = FakeWrapper();
    final key = await km(w).create(passphrase: 'a long passphrase');
    expect(await km(w).unlock(passphrase: 'a long passphrase'), key);
    expect(() => km(w).unlock(passphrase: 'wrong'), throwsA(isA<WrongPassphraseException>()));
    expect(() => km(w).unlock(), throwsA(isA<WrongPassphraseException>()));
  });

  test('switching modes keeps the same database key', () async {
    final w = FakeWrapper();
    final m = km(w);
    final key = await m.create();
    await m.rewrap(key, newPassphrase: 'new passphrase 1');
    expect(m.load().mode, ProtectionMode.passphrase);
    expect(await km(w).unlock(passphrase: 'new passphrase 1'), key);
    await m.rewrap(key);
    expect(await km(w).unlock(), key);
  });

  test('preferences persist and destroy removes everything', () async {
    final w = FakeWrapper();
    final m = km(w);
    await m.create(lang: 'am');
    m.savePrefs(secureWindow: false);
    expect(km(w).load().lang, 'am');
    expect(km(w).load().secureWindow, isFalse);
    await m.destroy();
    expect(m.exists, isFalse);
    expect(w.wiped, isTrue);
  });
}
