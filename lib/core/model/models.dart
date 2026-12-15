/// Plain data types shared by the parser, repository, analytics and UI.
/// Nothing here does I/O.
library;

enum Direction { debit, credit }

enum TxKind { transfer, payment, deposit, withdrawal, airtime, bill, loan, other }

Direction directionFromName(String s) =>
    Direction.values.firstWhere((d) => d.name == s, orElse: () => Direction.debit);

TxKind kindFromName(String s) =>
    TxKind.values.firstWhere((k) => k.name == s, orElse: () => TxKind.other);

/// Result of parsing one SMS. Amounts are in birr.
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

  double get totalCharges => fee + vat;

  @override
  String toString() =>
      'ParsedSms($providerId ${direction.name} ${kind.name} $amount fee=$fee vat=$vat '
      'bal=$balance cp=$counterparty ref=$reference acct=$accountHint)';
}

class Account {
  const Account({
    required this.id,
    required this.providerId,
    required this.label,
    this.numberHint = '',
    this.balance,
    this.balanceAt,
    this.hidden = false,
  });
  final int id;
  final String providerId;
  final String label;
  final String numberHint;
  final double? balance;
  final DateTime? balanceAt;
  final bool hidden;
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

  String label(String languageCode) =>
      languageCode == 'am' && nameAm.isNotEmpty ? nameAm : name;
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

  /// Signed amount from the owner's point of view (charges included for debits).
  double get signed => direction == Direction.credit ? amount : -(amount + fee + vat);

  Tx copyWith({int? categoryId, bool clearCategory = false, String? note, bool? excluded,
      double? amount, Direction? direction, String? counterparty, DateTime? occurredAt}) {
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
  const Budget({required this.id, required this.categoryId, required this.monthlyLimit});
  final int id;
  final int categoryId;
  final double monthlyLimit;
}

class Goal {
  const Goal({required this.id, required this.name, required this.target, this.saved = 0, this.deadline});
  final int id;
  final String name;
  final double target;
  final double saved;
  final DateTime? deadline;

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();
}

/// A raw message from the phone's inbox.
class RawSms {
  const RawSms({required this.id, required this.address, required this.body, required this.date});
  final int id;
  final String address;
  final String body;
  final DateTime date;
}
