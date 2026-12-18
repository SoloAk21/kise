/// A minimal Excel (.xlsx) writer: one sheet, text and number cells, a frozen header row in the
/// Kise green, and (for statements) the Kise logo, a title and a subtitle above the table.
///
/// Pure Dart, no packages: an .xlsx file is a zip of a few XML parts, stored without compression.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../model/models.dart';

/// Transactions as an Excel workbook, newest first, the same columns as the CSV export.
Uint8List transactionsToXlsx(
  List<Tx> txs, {
  required String Function(int? categoryId) categoryName,
  required String Function(Tx t) accountName,
  required List<String> header,
  String? title,
  String? subtitle,
  List<int>? logoPng,
}) {
  final rows = <List<Object?>>[
    header,
    for (final t in txs)
      [
        t.occurredAt,
        accountName(t),
        t.direction == Direction.credit ? t.amount : null,
        t.direction == Direction.debit ? t.amount : null,
        t.fee + t.vat > 0 ? t.fee + t.vat : null,
        t.balanceAfter,
        t.counterparty,
        categoryName(t.categoryId),
        t.reference,
        t.note,
      ],
  ];
  return xlsxFromRows(
    rows,
    widths: const [18, 16, 14, 14, 11, 15, 30, 20, 20, 26],
    title: title,
    subtitle: subtitle,
    logoPng: logoPng,
    tones: const {2: 'in', 3: 'out', 4: 'out'},
  );
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');

String _col(int i) {
  var s = '';
  for (var n = i + 1; n > 0; n = (n - 1) ~/ 26) {
    s = String.fromCharCode(65 + (n - 1) % 26) + s;
  }
  return s;
}

/// Excel's serial date: days since 1899-12-30, with the time as a fraction.
double _serial(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second).difference(DateTime.utc(1899, 12, 30)).inSeconds /
    86400;

/// [rows]: the header row first, then data. With a [title], the logo (if [logoPng]), the title
/// and [subtitle] sit above the table. [tones]: columns whose numbers are money in ("in", green)
/// or money out ("out", red).
Uint8List xlsxFromRows(
  List<List<Object?>> rows, {
  List<double> widths = const [],
  String? title,
  String? subtitle,
  List<int>? logoPng,
  Map<int, String> tones = const {},
}) {
  final top = title == null ? 0 : 4; // Rows above the table: title, subtitle, a gap.
  final headerRow = top + 1;
  final cols = rows.isEmpty ? 1 : rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
  final last = top + rows.length;
  final sheet = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
    'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
    '<sheetViews><sheetView workbookViewId="0" showGridLines="0">'
    '<pane ySplit="$headerRow" topLeftCell="A${headerRow + 1}" activePane="bottomLeft" state="frozen"/>'
    '</sheetView></sheetViews>',
  );
  if (widths.isNotEmpty) {
    sheet.write('<cols>');
    for (var i = 0; i < widths.length; i++) {
      sheet.write('<col min="${i + 1}" max="${i + 1}" width="${widths[i]}" customWidth="1"/>');
    }
    sheet.write('</cols>');
  }
  sheet.write('<sheetData>');
  if (title != null) {
    final x = logoPng == null ? 'A' : 'B';
    sheet.write(
      '<row r="1" ht="30" customHeight="1"><c r="${x}1" t="inlineStr" s="4"><is><t xml:space="preserve">'
      '${_esc(title)}</t></is></c></row>',
    );
    if (subtitle != null) {
      sheet.write(
        '<row r="2" ht="18" customHeight="1"><c r="${x}2" t="inlineStr" s="5"><is><t xml:space="preserve">'
        '${_esc(subtitle)}</t></is></c></row>',
      );
    }
  }
  for (var r = 0; r < rows.length; r++) {
    final n = top + r + 1;
    final head = r == 0;
    final stripe = !head && r.isEven;
    sheet.write('<row r="$n"${head ? ' ht="22" customHeight="1"' : ''}>');
    for (var c = 0; c < cols; c++) {
      final v = c < rows[r].length ? rows[r][c] : null;
      final ref = '${_col(c)}$n';
      if (head) {
        sheet.write('<c r="$ref" t="inlineStr" s="1"><is><t xml:space="preserve">${_esc('${v ?? ''}')}</t></is></c>');
      } else if (v == null) {
        sheet.write('<c r="$ref" s="${stripe ? 9 : 8}"/>');
      } else if (v is num) {
        final tone = tones[c];
        final st = tone == 'in'
            ? 6
            : tone == 'out'
            ? 7
            : 2;
        sheet.write('<c r="$ref" s="${stripe ? st + 8 : st}"><v>$v</v></c>');
      } else if (v is DateTime) {
        sheet.write('<c r="$ref" s="${stripe ? 11 : 3}"><v>${_serial(v)}</v></c>');
      } else {
        sheet.write(
          '<c r="$ref" t="inlineStr" s="${stripe ? 9 : 8}"><is><t xml:space="preserve">'
          '${_esc(v.toString())}</t></is></c>',
        );
      }
    }
    sheet.write('</row>');
  }
  sheet.write('</sheetData>');
  if (rows.length > 1) sheet.write('<autoFilter ref="A$headerRow:${_col(cols - 1)}$last"/>');
  sheet.write('<pageMargins left="0.5" right="0.5" top="0.6" bottom="0.6" header="0.3" footer="0.3"/>');
  sheet.write('<pageSetup orientation="landscape" fitToWidth="1" fitToHeight="0"/>');
  if (logoPng != null && title != null) sheet.write('<drawing r:id="rId1"/>');
  sheet.write('</worksheet>');

  // Styles: 0 plain, 1 header (white bold on green), 2 number, 3 date, 4 title, 5 subtitle,
  // 6 money in, 7 money out, 8 text; 9-11 and 14-15 are the striped versions of 8, 2, 3, 6, 7.
  String x(int n, int f, int l, int b, [String a = '']) {
    final attrs =
        'numFmtId="$n" fontId="$f" fillId="$l" borderId="$b" xfId="0" applyNumberFormat="1" '
        'applyFont="1" applyFill="1" applyBorder="1"';
    return a.isEmpty ? '<xf $attrs/>' : '<xf $attrs applyAlignment="1"><alignment $a/></xf>';
  }

  final xfs = [
    x(0, 0, 0, 0),
    x(0, 1, 2, 1, 'vertical="center"'),
    x(4, 0, 0, 2),
    x(164, 0, 0, 2),
    x(0, 2, 0, 0, 'vertical="center"'),
    x(0, 3, 0, 0),
    x(4, 4, 0, 2),
    x(4, 5, 0, 2),
    x(0, 0, 0, 2),
    x(0, 0, 3, 2),
    x(4, 0, 3, 2),
    x(164, 0, 3, 2),
    x(0, 0, 0, 0),
    x(0, 0, 0, 0),
    x(4, 4, 3, 2),
    x(4, 5, 3, 2),
  ].join();
  final styles =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy-mm-dd hh:mm"/></numFmts>'
      '<fonts count="6">'
      '<font><sz val="10"/><color rgb="FF101814"/><name val="Calibri"/></font>'
      '<font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
      '<font><b/><sz val="16"/><color rgb="FF0E7A5A"/><name val="Calibri"/></font>'
      '<font><i/><sz val="10"/><color rgb="FF66706B"/><name val="Calibri"/></font>'
      '<font><b/><sz val="10"/><color rgb="FF0E7A5A"/><name val="Calibri"/></font>'
      '<font><sz val="10"/><color rgb="FFC62E36"/><name val="Calibri"/></font>'
      '</fonts>'
      '<fills count="4"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FF0B3B2C"/><bgColor indexed="64"/></patternFill></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFF4F8F6"/><bgColor indexed="64"/></patternFill></fill>'
      '</fills>'
      '<borders count="3"><border><left/><right/><top/><bottom/><diagonal/></border>'
      '<border><left/><right/><top/><bottom style="medium"><color rgb="FF0E7A5A"/></bottom><diagonal/></border>'
      '<border><left/><right/><top/><bottom style="thin"><color rgb="FFE3E8E5"/></bottom><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="16">$xfs</cellXfs>'
      '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
      '</styleSheet>';
  final withLogo = logoPng != null && title != null;
  final files = <String, String>{
    '[Content_Types].xml':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
        '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
        '${withLogo ? '<Default Extension="png" ContentType="image/png"/>'
                  '<Override PartName="/xl/drawings/drawing1.xml" ContentType="application/vnd.openxmlformats-officedocument.drawing+xml"/>' : ''}'
        '</Types>',
    '_rels/.rels':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
    'xl/workbook.xml':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
        '<sheets><sheet name="Kise" sheetId="1" r:id="rId1"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
        '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
        '</Relationships>',
    'xl/styles.xml': styles,
    'xl/worksheets/sheet1.xml': sheet.toString(),
    if (withLogo) ...{
      'xl/worksheets/_rels/sheet1.xml.rels':
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/drawing" '
          'Target="../drawings/drawing1.xml"/></Relationships>',
      'xl/drawings/_rels/drawing1.xml.rels':
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" '
          'Target="../media/logo.png"/></Relationships>',
      // The logo: 44 x 44 points in the top-left corner, beside the title.
      'xl/drawings/drawing1.xml':
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
          '<xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/spreadsheetDrawing" '
          'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
          '<xdr:oneCellAnchor><xdr:from><xdr:col>0</xdr:col><xdr:colOff>76200</xdr:colOff><xdr:row>0</xdr:row>'
          '<xdr:rowOff>38100</xdr:rowOff></xdr:from><xdr:ext cx="558800" cy="558800"/>'
          '<xdr:pic><xdr:nvPicPr><xdr:cNvPr id="2" name="Kise"/><xdr:cNvPicPr><a:picLocks noChangeAspect="1"/></xdr:cNvPicPr>'
          '</xdr:nvPicPr><xdr:blipFill><a:blip r:embed="rId1"/><a:stretch><a:fillRect/></a:stretch></xdr:blipFill>'
          '<xdr:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="558800" cy="558800"/></a:xfrm>'
          '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></xdr:spPr></xdr:pic><xdr:clientData/></xdr:oneCellAnchor>'
          '</xdr:wsDr>',
    },
  };
  return storedZip({
    for (final e in files.entries) e.key: utf8.encode(e.value),
    if (withLogo) 'xl/media/logo.png': logoPng,
  });
}

final _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int crc32(List<int> data) {
  var c = 0xFFFFFFFF;
  for (final b in data) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

/// A zip archive with every entry stored (no compression).
Uint8List storedZip(Map<String, List<int>> entries) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  ByteData le(int size) => ByteData(size);
  for (final e in entries.entries) {
    final name = utf8.encode(e.key);
    final data = e.value;
    final crc = crc32(data);
    final offset = out.length;
    final h = le(30)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, 0x0800, Endian.little) // UTF-8 names.
      ..setUint16(8, 0, Endian.little)
      ..setUint32(10, 0x00210000, Endian.little) // 1980-01-01 00:00.
      ..setUint32(14, crc, Endian.little)
      ..setUint32(18, data.length, Endian.little)
      ..setUint32(22, data.length, Endian.little)
      ..setUint16(26, name.length, Endian.little)
      ..setUint16(28, 0, Endian.little);
    out
      ..add(h.buffer.asUint8List())
      ..add(name)
      ..add(data);
    final c = le(46)
      ..setUint32(0, 0x02014b50, Endian.little)
      ..setUint16(4, 20, Endian.little)
      ..setUint16(6, 20, Endian.little)
      ..setUint16(8, 0x0800, Endian.little)
      ..setUint16(10, 0, Endian.little)
      ..setUint32(12, 0x00210000, Endian.little)
      ..setUint32(16, crc, Endian.little)
      ..setUint32(20, data.length, Endian.little)
      ..setUint32(24, data.length, Endian.little)
      ..setUint16(28, name.length, Endian.little)
      ..setUint32(42, offset, Endian.little);
    central
      ..add(c.buffer.asUint8List())
      ..add(name);
  }
  final cdOffset = out.length;
  final cd = central.toBytes();
  out.add(cd);
  final end = le(22)
    ..setUint32(0, 0x06054b50, Endian.little)
    ..setUint16(8, entries.length, Endian.little)
    ..setUint16(10, entries.length, Endian.little)
    ..setUint32(12, cd.length, Endian.little)
    ..setUint32(16, cdOffset, Endian.little);
  out.add(end.buffer.asUint8List());
  return out.toBytes();
}
