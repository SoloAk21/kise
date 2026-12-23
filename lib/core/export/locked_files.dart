/// Exports locked with a password, in formats other programs open: a PDF that asks for its password
/// (AES-256, ISO 32000-2 revision 6), an Excel workbook with Excel's own password (agile AES-256) and
/// a zip with AES-256 (WinZip AE-2) for CSV and JSON.
///
/// The formats fix how a password becomes a key, and the zip one is quick to guess at, so the
/// password itself has to be strong: see [exportPasswordOk].
library;

import 'dart:convert';
import 'dart:io' show ZLibEncoder, zlib;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../crypto/crypto.dart';

const minExportPassword = 12;
const minExportBits = 60.0;

/// Programs disagree on how to write other letters as bytes, so only keyboard English is safe.
bool exportPasswordLetters(String p) => RegExp(r'^[ -~]*$').hasMatch(p);

bool exportPasswordOk(String p) =>
    p.length >= minExportPassword && exportPasswordLetters(p) && estimateBits(p) >= minExportBits;

const _sha256 = DartSha256(), _sha384 = DartSha384(), _sha512 = DartSha512();

Future<Uint8List> _cbc(List<int> key, List<int> iv, List<int> data, {bool pad = false}) async {
  final p = pad ? PaddingAlgorithm.pkcs7 : PaddingAlgorithm.zero;
  final aes = key.length == 16
      ? AesCbc.with128bits(macAlgorithm: MacAlgorithm.empty, paddingAlgorithm: p)
      : AesCbc.with256bits(macAlgorithm: MacAlgorithm.empty, paddingAlgorithm: p);
  final box = await aes.encrypt(data, secretKey: SecretKey(key), nonce: iv);
  return Uint8List.fromList(box.cipherText);
}

// ------------------------------------------------------------------ PDF

/// Locks a finished PDF: every string and stream is encrypted, and it opens only with [password].
/// Throws a [FormatException] when the file isn't laid out as expected; nothing is ever half locked.
Future<Uint8List> lockPdf(Uint8List pdf, String password) => _PdfLocker(pdf, randomBytes(32)).lock(password);

class _PdfLocker {
  _PdfLocker(this.b, this.key) : text = latin1.decode(b);
  final Uint8List b;
  final Uint8List key;
  final String text;
  int p = 0;

  Future<Uint8List> lock(String password) async {
    final out = BytesBuilder()..add(latin1.encode('%PDF-2.0\n%\u00e2\u00e3\u00cf\u00d3\n'));
    // Object number -> (type, offset or container, generation or index), as in a cross-reference stream.
    final places = <int, (int, int, int)>{};
    String? trailer;
    final start = RegExp(r'%PDF-\d\.\d').firstMatch(text);
    if (start == null) throw const FormatException('Not a PDF');
    p = start.end;
    while (true) {
      _space();
      if (p >= b.length) break;
      final m = RegExp(r'(\d+)\s+(\d+)\s+obj').matchAsPrefix(text, p);
      if (m == null) {
        if (text.startsWith('xref', p)) {
          p = text.indexOf('trailer', p);
          if (p < 0) throw const FormatException('No trailer');
          p += 7;
          _space();
          final from = p;
          await _value(null);
          trailer = text.substring(from, p);
        } else if (text.startsWith('startxref', p)) {
          p = RegExp(r'startxref\s+\d+').matchAsPrefix(text, p)!.end;
        } else {
          throw FormatException('Unexpected PDF content', null, p);
        }
        continue;
      }
      final id = int.parse(m[1]!), gen = int.parse(m[2]!);
      p = m.end;
      _space();
      final from = p;
      final body = BytesBuilder();
      await _value(body);
      final head = text.substring(from, p);
      _space();
      if (!text.startsWith('stream', p)) {
        _expect('endobj');
        places[id] = (1, out.length, gen);
        out
          ..add(ascii.encode('$id $gen obj\n'))
          ..add(body.takeBytes())
          ..add(ascii.encode('\nendobj\n'));
        continue;
      }
      p += 6;
      if (b[p] == 13) p++;
      if (b[p] == 10) p++;
      final length = _lengthOf(head);
      final data = Uint8List.sublistView(b, p, p + length);
      p += length;
      _space();
      _expect('endstream');
      _space();
      _expect('endobj');
      final next = p;
      if (RegExp(r'/Type\s*/XRef\b').hasMatch(head)) {
        trailer = head; // A new cross-reference table is written at the end.
        continue;
      }
      if (RegExp(r'/Type\s*/ObjStm\b').hasMatch(head)) _packed(id, head, data, places);
      final iv = randomBytes(16);
      final sealed = [...iv, ...await _cbc(key, iv, data, pad: true)];
      // The dictionary again, with the new length.
      p = from;
      final dict = BytesBuilder();
      await _value(dict, length: sealed.length);
      p = next;
      places[id] = (1, out.length, gen);
      out
        ..add(ascii.encode('$id $gen obj\n'))
        ..add(dict.takeBytes())
        ..add(ascii.encode('\nstream\n'))
        ..add(sealed)
        ..add(ascii.encode('\nendstream\nendobj\n'));
    }
    final root = RegExp(r'/Root\s+(\d+\s+\d+\s+R)').firstMatch(trailer ?? '');
    if (root == null) throw const FormatException('No document root');
    final info = RegExp(r'/Info\s+(\d+\s+\d+\s+R)').firstMatch(trailer!);

    final last = places.keys.reduce((a, b) => a > b ? a : b);
    final encryptId = last + 1, xrefId = last + 2;
    places[encryptId] = (1, out.length, 0);
    out.add(ascii.encode('$encryptId 0 obj\n${await _encryptDict(password)}\nendobj\n'));
    final xrefAt = out.length;
    places[xrefId] = (1, xrefAt, 0);
    final rows = BytesBuilder();
    for (var i = 0; i <= xrefId; i++) {
      final (type, a, c) = places[i] ?? (0, 0, i == 0 ? 65535 : 0);
      rows.add([type, a >> 24 & 255, a >> 16 & 255, a >> 8 & 255, a & 255, c >> 8 & 255, c & 255]);
    }
    final id = _hex(randomBytes(16));
    out
      ..add(ascii.encode('$xrefId 0 obj\n<</Type/XRef/Size ${xrefId + 1}/W[1 4 2]/Root ${root[1]}'
          '${info == null ? '' : '/Info ${info[1]}'}/Encrypt $encryptId 0 R/ID[<$id><$id>]'
          '/Length ${rows.length}>>\nstream\n'))
      ..add(rows.takeBytes())
      ..add(ascii.encode('\nendstream\nendobj\nstartxref\n$xrefAt\n%%EOF\n'));
    return out.takeBytes();
  }

  /// Objects kept inside an object stream: they are encrypted with it, but must be listed.
  void _packed(int container, String head, Uint8List data, Map<int, (int, int, int)> places) {
    if (RegExp(r'/Filter').hasMatch(head) && !RegExp(r'/Filter\s*\[?\s*/FlateDecode').hasMatch(head)) {
      throw const FormatException('Unknown object stream filter');
    }
    final plain = head.contains('/Filter') ? zlib.decode(data) : data;
    final n = int.parse(RegExp(r'/N\s+(\d+)').firstMatch(head)![1]!);
    final numbers = RegExp(r'\d+').allMatches(latin1.decode(plain)).take(n * 2).map((m) => int.parse(m[0]!)).toList();
    for (var i = 0; i < n; i++) {
      places[numbers[i * 2]] = (2, container, i);
    }
  }

  int _lengthOf(String head) {
    final m = RegExp(r'/Length\s+(\d+)(\s+\d+\s+R)?').firstMatch(head);
    if (m == null) throw const FormatException('Stream without a length');
    if (m[2] == null) return int.parse(m[1]!);
    final o = RegExp('(?:^|[\\r\\n])${m[1]}\\s+\\d+\\s+obj\\s+(\\d+)\\s+endobj').firstMatch(text);
    if (o == null) throw const FormatException('Stream length not found');
    return int.parse(o[1]!);
  }

  void _expect(String word) {
    if (!text.startsWith(word, p)) throw FormatException('Expected $word', null, p);
    p += word.length;
  }

  void _space() {
    while (p < b.length) {
      final c = b[p];
      if (c == 0x25) {
        while (p < b.length && b[p] != 10 && b[p] != 13) {
          p++;
        }
      } else if (c == 0 || c == 9 || c == 10 || c == 12 || c == 13 || c == 32) {
        p++;
      } else {
        return;
      }
    }
  }

  static final _token = RegExp(r'/[^\s()<>\[\]{}/%]*|[^\s()<>\[\]{}/%]+');

  /// Copies one value to [out] with its strings encrypted. [length] replaces the outermost /Length.
  Future<void> _value(BytesBuilder? out, {int? length}) async {
    var depth = 0;
    do {
      _space();
      if (p >= b.length) throw const FormatException('PDF ends early');
      if (text.startsWith('<<', p) || text.startsWith('>>', p)) {
        depth += b[p] == 0x3c ? 1 : -1;
        out?.add([b[p], b[p]]);
        p += 2;
      } else if (b[p] == 0x5b || b[p] == 0x5d) {
        depth += b[p] == 0x5b ? 1 : -1;
        out?.addByte(b[p]);
        p++;
      } else if (b[p] == 0x28 || b[p] == 0x3c) {
        final s = b[p] == 0x28 ? _literal() : _hexString();
        if (out != null) {
          final iv = randomBytes(16);
          out.add(ascii.encode('<${_hex([...iv, ...await _cbc(key, iv, s, pad: true)])}>'));
        }
      } else {
        final m = _token.matchAsPrefix(text, p);
        if (m == null) throw FormatException('Unexpected PDF content', null, p);
        p = m.end;
        out?.add(latin1.encode(' ${m[0]}'));
        if (length != null && depth == 1 && m[0] == '/Length') {
          p = RegExp(r'\s*\d+(\s+\d+\s+R)?').matchAsPrefix(text, p)!.end;
          out?.add(ascii.encode(' $length'));
        }
        // "12 0 R" on its own is one value; inside a container the parts are simply copied.
      }
    } while (depth > 0);
  }

  List<int> _literal() {
    final s = <int>[];
    var nested = 1;
    p++;
    while (true) {
      final c = b[p++];
      if (c == 0x5c) {
        final e = b[p++];
        final octal = RegExp('[0-7]{1,3}').matchAsPrefix(text, p - 1);
        if (octal != null) {
          s.add(int.parse(octal[0]!, radix: 8) & 255);
          p = octal.end;
        } else if (e == 13 || e == 10) {
          if (e == 13 && b[p] == 10) p++;
        } else {
          s.add(const {0x6e: 10, 0x72: 13, 0x74: 9, 0x62: 8, 0x66: 12}[e] ?? e);
        }
        continue;
      }
      if (c == 0x28) nested++;
      if (c == 0x29 && --nested == 0) return s;
      s.add(c);
    }
  }

  List<int> _hexString() {
    final end = text.indexOf('>', p);
    var h = text.substring(p + 1, end).replaceAll(RegExp(r'\s'), '');
    p = end + 1;
    if (h.length.isOdd) h += '0';
    return [for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)];
  }

  Future<String> _encryptDict(String password) async {
    final pw = utf8.encode(password);
    // Nobody needs the "owner" password, which could lift print limits: there are none. It is random.
    final owner = randomBytes(24);
    final us = randomBytes(16), os = randomBytes(16);
    final zero = Uint8List(16);
    final u = [...await _hash(pw, us.sublist(0, 8), const []), ...us];
    final ue = await _cbc(await _hash(pw, us.sublist(8), const []), zero, key);
    final o = [...await _hash(owner, os.sublist(0, 8), u), ...os];
    final oe = await _cbc(await _hash(owner, os.sublist(8), u), zero, key);
    final perms = await _cbc(key, zero, [
      0xfc, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x54, 0x61, 0x64, 0x62, ...randomBytes(4), //
    ]);
    return '<</Filter/Standard/V 5/R 6/Length 256/P -4/U<${_hex(u)}>/UE<${_hex(ue)}>/O<${_hex(o)}>/OE<${_hex(oe)}>'
        '/Perms<${_hex(perms)}>/CF<</StdCF<</CFM/AESV3/AuthEvent/DocOpen/Length 32>>>>/StmF/StdCF/StrF/StdCF>>';
  }

  /// Algorithm 2.B of ISO 32000-2: the slow password hash.
  static Future<List<int>> _hash(List<int> password, List<int> salt, List<int> u) async {
    var k = _sha256.hashSync([...password, ...salt, ...u]).bytes;
    for (var i = 0; ; i++) {
      final once = [...password, ...k, ...u];
      final block = BytesBuilder(copy: false);
      for (var j = 0; j < 64; j++) {
        block.add(once);
      }
      final e = await _cbc(k.sublist(0, 16), k.sublist(16, 32), block.takeBytes());
      final r = e.take(16).fold(0, (a, c) => a + c) % 3;
      k = (r == 0 ? _sha256.hashSync(e) : r == 1 ? _sha384.hashSync(e) : _sha512.hashSync(e)).bytes;
      if (i >= 63 && e.last <= i - 31) return k.sublist(0, 32);
    }
  }
}

String _hex(List<int> v) => [for (final x in v) x.toRadixString(16).padLeft(2, '0')].join();

// ------------------------------------------------------------------ zip

/// A zip with one file, encrypted with AES-256 (WinZip AE-2). Opens in 7-Zip, WinRAR and ZArchiver.
Future<Uint8List> lockedZip(String name, List<int> data, String password, {DateTime? now}) async {
  final t = now ?? DateTime.now();
  final time = t.hour << 11 | t.minute << 5 | t.second ~/ 2;
  final date = (t.year - 1980) << 9 | t.month << 5 | t.day;
  final plain = ZLibEncoder(raw: true, level: 9).convert(data);
  final salt = randomBytes(16);
  final derived = await (await Pbkdf2(macAlgorithm: Hmac.sha1(), iterations: 1000, bits: 66 * 8)
          .deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt))
      .extractBytes();
  final cipher = await _littleEndianCtr(derived.sublist(0, 32), plain);
  final mac = (await Hmac.sha1().calculateMac(cipher, secretKey: SecretKey(derived.sublist(32, 64)))).bytes;
  final body = [...salt, ...derived.sublist(64), ...cipher, ...mac.take(10)];

  final n = utf8.encode(name);
  const extra = [0x01, 0x99, 7, 0, 2, 0, 0x41, 0x45, 3, 8, 0];
  // From "version needed" to "extra length": the same in both headers. The checksum stays 0, because
  // the real one would tell something about the contents.
  final common = [
    ..._le(51, 2), ..._le(0x801, 2), ..._le(99, 2), ..._le(time, 2), ..._le(date, 2), ..._le(0, 4),
    ..._le(body.length, 4), ..._le(data.length, 4), ..._le(n.length, 2), ..._le(extra.length, 2), //
  ];
  final local = [..._le(0x04034b50, 4), ...common, ...n, ...extra, ...body];
  final central = [
    ..._le(0x02014b50, 4), ..._le(51, 2), ...common, ..._le(0, 2), ..._le(0, 2), ..._le(0, 2), ..._le(0, 4),
    ..._le(0, 4), ...n, ...extra, //
  ];
  return Uint8List.fromList([
    ...local, ...central,
    ..._le(0x06054b50, 4), ..._le(0, 4), ..._le(1, 2), ..._le(1, 2), ..._le(central.length, 4),
    ..._le(local.length, 4), ..._le(0, 2), //
  ]);
}

List<int> _le(int v, int bytes) => [for (var i = 0; i < bytes; i++) v >> (8 * i) & 255];

/// Zip counts its AES blocks from the low byte up, unlike the usual counter mode, so each block of
/// the key stream is made on its own.
Future<Uint8List> _littleEndianCtr(List<int> key, List<int> data) async {
  final out = Uint8List.fromList(data);
  final aes = AesCbc.with256bits(macAlgorithm: MacAlgorithm.empty, paddingAlgorithm: PaddingAlgorithm.zero);
  final k = SecretKey(key), zero = Uint8List(16);
  for (var i = 0; i < out.length; i += 16) {
    final s = (await aes.encrypt([..._le(i ~/ 16 + 1, 8), 0, 0, 0, 0, 0, 0, 0, 0], secretKey: k, nonce: zero)).cipherText;
    for (var j = i; j < i + 16 && j < out.length; j++) {
      out[j] ^= s[j - i];
    }
  }
  return out;
}

// ------------------------------------------------------------------ Excel

/// Locks an .xlsx with Excel's own password protection (ECMA-376 agile encryption: AES-256, 100,000
/// rounds of SHA-512). Excel, WPS Office and LibreOffice ask for the password when it is opened.
Future<Uint8List> lockXlsx(Uint8List xlsx, String password) async {
  final key = randomBytes(32), dataSalt = randomBytes(16), pwSalt = randomBytes(16);

  final package = BytesBuilder()..add(_le(xlsx.length, 8));
  for (var i = 0; i * 4096 < xlsx.length; i++) {
    final end = (i + 1) * 4096;
    final iv = _sha512.hashSync([...dataSalt, ..._le(i, 4)]).bytes.sublist(0, 16);
    package.add(await _cbc(key, iv, Uint8List.sublistView(xlsx, i * 4096, end < xlsx.length ? end : xlsx.length)));
  }
  // A stream under 4096 bytes would need a second table in the container; its real size is stored in it.
  if (package.length < 4104) package.add(Uint8List(4104 - package.length));
  final sealed = package.takeBytes();

  final hmacKey = randomBytes(64);
  final hmac = (await Hmac.sha512().calculateMac(sealed, secretKey: SecretKey(hmacKey))).bytes;
  Future<String> withKey(List<int> block, List<int> value) async =>
      base64Encode(await _cbc(key, _sha512.hashSync([...dataSalt, ...block]).bytes.sublist(0, 16), value));

  var h = _sha512.hashSync([...pwSalt, for (final c in password.codeUnits) ..._le(c, 2)]).bytes;
  final buffer = Uint8List(68);
  for (var i = 0; i < 100000; i++) {
    ByteData.sublistView(buffer).setUint32(0, i, Endian.little);
    buffer.setRange(4, 68, h);
    h = _sha512.hashSync(buffer).bytes;
  }
  Future<String> withPassword(List<int> block, List<int> value) async =>
      base64Encode(await _cbc(_sha512.hashSync([...h, ...block]).bytes.sublist(0, 32), pwSalt, value));

  final verifier = randomBytes(16);
  const settings = 'blockSize="16" keyBits="256" hashSize="64" cipherAlgorithm="AES" '
      'cipherChaining="ChainingModeCBC" hashAlgorithm="SHA512"';
  final xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\r\n'
      '<encryption xmlns="http://schemas.microsoft.com/office/2006/encryption" '
      'xmlns:p="http://schemas.microsoft.com/office/2006/keyEncryptor/password">'
      '<keyData saltSize="16" $settings saltValue="${base64Encode(dataSalt)}"/>'
      '<dataIntegrity encryptedHmacKey="${await withKey(const [0x5f, 0xb2, 0xad, 0x01, 0x0c, 0xb9, 0xe1, 0xf6], hmacKey)}" '
      'encryptedHmacValue="${await withKey(const [0xa0, 0x67, 0x7f, 0x02, 0xb2, 0x2c, 0x84, 0x33], hmac)}"/>'
      '<keyEncryptors><keyEncryptor uri="http://schemas.microsoft.com/office/2006/keyEncryptor/password">'
      '<p:encryptedKey spinCount="100000" saltSize="16" $settings saltValue="${base64Encode(pwSalt)}" '
      'encryptedVerifierHashInput="${await withPassword(const [0xfe, 0xa7, 0xd2, 0x76, 0x3b, 0x4b, 0x9e, 0x79], verifier)}" '
      'encryptedVerifierHashValue="${await withPassword(const [0xd7, 0xaa, 0x0f, 0x6d, 0x30, 0x61, 0x34, 0x4e], _sha512.hashSync(verifier).bytes)}" '
      'encryptedKeyValue="${await withPassword(const [0x14, 0x6e, 0x0b, 0xe7, 0xab, 0xac, 0xd0, 0xd6], key)}"/>'
      '</keyEncryptor></keyEncryptors></encryption>';
  return _compoundFile(Uint8List.fromList([4, 0, 4, 0, 0x40, 0, 0, 0, ...utf8.encode(xml)]), sealed);
}

/// The old Office container Excel expects around an encrypted workbook, with its two streams.
Uint8List _compoundFile(Uint8List info, Uint8List package) {
  const end = 0xfffffffe, free = 0xffffffff, fatMark = 0xfffffffd, difMark = 0xfffffffc;
  // Spaces after the XML are ignored by readers and keep both streams at 4096 bytes or more.
  final a = info.length >= 4096 ? info : (Uint8List(4096)..fillRange(0, 4096, 0x20)..setAll(0, info));
  final z = package;
  int sectors(int bytes) => (bytes + 511) ~/ 512;

  final data = 1 + sectors(a.length) + sectors(z.length); // Directory first, then the two streams.
  var fats = 0, difs = 0;
  while (true) {
    final f = sectors((data + fats + difs) * 4);
    final d = f <= 109 ? 0 : (f - 109 + 126) ~/ 127;
    if (f == fats && d == difs) break;
    fats = f;
    difs = d;
  }
  final total = data + fats + difs;
  final file = Uint8List(512 * (1 + total));
  final w = ByteData.sublistView(file);
  void u16(int at, int v) => w.setUint16(at, v, Endian.little);
  void u32(int at, int v) => w.setUint32(at, v, Endian.little);

  file.setAll(0, const [0xd0, 0xcf, 0x11, 0xe0, 0xa1, 0xb1, 0x1a, 0xe1]);
  u16(24, 0x3e);
  u16(26, 3);
  u16(28, 0xfffe);
  u16(30, 9);
  u16(32, 6);
  u32(44, fats);
  u32(48, 0);
  u32(56, 4096);
  u32(60, end);
  u32(68, difs == 0 ? end : data + fats);
  u32(72, difs);
  for (var i = 0; i < 109; i++) {
    u32(76 + i * 4, i < fats ? data + i : free);
  }
  for (var d = 0; d < difs; d++) {
    final at = 512 * (1 + data + fats + d);
    for (var i = 0; i < 127; i++) {
      final n = 109 + d * 127 + i;
      u32(at + i * 4, n < fats ? data + n : free);
    }
    u32(at + 508, d + 1 < difs ? data + fats + d + 1 : end);
  }

  final table = 512 * (1 + data);
  for (var i = 0; i < fats * 128; i++) {
    u32(table + i * 4, free);
  }
  void chain(int from, int count) {
    for (var i = 0; i < count; i++) {
      u32(table + (from + i) * 4, i + 1 < count ? from + i + 1 : end);
    }
  }

  final firstInfo = 1, firstPackage = 1 + sectors(a.length);
  chain(0, 1);
  chain(firstInfo, sectors(a.length));
  chain(firstPackage, sectors(z.length));
  for (var i = 0; i < fats + difs; i++) {
    u32(table + (data + i) * 4, i < fats ? fatMark : difMark);
  }

  void entry(int i, String name, int type, {int left = free, int child = free, int color = 1, int first = 0, int size = 0}) {
    final at = 512 + i * 128;
    for (var c = 0; c < name.length; c++) {
      u16(at + c * 2, name.codeUnitAt(c));
    }
    u16(at + 64, name.isEmpty ? 0 : name.length * 2 + 2);
    file[at + 66] = type;
    file[at + 67] = color;
    u32(at + 68, left);
    u32(at + 72, free);
    u32(at + 76, child);
    u32(at + 116, first);
    u32(at + 120, size);
  }

  entry(0, 'Root Entry', 5, child: 1, first: end);
  entry(1, 'EncryptedPackage', 2, left: 2, first: firstPackage, size: z.length);
  entry(2, 'EncryptionInfo', 2, color: 0, first: firstInfo, size: a.length);
  entry(3, '', 0);
  file
    ..setAll(512 * (1 + firstInfo), a)
    ..setAll(512 * (1 + firstPackage), z);
  return file;
}
