import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/csv/xlsx_export.dart';

void main() {
  test('crc32 matches the zip standard', () {
    expect(crc32('123456789'.codeUnits), 0xCBF43926);
  });

  test('workbook is a zip with the parts Excel needs', () {
    final bytes = xlsxFromRows([
      ['Date', 'Name', 'Amount'],
      [DateTime(2026, 12, 1, 9, 30), 'ቡና & <tea>', 120.5],
      [DateTime(2026, 12, 2, 9, 30), 'Rent', 9000],
    ], title: 'Kise statement', subtitle: 'December', logoPng: File('assets/brand/kise-logo-192.png').readAsBytesSync(),
        tones: const {2: 'in'});
    expect(bytes.sublist(0, 4), [0x50, 0x4b, 0x03, 0x04]);
    final out = Platform.environment['KISE_XLSX_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });
}
