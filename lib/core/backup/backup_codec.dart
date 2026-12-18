/// The `.kise` encrypted backup format (version 1). See docs/03-architecture.md.
///
///   "KISEBK01" | u32 header length | header JSON | AES-256-GCM(gzip(snapshot JSON))
///
/// The magic, length and header are authenticated as AAD, so nothing in the
/// file can be changed without the restore failing.
library;

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../crypto/crypto.dart';

enum BackupError { notABackup, unsupportedVersion, badParameters, wrongPassphraseOrDamaged, badContent }

class BackupException implements Exception {
  BackupException(this.error);
  final BackupError error;
  @override
  String toString() => 'BackupException(${error.name})';
}

class BackupInfo {
  const BackupInfo(this.created, this.app, this.kdf);
  final DateTime? created;
  final String app;
  final KdfParams kdf;
}

class BackupCodec {
  static const magic = 'KISEBK01';
  static const version = 1;

  static Future<Uint8List> encode(
    Map<String, dynamic> snapshot,
    String passphrase, {
    KdfParams kdf = KdfParams.standard,
    DateTime? now,
    String app = 'kise',
  }) async {
    final salt = randomBytes(16);
    final key = await deriveKey(passphrase, salt, kdf);
    return encodeWithKey(snapshot, Uint8List.fromList(await key.extractBytes()), salt, kdf, now: now, app: app);
  }

  /// Same file format, with a key derived earlier from the passphrase and [salt].
  /// Used by automatic backups, which run without asking for the passphrase.
  static Future<Uint8List> encodeWithKey(
    Map<String, dynamic> snapshot,
    Uint8List keyBytes,
    Uint8List salt,
    KdfParams kdf, {
    DateTime? now,
    String app = 'kise',
  }) async {
    final header = utf8.encode(
      jsonEncode({
        'v': version,
        'kdf': 'argon2id',
        ...kdf.toJson(),
        'salt': base64Encode(salt),
        'created': (now ?? DateTime.now()).toUtc().toIso8601String(),
        'app': app,
      }),
    );
    final prefix = BytesBuilder()
      ..add(ascii.encode(magic))
      ..add(_u32(header.length))
      ..add(header);
    final aad = prefix.toBytes();
    final key = SecretKey(keyBytes);
    final plain = gzip.encode(utf8.encode(jsonEncode(snapshot)));
    final sealed = await seal(key, plain, aad: aad);
    return Uint8List.fromList([...aad, ...sealed]);
  }

  /// Reads the unencrypted header (to show the date before asking for the passphrase).
  static BackupInfo inspect(Uint8List file) {
    final (h, _) = _split(file);
    return BackupInfo(
      DateTime.tryParse(h['created'] as String? ?? ''),
      h['app'] as String? ?? '',
      KdfParams.fromJson(h),
    );
  }

  static Future<Map<String, dynamic>> decode(Uint8List file, String passphrase) async {
    final (h, headerEnd) = _split(file);
    final kdf = KdfParams.fromJson(h);
    final Uint8List salt;
    try {
      salt = base64Decode(h['salt'] as String);
    } catch (_) {
      throw BackupException(BackupError.badParameters);
    }
    final key = await deriveKey(passphrase, salt, kdf);
    final List<int> plain;
    try {
      plain = await open(key, file.sublist(headerEnd), aad: file.sublist(0, headerEnd));
    } on SecretBoxAuthenticationError {
      throw BackupException(BackupError.wrongPassphraseOrDamaged);
    }
    try {
      final json = jsonDecode(utf8.decode(gzip.decode(plain)));
      if (json is! Map<String, dynamic>) throw const FormatException();
      return json;
    } catch (_) {
      throw BackupException(BackupError.badContent);
    }
  }

  static (Map<String, dynamic>, int) _split(Uint8List file) {
    if (file.length < 12 || ascii.decode(file.sublist(0, 8), allowInvalid: true) != magic) {
      throw BackupException(BackupError.notABackup);
    }
    final len = ByteData.sublistView(file, 8, 12).getUint32(0);
    if (len > 4096 || 12 + len > file.length) throw BackupException(BackupError.notABackup);
    final Map<String, dynamic> h;
    try {
      h = jsonDecode(utf8.decode(file.sublist(12, 12 + len))) as Map<String, dynamic>;
    } catch (_) {
      throw BackupException(BackupError.notABackup);
    }
    if (h['v'] != version) throw BackupException(BackupError.unsupportedVersion);
    if (h['kdf'] != 'argon2id') throw BackupException(BackupError.badParameters);
    try {
      if (!KdfParams.fromJson(h).isSane) throw BackupException(BackupError.badParameters);
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException(BackupError.badParameters);
    }
    return (h, 12 + len);
  }

  static List<int> _u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();
}
