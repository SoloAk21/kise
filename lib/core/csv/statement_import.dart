/// Reads bank and wallet statements that did not come by SMS: CSV and TSV files, Excel (.xlsx)
/// files, and the text lines of a PDF statement (extracted on the phone by Android itself).
///
/// Pure Dart apart from `dart:io`'s zlib for .xlsx. Nothing here touches the database; the
/// repository decides what is new and what duplicates an SMS already stored.
library;

import 'dart:convert';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

import '../model/models.dart';
import '../sms/parser.dart' show textDate, toAmount;

class StatementRow {
  const StatementRow({
    required this.at,
    required this.amount,
    required this.direction,
    this.details,
    this.balance,
    this.reference,
  });
  final DateTime at;
  final double amount;
  final Direction direction;
  final String? details;
  final double? balance;
  final String? reference;
}

// ---------------------------------------------------------------- CSV and TSV

/// Splits delimited text into rows. The delimiter (comma, semicolon or tab) is the one the first
/// lines use most; quoted cells may hold delimiters, quotes ("") and line breaks.
List<List<String>> parseDelimited(String text) {
  if (text.startsWith('﻿')) text = text.substring(1);
  final sample = text.split('\n').take(5).join('\n');
  var delim = ',';
  var best = -1;
  for (final d in [',', ';', '\t']) {
    final n = d.allMatches(sample).length;
    if (n > best) {
      best = n;
      delim = d;
    }
  }
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(c);
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == delim) {
      row.add(cell.toString());
      cell.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      cell.write(c);
    }
  }
  row.add(cell.toString());
  if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
  return rows;
}

// ---------------------------------------------------------------- Excel (.xlsx)

/// Reads the first sheet of an .xlsx file as rows of text. Dates stored as Excel serial numbers
/// come back as ISO dates when their cell has a date style.
List<List<String>> parseXlsx(Uint8List bytes) {
  final files = _unzip(bytes);
  final shared = <String>[];
  final ss = files['xl/sharedStrings.xml'];
  if (ss != null) {
    for (final si in RegExp(r'<si>(.*?)</si>', dotAll: true).allMatches(utf8.decode(ss))) {
      shared.add(RegExp(r'<t[^>]*>(.*?)</t>', dotAll: true).allMatches(si[1]!).map((m) => _xml(m[1]!)).join());
    }
  }
  // Which cell styles are dates: numFmtId 14-22 built in, or a custom format with d, m and y.
  final dateStyles = <int>{};
  final styles = files['xl/styles.xml'];
  if (styles != null) {
    final s = utf8.decode(styles);
    final custom = <int>{
      for (final m in RegExp(r'<numFmt [^>]*numFmtId="(\d+)"[^>]*formatCode="([^"]*)"').allMatches(s))
        if (RegExp(r'[dD]').hasMatch(m[2]!) && RegExp(r'[yY]').hasMatch(m[2]!)) int.parse(m[1]!),
    };
    final xfs = RegExp(r'<cellXfs[^>]*>(.*?)</cellXfs>', dotAll: true).firstMatch(s)?[1] ?? '';
    var i = 0;
    for (final m in RegExp(r'<xf [^>]*?numFmtId="(\d+)"').allMatches(xfs)) {
      final id = int.parse(m[1]!);
      if ((id >= 14 && id <= 22) || custom.contains(id)) dateStyles.add(i);
      i++;
    }
  }
  final sheetName = files.keys.where((k) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(k)).toList()..sort();
  if (sheetName.isEmpty) return const [];
  final sheet = utf8.decode(files[sheetName.first]!);
  final rows = <List<String>>[];
  for (final r in RegExp(r'<row[^>]*>(.*?)</row>', dotAll: true).allMatches(sheet)) {
    final row = <String>[];
    for (final c in RegExp(r'<c ([^>]*?)(?:/>|>(.*?)</c>)', dotAll: true).allMatches(r[1]!)) {
      final attrs = c[1]!;
      final ref = RegExp(r'r="([A-Z]+)\d+"').firstMatch(attrs)?[1];
      if (ref != null) {
        final col = _colIndex(ref);
        while (row.length < col) {
          row.add('');
        }
      }
      final type = RegExp(r't="(\w+)"').firstMatch(attrs)?[1];
      final style = int.tryParse(RegExp(r's="(\d+)"').firstMatch(attrs)?[1] ?? '');
      final inner = c[2] ?? '';
      var v = '';
      if (type == 'inlineStr') {
        v = RegExp(r'<t[^>]*>(.*?)</t>', dotAll: true).allMatches(inner).map((m) => _xml(m[1]!)).join();
      } else {
        final raw = RegExp(r'<v>(.*?)</v>', dotAll: true).firstMatch(inner)?[1] ?? '';
        if (type == 's') {
          final i = int.tryParse(raw);
          v = i != null && i < shared.length ? shared[i] : '';
        } else if (type == 'str' || type == 'b') {
          v = _xml(raw);
        } else if (style != null && dateStyles.contains(style) && double.tryParse(raw) != null) {
          // Excel's day 0 is 30 December 1899; the fraction is the time of day.
          final serial = double.parse(raw);
          final d = DateTime(1899, 12, 30).add(Duration(milliseconds: (serial * 86400000).round()));
          v = '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';
        } else {
          v = raw;
        }
      }
      row.add(v);
    }
    if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
  }
  return rows;
}

String _two(int v) => v.toString().padLeft(2, '0');

int _colIndex(String letters) {
  var n = 0;
  for (final c in letters.codeUnits) {
    n = n * 26 + (c - 64);
  }
  return n - 1;
}

String _xml(String s) => s
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&apos;', "'")
    .replaceAll('&amp;', '&');

/// The files of a zip archive (stored or deflated), by name. Read from the central directory, so
/// entries whose sizes are only in data descriptors are read correctly too.
Map<String, Uint8List> _unzip(Uint8List b) {
  final d = ByteData.sublistView(b);
  var eocd = -1;
  for (var i = b.length - 22; i >= 0 && i >= b.length - 65557; i--) {
    if (d.getUint32(i, Endian.little) == 0x06054b50) {
      eocd = i;
      break;
    }
  }
  if (eocd < 0) throw const FormatException('Not a zip file');
  final count = d.getUint16(eocd + 10, Endian.little);
  var p = d.getUint32(eocd + 16, Endian.little);
  final out = <String, Uint8List>{};
  for (var n = 0; n < count; n++) {
    if (d.getUint32(p, Endian.little) != 0x02014b50) break;
    final method = d.getUint16(p + 10, Endian.little);
    final size = d.getUint32(p + 20, Endian.little);
    final nameLen = d.getUint16(p + 28, Endian.little);
    final extraLen = d.getUint16(p + 30, Endian.little);
    final commentLen = d.getUint16(p + 32, Endian.little);
    final local = d.getUint32(p + 42, Endian.little);
    final name = utf8.decode(b.sublist(p + 46, p + 46 + nameLen));
    p += 46 + nameLen + extraLen + commentLen;
    if (!name.startsWith('xl/') || size > 50 * 1024 * 1024) continue;
    final dataStart = local + 30 + d.getUint16(local + 26, Endian.little) + d.getUint16(local + 28, Endian.little);
    final data = b.sublist(dataStart, dataStart + size);
    if (method == 0) {
      out[name] = data;
    } else if (method == 8) {
      out[name] = Uint8List.fromList(ZLibDecoder(raw: true).convert(data));
    }
  }
  return out;
}

// ---------------------------------------------------------------- tables to rows

enum _Col { date, details, debit, credit, amount, balance, reference, type }

final _headerWords = <_Col, RegExp>{
  _Col.date: RegExp(
    r'^(?:value |posting |transaction |txn |trans\.? |book(?:ing)? )?date|^date|ቀን',
    caseSensitive: false,
  ),
  _Col.debit: RegExp(r'debit|withdraw|money out|^out\b|paid out|\bdr\b|ወጪ|^ገንዘብ ወጪ', caseSensitive: false),
  _Col.credit: RegExp(r'credit|deposit|money in|^in\b|paid in|\bcr\b|ገቢ', caseSensitive: false),
  _Col.balance: RegExp(r'balance|ቀሪ', caseSensitive: false),
  _Col.amount: RegExp(r'^amount|^amt|መጠን|ገንዘብ$', caseSensitive: false),
  _Col.reference: RegExp(r'ref|transaction id|txn id|receipt|ማጣቀሻ', caseSensitive: false),
  _Col.details: RegExp(
    r'desc|narrat|detail|particular|remark|reason|counterpart|payee|beneficiary|memo|name|ዝርዝር|መግለጫ',
    caseSensitive: false,
  ),
  _Col.type: RegExp(r'^(?:type|direction|dr ?/ ?cr|cr ?/ ?dr|d/c)$', caseSensitive: false),
};

/// Turns a table (CSV, TSV or Excel) into statement rows. The header row is found among the
/// first rows by its column names (English or Amharic); rows without a date or an amount are
/// skipped. Works with Kise's own CSV and Excel exports as well as common bank exports.
List<StatementRow> rowsFromTable(List<List<String>> table) {
  for (var h = 0; h < table.length && h < 15; h++) {
    final cols = <_Col, int>{};
    for (var i = 0; i < table[h].length; i++) {
      final name = table[h][i].trim();
      if (name.isEmpty || name.length > 40) continue;
      // Type first ("Dr/Cr" must not be read as a debit column), then the rest in order.
      for (final c in [
        _Col.type,
        _Col.date,
        _Col.balance,
        _Col.debit,
        _Col.credit,
        _Col.amount,
        _Col.reference,
        _Col.details,
      ]) {
        if (cols.containsKey(c)) continue;
        if (_headerWords[c]!.hasMatch(name)) {
          cols[c] = i;
          break;
        }
      }
    }
    final hasMoney = cols.containsKey(_Col.amount) || (cols.containsKey(_Col.debit) || cols.containsKey(_Col.credit));
    if (!cols.containsKey(_Col.date) || !hasMoney) continue;
    return _rows(table.skip(h + 1), cols);
  }
  return const [];
}

List<StatementRow> _rows(Iterable<List<String>> data, Map<_Col, int> cols) {
  String? cell(List<String> r, _Col c) {
    final i = cols[c];
    if (i == null || i >= r.length) return null;
    final v = r[i].trim();
    return v.isEmpty ? null : v;
  }

  final out = <StatementRow>[];
  for (final r in data) {
    final at = textDate(cell(r, _Col.date) ?? '');
    if (at == null) continue;
    final debit = _money(cell(r, _Col.debit));
    final credit = _money(cell(r, _Col.credit));
    final amount = _money(cell(r, _Col.amount));
    final type = (cell(r, _Col.type) ?? '').toLowerCase();
    Direction? dir;
    double? value;
    if ((debit ?? 0).abs() > 0) {
      dir = Direction.debit;
      value = debit!.abs();
    } else if ((credit ?? 0).abs() > 0) {
      dir = Direction.credit;
      value = credit!.abs();
    } else if (amount != null && amount != 0) {
      value = amount.abs();
      if (_debitType.hasMatch(type)) {
        dir = Direction.debit;
      } else if (_creditType.hasMatch(type)) {
        dir = Direction.credit;
      } else {
        dir = amount < 0 ? Direction.debit : Direction.credit;
      }
    }
    if (dir == null || value == null) continue;
    out.add(
      StatementRow(
        at: at,
        amount: value,
        direction: dir,
        details: cell(r, _Col.details),
        balance: _money(cell(r, _Col.balance)),
        reference: cell(r, _Col.reference),
      ),
    );
  }
  return out;
}

final _debitType = RegExp(r'^(?:d|dr|debit|out|money out|withdraw\w*|ወጪ)\b|^ወጪ');
final _creditType = RegExp(r'^(?:c|cr|credit|in|money in|deposit\w*|ገቢ)\b|^ገቢ');

/// A money cell: "1,250.00", "-50", "(50.00)", "ETB 1,250.00", "1,250.00 Cr".
double? _money(String? s) {
  if (s == null) return null;
  final neg = s.contains('(') && s.contains(')') || s.trim().startsWith('-');
  final m = RegExp(r'\d[\d,]*(?:\.\d+)?').firstMatch(s);
  if (m == null) return null;
  final v = toAmount(m[0]!);
  if (v == null) return null;
  return neg ? -v : v;
}

// ---------------------------------------------------------------- PDF text lines

final _figure = RegExp(r'(?<![\d.])-?\d{1,3}(?:,\d{3})*\.\d{2}(?!\d|\.\d)|(?<![\d.,])-?\d+\.\d{2}(?!\d|\.\d)');
final _openingRe = RegExp(
  r'opening|brought forward|balance b/?f|beginning balance|previous balance',
  caseSensitive: false,
);
final _pdfRef = RegExp(r'\b(FT[A-Z0-9]{8,}|[A-Z]{2,}[0-9][A-Z0-9]{6,})\b');
final _debitHint = RegExp(
  r'\b(dr|debit|withdraw\w*|transfer to|paid|payment|purchase|charge|fee)\b',
  caseSensitive: false,
);
final _creditHint = RegExp(r'\b(cr|credit|deposit\w*|transfer from|received|salary|interest)\b', caseSensitive: false);

/// Reads the lines of a PDF statement. A transaction line has a date and a figure with cents; with
/// two or more, the last is the balance and the one before it the amount. Whether money came in or
/// went out is worked out from how the balance moved (in whichever order the bank lists rows),
/// then from a minus sign, then from words such as Dr/Cr. Lines without a date continue the line above.
List<StatementRow> rowsFromLines(List<String> lines) {
  // balance is null on a line with a single figure; signed marks a figure printed with a minus.
  final raw = <({DateTime at, double amount, double? balance, String text, bool signed})>[];
  double? opening;
  for (final line in lines) {
    final at = textDate(line);
    final figures = _figure.allMatches(line).map((m) => toAmount(m[0]!)!).toList();
    if (at == null) {
      if (raw.isNotEmpty && figures.isEmpty && line.trim().length > 2) {
        final last = raw.removeLast();
        raw.add((
          at: last.at,
          amount: last.amount,
          balance: last.balance,
          text: '${last.text} ${line.trim()}',
          signed: last.signed,
        ));
      }
      continue;
    }
    if (_openingRe.hasMatch(line)) {
      if (figures.isNotEmpty) opening = figures.last;
      continue;
    }
    if (figures.isEmpty) continue;
    final amount = figures.length >= 2 ? figures[figures.length - 2] : figures.single;
    raw.add((
      at: at,
      amount: amount.abs(),
      balance: figures.length >= 2 ? figures.last : null,
      text: line.trim(),
      signed: amount < 0,
    ));
  }
  if (raw.isEmpty) return const [];

  // Oldest first or newest first: the order in which balance changes match the amounts.
  bool fits(double? a, double? b, double amount) => a != null && b != null && ((a - b).abs() - amount).abs() < 0.015;
  var forward = 0, backward = 0;
  for (var i = 1; i < raw.length; i++) {
    if (fits(raw[i].balance, raw[i - 1].balance, raw[i].amount)) forward++;
    if (fits(raw[i - 1].balance, raw[i].balance, raw[i - 1].amount)) backward++;
  }
  final chronological = forward >= backward;
  final rows = <StatementRow>[];
  for (var i = 0; i < raw.length; i++) {
    final r = raw[i];
    final prevIndex = chronological ? i - 1 : i + 1;
    final prev = prevIndex >= 0 && prevIndex < raw.length ? raw[prevIndex].balance : opening;
    Direction? dir;
    if (fits(r.balance, prev, r.amount)) {
      dir = r.balance! >= prev! ? Direction.credit : Direction.debit;
    } else if (r.signed) {
      dir = Direction.debit;
    } else if (_creditHint.hasMatch(r.text) && !_debitHint.hasMatch(r.text)) {
      dir = Direction.credit;
    } else if (_debitHint.hasMatch(r.text)) {
      dir = Direction.debit;
    }
    if (dir == null || r.amount <= 0) continue;
    final details = r.text
        .replaceAll(_figure, ' ')
        .replaceAll(
          RegExp(r'\b\d{1,4}[/.-]\d{1,2}[/.-]\d{2,4}\b|\b\d{1,2}[- ][A-Za-z]{3}[A-Za-z]*[- ,]+\d{2,4}\b'),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    rows.add(
      StatementRow(
        at: r.at,
        amount: r.amount,
        direction: dir,
        details: details.isEmpty ? null : (details.length > 120 ? details.substring(0, 120) : details),
        balance: r.balance,
        reference: _pdfRef.firstMatch(r.text)?[1],
      ),
    );
  }
  return rows;
}
