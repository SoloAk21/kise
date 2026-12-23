import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/sms/reference.dart';

void main() {
  test('the day inside a transaction number', () {
    expect(referenceDate('telebirr', 'CJC1ABCD2E'), DateTime(2025, 10, 12));
    expect(referenceDate('telebirr', 'DLV1ABCD2E'), DateTime(2026, 12, 31));
    expect(referenceDate('cbebirr', 'DB51ABCD2EF'), DateTime(2026, 2, 5));
    expect(referenceDate('mpesa', 'TK81ABCD2E'), DateTime(2025, 11, 8));
    expect(referenceDate('mpesa', 'UI91ABCD2E'), DateTime(2026, 9, 9));
    expect(referenceDate('cbe', 'FT26109ABCDE'), DateTime(2026, 4, 19));
    expect(referenceDate('boa', 'TT24366ABCDE'), DateTime(2024, 12, 31));
    // Not a day, or a format that does not say.
    expect(referenceDate('telebirr', 'CBV1ABCD2E'), null); // 31 February
    expect(referenceDate('cbe', 'FT26000ABCDE'), null);
    expect(referenceDate('cbe', 'FT26366ABCDE'), null); // 2026 has 365 days
    expect(referenceDate('awash', '261103091458213'), null);
  });

  test('whether it fits the message', () {
    final at = DateTime(2026, 12, 20, 10);
    bool? fits(String ref, {String body = '', DateTime? written}) =>
        referenceFits('telebirr', ref, at, body: body, written: written);
    expect(fits('DLK1ABCD2E'), isTrue); // the same day
    expect(fits('DLF1ABCD2E'), isTrue); // delivered five days late
    expect(fits('CLK1ABCD2E'), isFalse); // a year old
    expect(fits('DLV1ABCD2E'), isFalse); // eleven days ahead
    expect(fits('DI11ABCD2E', written: DateTime(2026, 9, 1, 12)), isTrue); // late, but says so
    expect(fits('CLK1ABCD2E', body: 'has been reversed'), null);
    expect(fits('ABC'), null);
    expect(referenceFits('telebirr', null, at), null);
  });
}
