/// The date inside a transaction number. Ethiopian banks and wallets build the day into it:
///
/// - telebirr and CBE Birr: ten letters and digits, year letter (C = 2025), month letter (A = January),
///   day (1-9, then A = 10 … V = 31), so "CJC…" is 12 October 2025. M-PESA is the same with its own
///   year letters (T = 2025).
/// - core-banking numbers ("FT26109…", "TT26109…"): two-digit year and the day of the year.
///
/// A number that cannot belong to the day of its message is a misread or a made-up message. It is a
/// reason to look, never proof: a message that names no date, or an unknown format, says nothing.
library;

final _coded = RegExp(r'^[A-Z][A-L][1-9A-V][A-Z0-9]{7,8}$');
final _julian = RegExp(r'^(?:FT|TT)(\d{2})(\d{3})[A-Z0-9]{4,}$');

/// The day [reference] was made, or null when its format does not say.
DateTime? referenceDate(String providerId, String reference) {
  final ref = reference.toUpperCase();
  if (providerId == 'telebirr' || providerId == 'cbebirr' || providerId == 'mpesa') {
    if (!_coded.hasMatch(ref)) return null;
    int at(int i) => ref.codeUnitAt(i);
    // Years this scheme has been seen to use; an unknown letter says nothing.
    final year = providerId == 'mpesa' ? 2025 + at(0) - 0x54 : 2023 + at(0) - 0x41;
    if (year < 2021 || year > 2035) return null;
    final day = at(2) <= 0x39 ? at(2) - 0x30 : at(2) - 0x41 + 10;
    return _day(year, at(1) - 0x41 + 1, day);
  }
  final m = _julian.firstMatch(ref);
  if (m == null) return null;
  final year = 2000 + int.parse(m[1]!), n = int.parse(m[2]!);
  if (year < 2015 || year > 2035 || n < 1 || n > 366) return null;
  final d = DateTime(year, 1, n);
  return d.year == year ? d : null;
}

DateTime? _day(int y, int m, int d) {
  final v = DateTime(y, m, d);
  return v.month == m ? v : null;
}

final _returned = RegExp(r'revers|refund|returned|ተመላሽ', caseSensitive: false);

/// Whether [reference] fits a message of [providerId] received [at]; null when there is no telling.
/// [written] is the date the message prints, if any: a late message still agrees with that one.
bool? referenceFits(String providerId, String? reference, DateTime at, {String body = '', DateTime? written}) {
  if (reference == null || _returned.hasMatch(body)) return null; // A refund names the old payment.
  final made = referenceDate(providerId, reference);
  if (made == null) return null;
  // The number cannot be from the future. A day of slack for time zones and wrong phone clocks.
  if (made.difference(at).inHours > 48) return false;
  if (written != null && !written.isAfter(at.add(const Duration(days: 2)))) {
    return written.difference(made).inDays.abs() <= 7;
  }
  // Messages can arrive days late, and settlements take a few.
  return at.difference(made).inDays <= 45;
}
