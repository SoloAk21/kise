import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/calendar/calendar.dart';

void main() {
  tearDown(() => activeCalendar = CalendarKind.gregorian);

  test('known Ethiopian dates', () {
    expect(EthDate.fromGregorian(DateTime(2026, 9, 11)), const EthDate(2019, 1, 1)); // Enkutatash
    expect(EthDate.fromGregorian(DateTime(2027, 9, 11)), const EthDate(2019, 13, 6)); // Pagume 6 before 2028 leap
    expect(EthDate.fromGregorian(DateTime(2027, 9, 12)), const EthDate(2020, 1, 1));
    expect(EthDate.fromGregorian(DateTime(2027, 1, 7)), const EthDate(2019, 4, 29)); // Genna
    expect(EthDate.fromGregorian(DateTime(2026, 12, 15)), const EthDate(2019, 4, 6));
  });

  test('round trip over several years', () {
    for (var d = DateTime(2020, 1, 1); d.isBefore(DateTime(2030, 1, 1)); d = d.add(const Duration(days: 1))) {
      final back = EthDate.fromGregorian(d).toGregorian();
      expect(DateTime(back.year, back.month, back.day), DateTime(d.year, d.month, d.day), reason: '$d');
    }
  });

  test('Ethiopian month boundaries fold Pagume into Nehase', () {
    activeCalendar = CalendarKind.ethiopian;
    final dec = DateTime(2026, 12, 15);
    expect(monthStartIn(dec), DateTime(2026, 12, 10)); // Tahsas 1
    expect(monthEndIn(dec), DateTime(2027, 1, 9)); // Tir 1
    expect(daysLeftInMonth(dec), 25);
    final pagume = DateTime(2027, 9, 8);
    expect(EthDate.fromGregorian(pagume).month, 13);
    expect(monthStartIn(pagume), const EthDate(2019, 12, 1).toGregorian());
    expect(monthEndIn(pagume), DateTime(2027, 9, 12));
    expect(addMonths(dec, -1), DateTime(2026, 11, 10)); // Hidar 1
    expect(addMonths(dec, 2), const EthDate(2019, 6, 1).toGregorian());
  });

  test('Gregorian helpers', () {
    expect(monthStartIn(DateTime(2026, 12, 15)), DateTime(2026, 12));
    expect(addMonths(DateTime(2026, 1, 31), -1), DateTime(2025, 12));
    expect(daysLeftInMonth(DateTime(2026, 12, 15)), 17);
    expect(weekStart(DateTime(2026, 12, 17)), DateTime(2026, 12, 14));
  });
}
