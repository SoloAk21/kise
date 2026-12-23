import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/calendar/calendar.dart';
import '../core/csv/xlsx_export.dart';
import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'export_lock.dart';
import 'theme.dart';
import 'widgets.dart';

enum StatementFormat { pdf, xlsx }

/// Asks which month (or everything), then saves a PDF statement or an Excel workbook through the
/// system file picker. Exports always show real amounts, even when amounts are hidden on screen.
Future<bool> exportStatement(BuildContext context, StatementFormat format) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final lang = langOf(context);
  final now = DateTime.now();
  final months = [for (var i = 0; i < 12; i++) monthStartIn(addMonths(now, -i))];
  final pick = await showModalBottomSheet<DateTime?>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => ListView(shrinkWrap: true, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        child: Text(l.statementWhich, style: Theme.of(ctx).textTheme.titleLarge),
      ),
      if (format == StatementFormat.xlsx)
        ListTile(title: Text(l.statementAll), onTap: () => Navigator.pop(ctx, DateTime(1900))),
      for (final m in months) ListTile(title: Text(monthName(m, lang)), onTap: () => Navigator.pop(ctx, m)),
    ]),
  );
  if (pick == null) return false;
  if (!context.mounted) return false;
  final lock = await askExportLock(context, others: s.txs.any((t) => t.apart));
  if (lock == null) return false;
  final all = pick.year == 1900;
  final from = all ? DateTime(1900) : pick;
  final to = all ? DateTime(9999) : monthEndIn(pick);
  final txs = s.txs.where((t) => (lock.others || !t.apart) && !t.occurredAt.isBefore(from) && t.occurredAt.isBefore(to)).toList();
  final label = all ? l.statementAll : monthName(pick, lang);
  final file = 'kise-${all ? 'all' : DateFormat('yyyy-MM').format(pick)}';
  String cat(int? id) => s.category(id)?.label(lang) ?? '';
  String bank(Tx t) {
    final a = s.account(t.accountId);
    return a == null ? providerName(t.providerId, lang) : accountLabel(a, lang);
  }

  if (format == StatementFormat.xlsx) {
    final bytes = transactionsToXlsx(txs,
        categoryName: cat,
        accountName: bank,
        header: [l.colDate, l.account, l.moneyIn, l.moneyOut, l.colFees, l.balanceAfter, l.colDetails, l.category,
          l.reference, l.note],
        title: l.statementTitle(label),
        subtitle: [
          if (s.profileName != null) s.profileName!,
          l.statementMade(DateFormat('yyyy-MM-dd HH:mm').format(now)),
          l.statementFooter,
        ].join('  ·  '),
        logoPng: (await rootBundle.load('assets/brand/kise-logo-192.png')).buffer.asUint8List());
    return saveExport('$file.xlsx', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', bytes, lock);
  }

  final n = NumberFormat('#,##0.00', 'en');
  var inc = 0.0, out = 0.0, fees = 0.0;
  final rows = <List<String>>[];
  for (final t in txs.reversed) {
    if (t.excluded) continue;
    final credit = t.direction == Direction.credit;
    if (credit) {
      inc += t.amount;
    } else {
      out += t.amount;
    }
    fees += t.fee + t.vat;
    rows.add([
      // Messages without a time (imported rows) show the date alone.
      t.occurredAt.hour == 0 && t.occurredAt.minute == 0
          ? DateFormat('dd MMM yyyy').format(t.occurredAt)
          : DateFormat('dd MMM yyyy  HH:mm').format(t.occurredAt),
      bank(t),
      [t.counterparty, cat(t.categoryId)].where((e) => e != null && e.isNotEmpty).join(' · '),
      credit ? n.format(t.amount) : '',
      credit ? '' : n.format(t.amount),
      t.fee + t.vat > 0 ? n.format(t.fee + t.vat) : '',
      t.balanceAfter == null ? '' : n.format(t.balanceAfter),
    ]);
  }
  final bytes = await Native.statementPdf(
    title: l.statementTitle(label),
    subtitle: l.statementMade(DateFormat('yyyy-MM-dd HH:mm').format(now)),
    // "Label<TAB>Value": drawn as summary cards.
    summary: [
      '${l.moneyIn}\t${n.format(inc)} ${l.currency}',
      '${l.moneyOut}\t${n.format(out)} ${l.currency}',
      '${l.colFees}\t${n.format(fees)} ${l.currency}',
      '${l.statementNet}\t${n.format(inc - out - fees)} ${l.currency}',
    ],
    header: [l.colDate, l.account, l.colDetails, l.moneyIn, l.moneyOut, l.colFees, l.balanceAfter],
    rows: rows,
    widths: const [14, 13, 29, 11, 11, 7, 15],
    right: const [false, false, false, true, true, true, true],
    footer: l.statementFooter,
    tones: const ['muted', '', '', 'in', 'out', 'out', ''],
    owner: s.profileName ?? '',
  );
  return saveExport('$file.pdf', 'application/pdf', bytes, lock);
}
