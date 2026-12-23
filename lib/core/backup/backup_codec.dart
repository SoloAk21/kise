/// The `.kise` encrypted backup format (version 1). See docs/03-architecture.md.
///
///   "KISEBK01" | u32 header length | header JSON | AES-256-GCM(gzip(snapshot JSON))
///
/// The magic, length and header are authenticated as AAD, so nothing in the
/// file can be changed without the restore failing.
///
/// The key normally comes from the phone's random backup secret. A person who sets a backup password
/// adds "locks" to the header: the same secret sealed once with the password and once with a recovery
/// key ([BackupLock]). Either one opens the file on any phone. Older versions ignore the field.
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

/// The backup secret sealed with something the person knows or wrote down.
class BackupLock {
  const BackupLock(this.kind, this.salt, this.kdf, this.box);

  static const password = 'pw', recovery = 'rk';

  final String kind;
  final Uint8List salt;
  final KdfParams kdf;
  final Uint8List box;

  static Future<BackupLock> seal(String kind, String typed, String secret, {KdfParams kdf = KdfParams.standard}) async {
    final salt = randomBytes(16);
    final key = await deriveKey(_tidy(kind, typed), salt, kdf);
    return BackupLock(kind, salt, kdf, await _seal(key, utf8.encode(secret), aad: utf8.encode(kind)));
  }

  /// The backup secret, or null when [typed] is not what sealed this lock.
  Future<String?> open(String typed) async {
    try {
      final key = await deriveKey(_tidy(kind, typed), salt, kdf);
      return utf8.decode(await _open(key, box, aad: utf8.encode(kind)));
    } on SecretBoxAuthenticationError {
      return null;
    }
  }

  /// A recovery key is copied from paper: spaces, dashes and small letters don't matter.
  static String _tidy(String kind, String typed) =>
      kind == recovery ? typed.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '') : typed;

  Map<String, dynamic> toJson() => {
    'k': kind,
    's': base64Encode(salt),
    ...kdf.toJson(),
    'b': base64Encode(box),
  };

  static BackupLock fromJson(Map<String, dynamic> j) =>
      BackupLock(j['k'] as String, base64Decode(j['s'] as String), KdfParams.fromJson(j), base64Decode(j['b'] as String));

  /// The locks in a header or a stored setting; damaged or hostile ones are left out.
  static List<BackupLock> listFrom(Object? json) {
    if (json is! List) return const [];
    final out = <BackupLock>[];
    for (final j in json.take(4)) {
      try {
        final l = fromJson(j as Map<String, dynamic>);
        if (l.kdf.isSane) out.add(l);
      } catch (_) {}
    }
    return out;
  }
}

// Inside BackupLock the names seal and open are its own.
const _seal = seal;
const _open = open;

class BackupInfo {
  const BackupInfo(this.created, this.app, this.kdf, [this.locks = const []]);

  /// Ways to open this file besides the phone's own backup key; empty when no password was set.
  final List<BackupLock> locks;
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
    List<BackupLock> locks = const [],
  }) async {
    final salt = randomBytes(16);
    final key = await deriveKey(passphrase, salt, kdf);
    return encodeWithKey(
      snapshot, Uint8List.fromList(await key.extractBytes()), salt, kdf,
      now: now, app: app, locks: locks,
    );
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
    List<BackupLock> locks = const [],
  }) async {
    final header = utf8.encode(
      jsonEncode({
        'v': version,
        'kdf': 'argon2id',
        ...kdf.toJson(),
        'salt': base64Encode(salt),
        'created': (now ?? DateTime.now()).toUtc().toIso8601String(),
        'app': app,
        if (locks.isNotEmpty) 'locks': [for (final l in locks) l.toJson()],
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
      BackupLock.listFrom(h['locks']),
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

  /// The backup secret that opens [file], from its backup password or recovery key; null when
  /// [typed] is neither (or the file has no password).
  static Future<String?> secretFor(Uint8List file, String typed) async {
    for (final lock in inspect(file).locks) {
      final secret = await lock.open(typed);
      if (secret != null) return secret;
    }
    return null;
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
