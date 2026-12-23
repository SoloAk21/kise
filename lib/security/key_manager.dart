/// Creates, stores and unlocks the database key K_db. See docs/03-architecture.md §3.4.
///
/// Stored on disk (app-private file, next to the database):
///   device mode:     wrapped = Keystore(K_db)
///   passphrase mode: wrapped = Keystore(AES-GCM(Argon2id(passphrase), K_db))
/// K_db itself is never written to disk.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../core/crypto/crypto.dart';

enum ProtectionMode { device, passphrase }

/// Wraps/unwraps bytes with a hardware-held key. Real implementation calls the
/// Android Keystore; tests use a fake.
abstract class KeyWrapper {
  Future<Uint8List> wrap(Uint8List data);
  Future<Uint8List> unwrap(Uint8List data);
  Future<void> reset();
}

class WrongPassphraseException implements Exception {}

/// Argon2id in a background isolate so the UI keeps drawing.
Future<Uint8List> deriveKeyBytes(String passphrase, List<int> salt, KdfParams p) => Isolate.run(() async {
      final k = await deriveKey(passphrase, salt, p);
      return Uint8List.fromList(await k.extractBytes());
    });

class KeyFile {
  KeyFile({required this.mode, required this.wrapped, this.salt, this.kdf, this.appLock = false,
      this.secureWindow = true, this.lang, this.theme});

  ProtectionMode mode;
  Uint8List wrapped;
  Uint8List? salt;
  KdfParams? kdf;
  bool appLock;
  bool secureWindow;
  String? lang;

  /// 'light' or 'dark'; null follows the phone. Kept here (not in the database) so the lock screen uses it.
  String? theme;

  Map<String, dynamic> toJson() => {
        'v': 1,
        'mode': mode.name,
        'wrapped': base64Encode(wrapped),
        if (salt != null) 'salt': base64Encode(salt!),
        if (kdf != null) 'kdf': kdf!.toJson(),
        'appLock': appLock,
        'secureWindow': secureWindow,
        if (lang != null) 'lang': lang,
        if (theme != null) 'theme': theme,
      };

  static KeyFile fromJson(Map<String, dynamic> j) => KeyFile(
        mode: ProtectionMode.values.byName(j['mode'] as String),
        wrapped: base64Decode(j['wrapped'] as String),
        salt: j['salt'] == null ? null : base64Decode(j['salt'] as String),
        kdf: j['kdf'] == null ? null : KdfParams.fromJson(j['kdf'] as Map<String, dynamic>),
        appLock: j['appLock'] as bool? ?? false,
        secureWindow: j['secureWindow'] as bool? ?? true,
        lang: j['lang'] as String?,
        theme: j['theme'] as String?,
      );
}

class KeyManager {
  KeyManager(this.wrapper, this.file, {this.kdf = KdfParams.standard});

  final KeyWrapper wrapper;
  final File file;
  final KdfParams kdf;

  KeyFile? _cache;

  bool get exists => file.existsSync();

  KeyFile load() => _cache ??= KeyFile.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, dynamic>);

  /// The key file, or null when it is missing or damaged.
  KeyFile? tryLoad() {
    try {
      return load();
    } catch (_) {
      return null;
    }
  }

  void _save(KeyFile k) {
    final tmp = File('${file.path}.tmp');
    tmp.writeAsStringSync(jsonEncode(k.toJson()), flush: true);
    tmp.renameSync(file.path); // Atomic replace.
    _cache = k;
  }

  void savePrefs({bool? appLock, bool? secureWindow, String? lang, String? theme}) {
    final k = load();
    if (lang != null) k.lang = lang.isEmpty ? null : lang;
    if (theme != null) k.theme = theme.isEmpty || theme == 'system' ? null : theme;
    if (appLock != null) k.appLock = appLock;
    if (secureWindow != null) k.secureWindow = secureWindow;
    _save(k);
  }

  /// First run: makes a fresh K_db and stores it wrapped. Returns K_db.
  Future<Uint8List> create({String? passphrase, bool appLock = false, String? lang}) async {
    final dbKey = randomBytes(32);
    await _store(dbKey, passphrase, appLock: appLock, secureWindow: true);
    if (lang != null) savePrefs(lang: lang);
    return dbKey;
  }

  Future<void> _store(Uint8List dbKey, String? passphrase, {required bool appLock, required bool secureWindow}) async {
    if (passphrase == null) {
      _save(KeyFile(mode: ProtectionMode.device, wrapped: await wrapper.wrap(dbKey), appLock: appLock,
          secureWindow: secureWindow));
    } else {
      final salt = randomBytes(16);
      final kek = await deriveKeyBytes(passphrase, salt, kdf);
      final inner = await seal(SecretKey(kek), dbKey);
      wipe(kek);
      _save(KeyFile(mode: ProtectionMode.passphrase, wrapped: await wrapper.wrap(inner), salt: salt, kdf: kdf,
          appLock: appLock, secureWindow: secureWindow));
    }
  }

  /// Returns K_db. Throws [WrongPassphraseException] in passphrase mode on a bad passphrase.
  Future<Uint8List> unlock({String? passphrase}) async {
    final k = load();
    final unwrapped = await wrapper.unwrap(k.wrapped);
    if (k.mode == ProtectionMode.device) return unwrapped;
    if (passphrase == null) throw WrongPassphraseException();
    final kek = await deriveKeyBytes(passphrase, k.salt!, k.kdf!);
    try {
      return await open(SecretKey(kek), unwrapped);
    } on SecretBoxAuthenticationError {
      throw WrongPassphraseException();
    } finally {
      wipe(kek);
    }
  }

  /// Switches mode or changes the passphrase. Needs the current K_db (app unlocked).
  Future<void> rewrap(Uint8List dbKey, {String? newPassphrase}) async {
    final k = load();
    await _store(dbKey, newPassphrase, appLock: k.appLock, secureWindow: k.secureWindow);
    savePrefs(lang: k.lang ?? '', theme: k.theme ?? '');
  }

  Future<void> destroy() async {
    if (file.existsSync()) file.deleteSync();
    _cache = null;
    await wrapper.reset();
  }
}
