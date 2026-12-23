/// Plain data types shared by the parser, repository, analytics and UI.
/// Nothing here does I/O.
library;

enum Direction { debit, credit }

enum TxKind { transfer, payment, deposit, withdrawal, airtime, bill, loan, other }

Direction directionFromName(String s) => Direction.values.firstWhere((d) => d.name == s, orElse: () => Direction.debit);

/// Whose money an account holds. Kise first reads every account as the person's own.
/// - [mine]: the person's own account.
/// - [joint]: shared with someone (a የጋራ account with a spouse or family): the person's money too,
///   so it counts like their own.
/// - [business]: a company or shop account the person runs or signs for.
/// - [other]: someone else's money the person looks after (a parent's account, a group's or a
///   church's account, a SIM they top up for a relative).
/// Business and other accounts stay visible, with their own balance and history, but are kept out
/// of the person's net worth, spending, income, budgets, reports and profile name.
enum Whose { mine, joint, business, other }

Whose whoseFromName(String? s) => Whose.values.firstWhere((w) => w.name == s, orElse: () => Whose.mine);

TxKind kindFromName(String s) => TxKind.values.firstWhere((k) => k.name == s, orElse: () => TxKind.other);

/// Result of parsing one SMS. Amounts are in birr.
/// How sure the parser is. Medium results are booked but listed under "Check these".
enum Confidence { high, medium }

class ParsedSms {
  const ParsedSms({
    required this.providerId,
    required this.direction,
    required this.kind,
    required this.amount,
    this.fee = 0,
    this.vat = 0,
    this.balance,
    this.counterparty,
    this.reference,
    this.accountHint,
    this.confidence = Confidence.high,
    this.ownMove = false,
  });

  final String providerId;
  final Direction direction;
  final TxKind kind;
  final double amount;

  /// Service charge plus any levy (for example the 5 % disaster recovery levy), excluding VAT.
  final double fee;
  final double vat;
  final double? balance;
  final String? counterparty;
  final String? reference;

  /// Masked account number as the bank prints it, e.g. `1**4449`.
  final String? accountHint;

  final Confidence confidence;

  /// Moved between the person's own wallet and its savings pot: neither spending nor income.
  final bool ownMove;

  double get totalCharges => fee + vat;

  @override
  String toString() =>
      'ParsedSms($providerId ${direction.name} ${kind.name} $amount fee=$fee vat=$vat '
      'bal=$balance cp=$counterparty ref=$reference acct=$accountHint)';
}

/// Whether money on an account of [whose] stays out of the person's own figures.
bool isApart(Whose whose, bool counts) => switch (whose) {
  Whose.mine => false,
  Whose.joint => !counts,
  Whose.business || Whose.other => true,
};

class Account {
  const Account({
    required this.id,
    required this.providerId,
    required this.label,
    this.numberHint = '',
    this.balance,
    this.balanceAt,
    this.hidden = false,
    this.inTotal = true,
    this.whose = Whose.mine,
  });
  final int id;
  final String providerId;
  final String label;
  final String numberHint;
  final double? balance;
  final DateTime? balanceAt;
  final bool hidden;

  /// Counted in net worth. Off for an account that isn't the person's own money.
  final bool inTotal;

  /// Whose money this is: the person's own, joint, a business's or someone else's.
  final Whose whose;

  /// Not (only) the person's money: a business's, someone else's, or a joint account they haven't
  /// chosen to count. Shown, but kept out of net worth, budgets, reports and exports.
  bool get apart => isApart(whose, inTotal);
}

class Category {
  const Category({
    required this.id,
    required this.name,
    this.nameAm = '',
    required this.icon,
    required this.color,
    this.isIncome = false,
    this.builtin = false,
  });
  final int id;
  final String name;
  final String nameAm;
  final String icon; // icon name, mapped to a Material icon in the UI
  final int color; // ARGB
  final bool isIncome;
  final bool builtin;

  String label(String languageCode) {
    if (languageCode == 'am') return nameAm.isNotEmpty ? nameAm : name;
    // Built-in categories the person has not renamed carry their own name in each language.
    final names = builtin ? _builtinNames[languageCode] : null;
    return names?[name] ?? name;
  }
}

class Tx {
  const Tx({
    required this.id,
    required this.accountId,
    required this.providerId,
    required this.direction,
    required this.kind,
    required this.amount,
    this.fee = 0,
    this.vat = 0,
    this.balanceAfter,
    this.counterparty,
    this.reference,
    required this.occurredAt,
    this.categoryId,
    this.note,
    this.raw,
    this.manual = false,
    this.excluded = false,
    this.smsId,
    this.splits = const [],
    this.needsReview = false,
    this.filedByPerson = false,
    this.whose = Whose.mine,
    this.accountCounts = true,
  });

  final int id;
  final int? accountId;
  final String providerId;
  final Direction direction;
  final TxKind kind;
  final double amount;
  final double fee;
  final double vat;
  final double? balanceAfter;
  final String? counterparty;
  final String? reference;
  final DateTime occurredAt;
  final int? categoryId;
  final String? note;
  final String? raw;
  final bool manual;
  final bool excluded;
  final int? smsId;

  /// Parts of this payment filed under other categories; the rest stays under [categoryId].
  final List<(int?, double)> splits;

  /// The parser was not sure about this one; shown under "Check these".
  final bool needsReview;

  /// The person chose the category; Kise never changes it.
  final bool filedByPerson;

  /// Whose account this happened on (from the account, not stored on the transaction).
  final Whose whose;

  /// Whether that account counts in net worth (matters here only for a joint one).
  final bool accountCounts;

  /// On an account that isn't (only) the person's: kept out of their own totals. See [Account.apart].
  bool get apart => isApart(whose, accountCounts);

  /// Where the money went, by category: each split part, then the rest (with the charges)
  /// under [categoryId].
  List<(int?, double)> get categoryParts {
    if (splits.isEmpty) return [(categoryId, amount + fee + vat)];
    final rest = amount - splits.fold(0.0, (s, p) => s + p.$2);
    return [...splits, if (rest + fee + vat > 0.004) (categoryId, rest + fee + vat)];
  }

  static List<(int?, double)> parseSplits(String? s) => [
    for (final part in (s ?? '').split(';'))
      if (part.contains(':')) (int.tryParse(part.split(':')[0]), double.tryParse(part.split(':')[1]) ?? 0),
  ];

  static String? encodeSplits(List<(int?, double)> parts) =>
      parts.isEmpty ? null : parts.map((p) => '${p.$1 ?? ''}:${p.$2}').join(';');

  /// Signed amount from the owner's point of view (charges included for debits).
  double get signed => direction == Direction.credit ? amount : -(amount + fee + vat);

  Tx copyWith({
    int? categoryId,
    bool clearCategory = false,
    String? note,
    bool? excluded,
    double? amount,
    Direction? direction,
    String? counterparty,
    DateTime? occurredAt,
    List<(int?, double)>? splits,
  }) {
    return Tx(
      id: id,
      accountId: accountId,
      providerId: providerId,
      direction: direction ?? this.direction,
      kind: kind,
      amount: amount ?? this.amount,
      fee: fee,
      vat: vat,
      balanceAfter: balanceAfter,
      counterparty: counterparty ?? this.counterparty,
      reference: reference,
      occurredAt: occurredAt ?? this.occurredAt,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      note: note ?? this.note,
      raw: raw,
      manual: manual,
      excluded: excluded ?? this.excluded,
      smsId: smsId,
      splits: splits ?? this.splits,
      needsReview: needsReview,
      whose: whose,
      accountCounts: accountCounts,
    );
  }
}

class Rule {
  const Rule({required this.id, required this.pattern, required this.categoryId, this.priority = 0});
  final int id;

  /// Case-insensitive substring matched against counterparty and raw text.
  final String pattern;
  final int categoryId;
  final int priority;
}

class Budget {
  const Budget({required this.id, required this.categoryId, required this.monthlyLimit, this.rollover = false});
  final int id;
  final int categoryId;
  final double monthlyLimit;

  /// Unspent money from last month is added to this month's limit.
  final bool rollover;
}

enum LoanSide { lent, borrowed }

/// Money lent to or borrowed from a person, and how much of it has come back.
class Loan {
  const Loan({
    required this.id,
    required this.person,
    required this.side,
    required this.amount,
    this.repaid = 0,
    required this.started,
    this.due,
    this.note,
  });
  final int id;
  final String person;
  final LoanSide side;
  final double amount;
  final double repaid;
  final DateTime started;
  final DateTime? due;
  final String? note;

  double get left => (amount - repaid).clamp(0, double.infinity).toDouble();
  bool get settled => left < 0.005;
  bool overdue(DateTime now) => !settled && due != null && due!.isBefore(DateTime(now.year, now.month, now.day));
}

/// Equb: everyone pays in each round and one member takes the whole pot. Idir: a burial and
/// support society with a regular fee.
enum CircleKind { equb, idir }

class Circle {
  const Circle({
    required this.id,
    required this.name,
    required this.kind,
    required this.amount,
    required this.intervalDays,
    required this.anchor,
    this.members = 1,
    this.myTurn,
    this.paid = 0,
    this.received = false,
  });
  final int id;
  final String name;
  final CircleKind kind;

  /// What one member pays each round.
  final double amount;
  final int intervalDays;
  final DateTime anchor;
  final int members;

  /// Equb: the round when this person takes the pot.
  final DateTime? myTurn;

  /// Rounds paid so far.
  final int paid;
  final bool received;

  double get pot => amount * members;
  double get contributed => amount * paid;

  /// The date of the first round not yet paid.
  DateTime get nextDue {
    if (intervalDays == 7) return anchor.add(Duration(days: 7 * paid));
    final y = anchor.year + (anchor.month - 1 + paid) ~/ 12;
    final m = (anchor.month - 1 + paid) % 12 + 1;
    final last = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, anchor.day > last ? last : anchor.day);
  }
}

enum GoalKind {
  /// Money the person moves aside by hand ("saved so far").
  manual,

  /// Progress is the live balance of the chosen accounts, e.g. an emergency fund.
  balance,
}

class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.target,
    this.saved = 0,
    this.deadline,
    this.kind = GoalKind.manual,
    this.accountIds = const [],
  });
  final int id;
  final String name;
  final double target;
  final double saved;
  final DateTime? deadline;
  final GoalKind kind;
  final List<int> accountIds;

  /// Current amount: [saved] for manual goals, the sum of [balances] for balance goals.
  double current(Map<int, double> balances) =>
      kind == GoalKind.manual ? saved : accountIds.fold(0.0, (s, id) => s + (balances[id] ?? 0));

  double progressWith(Map<int, double> balances) =>
      target <= 0 ? 0 : (current(balances) / target).clamp(0, 1).toDouble();

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();
}

enum RecurringStatus { active, dismissed }

/// A repeating payment the person confirmed or added.
class RecurringItem {
  const RecurringItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.intervalDays,
    required this.anchor,
    this.status = RecurringStatus.active,
    this.manual = false,
  });
  final int id;
  final String name;
  final double amount;

  /// 7 (weekly), 30 (monthly) or 365 (yearly).
  final int intervalDays;

  /// A date on which it was or will be paid; later dates repeat from here.
  final DateTime anchor;
  final RecurringStatus status;
  final bool manual;

  String get key => name.trim().toLowerCase();

  /// The first due date on or after [from] (day precision).
  DateTime nextDueFrom(DateTime from) {
    final day = DateTime(from.year, from.month, from.day);
    var d = DateTime(anchor.year, anchor.month, anchor.day);
    if (intervalDays == 30 || intervalDays == 365) {
      // Calendar months/years keep the same day of month instead of drifting.
      final step = intervalDays == 30 ? 1 : 12;
      var i = 0;
      while (d.isBefore(day) && i < 2400) {
        i++;
        d = _addMonthsClamped(anchor, step * i);
      }
      return d;
    }
    if (d.isBefore(day)) {
      final n = (day.difference(d).inDays / intervalDays).ceil();
      d = d.add(Duration(days: n * intervalDays));
    }
    return d;
  }

  static DateTime _addMonthsClamped(DateTime a, int months) {
    final y = a.year + (a.month - 1 + months) ~/ 12;
    final m = (a.month - 1 + months) % 12 + 1;
    final last = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, a.day > last ? last : a.day);
  }
}

/// A raw message from the phone's inbox.
class RawSms {
  const RawSms({required this.id, required this.address, required this.body, required this.date});
  final int id;
  final String address;
  final String body;
  final DateTime date;
}

const _builtinNames = <String, Map<String, String>>{
  'om': {
    'Food & groceries': 'Nyaataa fi meeshaa manaa',
    'Transport': 'Geejjiba',
    'Airtime & internet': 'Kaardii bilbilaa fi interneetii',
    'Bills & utilities': 'Kaffaltii tajaajilaa',
    'Rent & home': 'Kiraa fi mana',
    'Health': 'Fayyaa',
    'Education': 'Barnoota',
    'Shopping': 'Bittaa',
    'Family & gifts': 'Maatii fi kennaa',
    'Transfers out': 'Maallaqa ergame',
    'Cash withdrawal': 'Maallaqa harkaa baafame',
    'Bank fees': 'Kaffaltii baankii',
    'Salary': 'Mindaa',
    'Money received': 'Maallaqa galee',
    'Other income': 'Galii biraa',
    'Car & fuel': "Konkolaataa fi boba'aa",
    'Charity & faith': 'Arjummaa fi amantaa',
    'Insurance': 'Inshuraansii',
    'Taxes & fees': 'Gibiraa fi kaffaltii mootummaa',
    'Other spending': 'Baasii biraa',
    'Loan repayment': 'Liqii deebisuu',
    'Loan received': 'Liqii argame',
  },
  'ti': {
    'Food & groceries': 'መግብን ሸቐጥን',
    'Transport': 'መጓዓዝያ',
    'Airtime & internet': 'ካርድን ኢንተርነትን',
    'Bills & utilities': 'ክፍሊታትን ኣገልግሎታትን',
    'Rent & home': 'ክራይን ገዛን',
    'Health': 'ጥዕና',
    'Education': 'ትምህርቲ',
    'Shopping': 'ዕድጊት',
    'Family & gifts': 'ስድራን ህያባትን',
    'Transfers out': 'ዝተላእከ ገንዘብ',
    'Cash withdrawal': 'ጥረ ገንዘብ ዝወጸ',
    'Bank fees': 'ክፍሊት ባንኪ',
    'Salary': 'ደሞዝ',
    'Money received': 'ዝኣተወ ገንዘብ',
    'Other income': 'ካልእ እቶት',
    'Car & fuel': 'መኪናን ነዳዲን',
    'Charity & faith': 'ምጽዋትን እምነትን',
    'Insurance': 'ኢንሹራንስ',
    'Taxes & fees': 'ግብርን ክፍሊታት መንግስትን',
    'Other spending': 'ካልእ ወጻኢ',
    'Loan repayment': 'ክፍሊት ልቓሕ',
    'Loan received': 'ዝተረኽበ ልቓሕ',
  },
  'so': {
    'Food & groceries': 'Cunto iyo raashin',
    'Transport': 'Gaadiid',
    'Airtime & internet': 'Kaarka iyo internetka',
    'Bills & utilities': 'Biilasha iyo adeegyada',
    'Rent & home': 'Kirada iyo guriga',
    'Health': 'Caafimaad',
    'Education': 'Waxbarasho',
    'Shopping': 'Wax iibsi',
    'Family & gifts': 'Qoys iyo hadiyado',
    'Transfers out': 'Lacag la diray',
    'Cash withdrawal': 'Lacag caddaan ah oo la qaatay',
    'Bank fees': 'Khidmadda bangiga',
    'Salary': 'Mushahar',
    'Money received': 'Lacag la helay',
    'Other income': 'Dakhli kale',
    'Car & fuel': 'Baabuur iyo shidaal',
    'Charity & faith': 'Sadaqo iyo diin',
    'Insurance': 'Caymis',
    'Taxes & fees': 'Canshuur iyo khidmadaha dowladda',
    'Other spending': 'Kharash kale',
    'Loan repayment': 'Bixinta amaahda',
    'Loan received': 'Amaah la helay',
  },
};
