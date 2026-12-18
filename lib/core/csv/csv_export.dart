library;

import '../model/models.dart';

String _cell(Object? v) {
  var s = v?.toString() ?? '';
  // Neutralise spreadsheet formulas (CSV injection).
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0]) && double.tryParse(s) == null) s = "'$s";
  if (s.contains(RegExp(r'[",\n\r]'))) s = '"${s.replaceAll('"', '""')}"';
  return s;
}

/// RFC 4180 CSV, UTF-8 with BOM so Excel shows Amharic correctly.
String transactionsToCsv(
  List<Tx> txs, {
  required String Function(int? categoryId) categoryName,
  required String Function(String providerId) providerName,
}) {
  final b = StringBuffer('﻿');
  b.writeln(
    [
      'date',
      'provider',
      'direction',
      'type',
      'amount',
      'fee',
      'vat',
      'balance_after',
      'counterparty',
      'category',
      'reference',
      'note',
      'excluded',
    ].join(','),
  );
  for (final t in txs) {
    b.writeln(
      [
        t.occurredAt.toIso8601String(),
        providerName(t.providerId),
        t.direction.name,
        t.kind.name,
        t.amount.toStringAsFixed(2),
        t.fee.toStringAsFixed(2),
        t.vat.toStringAsFixed(2),
        t.balanceAfter?.toStringAsFixed(2),
        t.counterparty,
        categoryName(t.categoryId),
        t.reference,
        t.note,
        t.excluded ? 'yes' : 'no',
      ].map(_cell).join(','),
    );
  }
  return b.toString();
}
