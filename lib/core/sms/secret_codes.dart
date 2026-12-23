/// One-time codes, PINs and passwords inside bank messages.
///
/// Kise has no use for them, so they are never stored, shown or backed up: a message that only
/// carries a code is skipped ([isCodeMessage]), and a code printed inside a real transaction alert
/// (a cardless cash code, for example) is blanked before the message is saved ([maskCodes]).
library;

const _word =
    r'(?:\botp\b|\bone[- ]?time[- ](?:\w+ )?(?:password|passcode|pin|code)\b|\bpass ?code\b|\bpassword\b|'
    r'\b(?:verification|verify|activation|confirmation|security|secret|authori[sz]ation|authentication|access|login|'
    r'log-in|sms|temporary|withdrawal|cash ?out|pick ?up) (?:code|pin|password)\b|\byour code\b|\bpin(?: code| number)?\b|'
    r'የማረጋገጫ (?:ኮድ|ቁጥር)|(?:ሚስጥራዊ?|ምስጢራዊ?|ሚስጥር|ምስጢር) (?:ኮድ|ቁጥር)|የይለፍ ቃል|ፒን)';

// 4 to 8 digits standing alone (or "123-456"): not part of an amount, date, account or phone number.
const _code = r'(?<![\d.,/:*•xX+-])(?<!(?:ETB|Birr|Br\.?|ብር)\s*)(\d{3}[- ]\d{3}|\d{4,8})(?![\d*•/:xX-]|[.,]\d|\s*(?:ETB|Birr|ብር))';

// Up to [n] characters of the same sentence, and never on into "call 8994" or "we never ask for…",
// where the number that follows is a help line and not a code.
String _gap(int n) => '(?:(?!\\.\\s|\\n|\\bcall\\b|\\bdial\\b|\\bcontact\\b|\\bnever\\b|ደውል|ይደውሉ).){0,$n}?';

final _after = RegExp('$_word${_gap(90)}$_code', caseSensitive: false);
final _before = RegExp('$_code${_gap(12)}\\b(?:is|as)\\b${_gap(40)}$_word', caseSensitive: false);

// "PIN", "ኮድ" and the rest, cheap to look for first: nearly every bank alert has none of them.
final _hint = RegExp('otp|code|pin|passw|passcode|ኮድ|ሚስጥ|ምስጢ|ይለፍ|ፒን', caseSensitive: false);

// What only a finished transaction prints.
final _done = RegExp(
  r'\bbalance\b|\btransaction (?:number|no|id)\b|\btxn id\b|\bref(?:erence)?(?: ?no| number)?\b\.? ?:|ቀሪ ሂሳብ|የግብይት ቁጥር',
  caseSensitive: false,
);

/// True when [body] is there to deliver a code, not to report money that moved.
bool isCodeMessage(String body) {
  if (body.length > 2000 || !_hint.hasMatch(body)) return false;
  return (_after.hasMatch(body) || _before.hasMatch(body)) && !_done.hasMatch(body);
}

/// [body] with every code replaced by dots; the same text when it has none.
String maskCodes(String body) {
  if (body.length > 2000 || !_hint.hasMatch(body)) return body;
  String blank(Match m) {
    final code = m.group(1)!;
    final all = m.group(0)!;
    final at = all.startsWith(code) ? 0 : all.lastIndexOf(code);
    return all.replaceRange(at, at + code.length, '••••');
  }

  return body.replaceAllMapped(_after, blank).replaceAllMapped(_before, blank);
}
