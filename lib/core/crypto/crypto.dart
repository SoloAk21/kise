/// Small, audited building blocks: CSPRNG bytes, Argon2id key derivation and
/// AES-256-GCM sealing. Everything else in the app uses only these functions.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class KdfParams {
  const KdfParams({required this.memoryKiB, required this.iterations, required this.parallelism});

  /// OWASP 2024 Argon2id baseline is m=19 MiB, t=2, p=1. We use more memory.
  static const standard = KdfParams(memoryKiB: 65536, iterations: 2, parallelism: 1);

  /// Fast parameters for unit tests only.
  static const testing = KdfParams(memoryKiB: 1024, iterations: 1, parallelism: 1);

  final int memoryKiB;
  final int iterations;
  final int parallelism;

  /// Bounds accepted when reading a file, so a hostile header cannot make the
  /// phone allocate gigabytes or spin for hours.
  bool get isSane =>
      memoryKiB >= 1024 &&
      memoryKiB <= 262144 &&
      iterations >= 1 &&
      iterations <= 20 &&
      parallelism >= 1 &&
      parallelism <= 8;

  Map<String, int> toJson() => {'m': memoryKiB, 't': iterations, 'p': parallelism};

  static KdfParams fromJson(Map<String, dynamic> j) => KdfParams(
    memoryKiB: (j['m'] as num).toInt(),
    iterations: (j['t'] as num).toInt(),
    parallelism: (j['p'] as num).toInt(),
  );
}

final Random _rng = Random.secure();

Uint8List randomBytes(int n) => Uint8List.fromList(List<int>.generate(n, (_) => _rng.nextInt(256)));

/// Derives a 256-bit key from [passphrase] with Argon2id.
Future<SecretKey> deriveKey(String passphrase, List<int> salt, KdfParams p) {
  final algo = Argon2id(parallelism: p.parallelism, memory: p.memoryKiB, iterations: p.iterations, hashLength: 32);
  return algo.deriveKey(secretKey: SecretKey(utf8.encode(passphrase)), nonce: salt);
}

final AesGcm _aes = AesGcm.with256bits();

/// Returns nonce(12) || ciphertext || tag(16).
Future<Uint8List> seal(SecretKey key, List<int> plain, {List<int> aad = const []}) async {
  final nonce = randomBytes(12);
  final box = await _aes.encrypt(plain, secretKey: key, nonce: nonce, aad: aad);
  return Uint8List.fromList([...nonce, ...box.cipherText, ...box.mac.bytes]);
}

/// Opens [sealed] produced by [seal]; throws [SecretBoxAuthenticationError] if
/// the key is wrong or any byte was changed.
Future<Uint8List> open(SecretKey key, List<int> sealed, {List<int> aad = const []}) async {
  if (sealed.length < 28) throw SecretBoxAuthenticationError();
  final nonce = sealed.sublist(0, 12);
  final mac = Mac(sealed.sublist(sealed.length - 16));
  final ct = sealed.sublist(12, sealed.length - 16);
  final plain = await _aes.decrypt(
    SecretBox(ct, nonce: nonce, mac: mac),
    secretKey: key,
    aad: aad,
  );
  return Uint8List.fromList(plain);
}

/// A random passphrase of [words] groups from an unambiguous alphabet, e.g.
/// `K7QM-2XRD-HP9W-4NFA-T3CE-ZV8B` (about 124 bits for 6 groups).
String generateRecoveryKey({int groups = 6}) {
  const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final parts = <String>[];
  for (var g = 0; g < groups; g++) {
    parts.add(String.fromCharCodes(List.generate(4, (_) => alphabet.codeUnitAt(_rng.nextInt(alphabet.length)))));
  }
  return parts.join('-');
}

/// Rough passphrase strength in bits, used for the strength meter.
double estimateBits(String p) {
  if (p.isEmpty) return 0;
  var pool = 0;
  if (RegExp('[a-z]').hasMatch(p)) pool += 26;
  if (RegExp('[A-Z]').hasMatch(p)) pool += 26;
  if (RegExp('[0-9]').hasMatch(p)) pool += 10;
  if (RegExp(r'[^a-zA-Z0-9]').hasMatch(p)) pool += 33;
  final unique = p.split('').toSet().length;
  final effectiveLen = (p.length + unique) / 2;
  return effectiveLen * (log(pool == 0 ? 1 : pool) / ln2);
}

/// Overwrites key material with zeros. Read-only views (some platform and library buffers) cannot be
/// cleared; they are skipped rather than letting a lock or erase fail half-way.
void wipe(List<int> bytes) {
  try {
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = 0;
    }
  } on UnsupportedError {
    // Read-only view: nothing we can do from Dart.
  }
}
