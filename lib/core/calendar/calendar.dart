/// Gregorian and Ethiopian calendars. Month boundaries for budgets, reports and periods
/// follow the calendar the person picked; everything is stored as plain timestamps.
library;

enum CalendarKind { gregorian, ethiopian }

/// The calendar used for month boundaries and date labels. Set once from settings.
CalendarKind activeCalendar = CalendarKind.gregorian;

/// A date in the Ethiopian (Amete Mihret) calendar. Months 1–12 have 30 days, month 13
/// (Pagume) has 5, or 6 in the year before a Gregorian leap year.
class EthDate {
  const EthDate(this.year, this.month, this.day);
  final int year;
  final int month;
  final int day;

  static const _epoch = 1724221; // JDN of Meskerem 1, year 1.

  static EthDate fromGregorian(DateTime d) {
    final jdn = _gregorianToJdn(d.year, d.month, d.day);
    const base = _epoch - 365; // Counting from the start of year 0 keeps the leap cycle aligned.
    final r = (jdn - base) % 1461;
    final n = r % 365 + 365 * (r ~/ 1460);
    final year = 4 * ((jdn - base) ~/ 1461) + r ~/ 365 - r ~/ 1460;
    return EthDate(year, n ~/ 30 + 1, n % 30 + 1);
  }

  DateTime toGregorian() {
    final jdn = _epoch + 365 * (year - 1) + year ~/ 4 + 30 * (month - 1) + day - 1;
    return _jdnToGregorian(jdn);
  }

  static int _gregorianToJdn(int y, int m, int d) {
    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;
    return d + (153 * mm + 2) ~/ 5 + 365 * yy + yy ~/ 4 - yy ~/ 100 + yy ~/ 400 - 32045;
  }

  static DateTime _jdnToGregorian(int jdn) {
    final a = jdn + 32044;
    final b = (4 * a + 3) ~/ 146097;
    final c = a - 146097 * b ~/ 4;
    final d = (4 * c + 3) ~/ 1461;
    final e = c - 1461 * d ~/ 4;
    final m = (5 * e + 2) ~/ 153;
    return DateTime(100 * b + d - 4800 + m ~/ 10, m + 3 - 12 * (m ~/ 10), e - (153 * m + 2) ~/ 5 + 1);
  }

  @override
  bool operator ==(Object other) => other is EthDate && other.year == year && other.month == month && other.day == day;
  @override
  int get hashCode => Object.hash(year, month, day);
  @override
  String toString() => '$year-$month-$day E.C.';
}

const ethMonthsEn = [
  'Meskerem',
  'Tikimt',
  'Hidar',
  'Tahsas',
  'Tir',
  'Yekatit',
  'Megabit',
  'Miyazya',
  'Ginbot',
  'Sene',
  'Hamle',
  'Nehase',
  'Pagume',
];
const ethMonthsAm = ['መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ', 'ጥር', 'የካቲት', 'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜ'];

const ethMonthsTi = ['መስከረም', 'ጥቅምቲ', 'ሕዳር', 'ታሕሳስ', 'ጥሪ', 'ለካቲት', 'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰነ', 'ሓምለ', 'ነሓሰ', 'ጳጉሜን'];
// The Ethiopian months as they are named in Oromia (Fulbaana is Meskerem, and so on).
const ethMonthsOm = [
  'Fulbaana',
  'Onkoloolessa',
  'Sadaasa',
  'Muddee',
  'Amajjii',
  'Guraandhala',
  'Bitootessa',
  'Eebila',
  'Caamsaa',
  'Waxabajjii',
  'Adoolessa',
  'Hagayya',
  'Qaammee',
];

String ethMonthName(int month, String lang, {bool short = false}) {
  final name = switch (lang) {
    'am' => ethMonthsAm,
    'ti' => ethMonthsTi,
    'om' => ethMonthsOm,
    _ => ethMonthsEn,
  }[month - 1];
  return short && lang != 'am' && lang != 'ti' ? name.substring(0, 3) : name;
}

/// Start of the month containing [d] in [cal] (defaults to [activeCalendar]).
DateTime monthStartIn(DateTime d, [CalendarKind? cal]) {
  final c = cal ?? activeCalendar;
  // Remembered per calendar day: building a local DateTime asks the system for the time zone, and
  // charts and the year review call this for every one of tens of thousands of transactions.
  final key = (d.year * 10000 + d.month * 100 + d.day) * 2 + c.index;
  final hit = _monthStarts[key];
  if (hit != null) return hit;
  if (_monthStarts.length > 20000) _monthStarts.clear();
  return _monthStarts[key] = _monthStart(d, c);
}

final _monthStarts = <int, DateTime>{};

DateTime _monthStart(DateTime d, CalendarKind c) {
  if (c == CalendarKind.gregorian) return DateTime(d.year, d.month);
  final e = EthDate.fromGregorian(d);
  // Pagume is short; it is folded into Nehase so a "month" is never just 5 days.
  final m = e.month == 13 ? 12 : e.month;
  return EthDate(e.year, m, 1).toGregorian();
}

/// Start of the month after the one containing [d].
DateTime monthEndIn(DateTime d, [CalendarKind? cal]) {
  if ((cal ?? activeCalendar) == CalendarKind.gregorian) return DateTime(d.year, d.month + 1);
  final e = EthDate.fromGregorian(monthStartIn(d, CalendarKind.ethiopian));
  return e.month == 12 ? EthDate(e.year + 1, 1, 1).toGregorian() : EthDate(e.year, e.month + 1, 1).toGregorian();
}

/// Moves [months] months from the month containing [d]; returns that month's start.
DateTime addMonths(DateTime d, int months, [CalendarKind? cal]) {
  var cur = monthStartIn(d, cal);
  if (months >= 0) {
    for (var i = 0; i < months; i++) {
      cur = monthEndIn(cur, cal);
    }
  } else {
    for (var i = 0; i < -months; i++) {
      cur = monthStartIn(cur.subtract(const Duration(days: 1)), cal);
    }
  }
  return cur;
}

/// Start of the week (Monday) containing [d].
DateTime weekStart(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole calendar days from [a] to [b] (negative if [b] is earlier). UTC dates, so daylight-saving
/// changes never make a day 23 or 25 hours long.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Days from [d] to the end of its month, counting [d] itself.
int daysLeftInMonth(DateTime d, [CalendarKind? cal]) {
  final end = monthEndIn(d, cal);
  return daysBetween(d, end);
}
