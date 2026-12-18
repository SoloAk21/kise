/// Removes private details from a bank message so its format can be shared as a sample:
/// names, account and phone numbers and transaction references are replaced, while amounts,
/// dates and wording (what a parser needs) stay.
library;

final _name = RegExp(r'\b(Dear|from|to|by|From|To|By)\s+([A-Z][a-zA-Z]+(?:\s+[A-Z][a-zA-Z]+){0,2})');
final _ownAccount = RegExp(r'\b\d[\d*xX]{3,}\d\b|\b\d{5,}\b');
final _reference = RegExp(r'\b(?=[A-Z0-9]*\d)(?=[A-Z0-9]*[A-Z])[A-Z0-9]{8,}\b');
final _link = RegExp(r'https?://\S+');

String redactSms(String body) {
  var s = body.replaceAll(_link, 'LINK');
  s = s.replaceAllMapped(_reference, (_) => 'REF');
  s = s.replaceAllMapped(
    _name,
    (m) => const {'ETB', 'Birr', 'CBE', 'BOA', 'REF', 'LINK'}.contains(m[2]!.split(' ').first) ? m[0]! : '${m[1]} NAME',
  );
  // Account and phone numbers (plain or partly masked). Amounts have a decimal point or comma
  // and are kept, as are dates and times.
  s = s.replaceAllMapped(_ownAccount, (m) {
    final start = m.start, end = m.end;
    final before = start > 0 ? s[start - 1] : ' ';
    final after = end < s.length ? s[end] : ' ';
    if ('.,:/'.contains(before) || '.,:/'.contains(after)) return m[0]!;
    return '#' * 4;
  });
  return s;
}
