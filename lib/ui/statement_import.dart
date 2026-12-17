import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/csv/statement_import.dart';
import '../core/model/models.dart';
import '../core/sms/providers.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../platform/native.dart';
import 'theme.dart';
import 'widgets.dart';

/// Settings > Files and export > Import a statement: a PDF, CSV, TSV or Excel statement from the
/// bank, read on the phone, previewed, and added to one account without the rows its SMS already
/// brought in.
Future<void> importStatementFile(BuildContext context) async {
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final bytes = await Native.openFile();
  if (bytes == null || !context.mounted) return;
  List<StatementRow> rows;
  var source = '';
  try {
    if (_starts(bytes, '%PDF')) {
      final lines = await _pdfLines(context, bytes);
      if (lines == null) return;
      source = lines.take(60).join(' ');
      rows = rowsFromLines(lines);
    } else if (_starts(bytes, 'PK')) {
      final table = parseXlsx(bytes);
      source = table.take(20).map((r) => r.join(' ')).join(' ');
      rows = rowsFromTable(table);
    } else {
      final text = _decodeText(bytes);
      source = text.length > 3000 ? text.substring(0, 3000) : text;
      rows = rowsFromTable(parseDelimited(text));
    }
  } catch (_) {
    rows = const [];
  }
  if (!context.mounted) return;
  if (rows.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l.statementNothing)));
    return;
  }
  rows.sort((a, b) => a.at.compareTo(b.at));
  openPage(context, StatementPreviewScreen(rows: rows, providerGuess: detectProvider(source)));
}

bool _starts(Uint8List b, String magic) =>
    b.length >= magic.length && String.fromCharCodes(b.sublist(0, magic.length)) == magic;

/// UTF-8 (with or without BOM) or UTF-16 with a BOM, as Excel's "Unicode text" export writes.
String _decodeText(Uint8List b) {
  if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xFE) {
    final units = <int>[for (var i = 2; i + 1 < b.length; i += 2) b[i] | (b[i + 1] << 8)];
    return String.fromCharCodes(units);
  }
  if (b.length >= 2 && b[0] == 0xFE && b[1] == 0xFF) {
    final units = <int>[for (var i = 2; i + 1 < b.length; i += 2) (b[i] << 8) | b[i + 1]];
    return String.fromCharCodes(units);
  }
  return utf8.decode(b, allowMalformed: true);
}

/// Reads a PDF's text, asking for the statement's password when the bank locked it. The password
/// is used for this reading only and never stored.
Future<List<String>?> _pdfLines(BuildContext context, Uint8List bytes) async {
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);
  String? password;
  for (var attempt = 0; attempt < 4; attempt++) {
    try {
      return await Native.pdfText(bytes, password: password);
    } on PdfTextError catch (e) {
      if (!context.mounted) return null;
      if (e.reason == 'unsupported') {
        messenger.showSnackBar(SnackBar(content: Text(l.statementPdfUnsupported)));
        return null;
      }
      if (e.reason != 'password') {
        messenger.showSnackBar(SnackBar(content: Text(l.statementNothing)));
        return null;
      }
      password = await _askPassword(context, wrong: password != null);
      if (password == null) return null;
    }
  }
  return null;
}

Future<String?> _askPassword(BuildContext context, {required bool wrong}) {
  final l = L.of(context);
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(l.statementLocked),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(wrong ? l.statementWrongPassword : l.statementLockedBody),
        const SizedBox(height: 12),
        TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(labelText: l.statementPassword),
          onSubmitted: (v) => Navigator.pop(d, v),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(d, ctrl.text), child: Text(l.statementOpen)),
      ],
    ),
  ).whenComplete(ctrl.dispose);
}

class StatementPreviewScreen extends StatefulWidget {
  const StatementPreviewScreen({super.key, required this.rows, required this.providerGuess});
  final List<StatementRow> rows;
  final String providerGuess;

  @override
  State<StatementPreviewScreen> createState() => _StatementPreviewScreenState();
}

class _StatementPreviewScreenState extends State<StatementPreviewScreen> {
  int? _account;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = L.of(context);
    final lang = langOf(context);
    final theme = Theme.of(context);
    if (!s.isOpen) return const Scaffold();
    final accounts = s.accounts.where((a) => !a.hidden).toList();
    _account ??= (accounts.where((a) => a.providerId == widget.providerGuess).firstOrNull ?? accounts.firstOrNull)?.id;
    final dup = _account == null ? const <int>{} : s.repo.statementDuplicates(widget.rows, _account!);
    final rows = widget.rows;
    var inSum = 0.0, outSum = 0.0;
    for (var i = 0; i < rows.length; i++) {
      if (dup.contains(i)) continue;
      if (rows[i].direction == Direction.credit) {
        inSum += rows[i].amount;
      } else {
        outSum += rows[i].amount;
      }
    }
    final fresh = rows.length - dup.length;
    return Scaffold(
      appBar: AppBar(title: Text(l.statementImport)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 32), children: [
        Group(margin: EdgeInsets.zero, children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.statementFound(rows.length), style: theme.textTheme.titleMedium),
              Text('${shortDate(rows.first.at, lang)} – ${shortDate(rows.last.at, lang)}',
                  style: TextStyle(color: mutedOf(context))),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _account,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.statementInto),
                items: [
                  for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(accountLabel(a, lang))),
                ],
                onChanged: (v) => setState(() => _account = v),
              ),
              const SizedBox(height: 12),
              Text(l.statementNew(fresh), style: theme.textTheme.bodyLarge),
              if (dup.isNotEmpty) Text(l.statementAlready(dup.length), style: TextStyle(color: mutedOf(context))),
              const SizedBox(height: 4),
              Row(children: [
                if (inSum > 0)
                  Text('+${money(inSum, lang)}', style: TextStyle(color: positiveOf(context))),
                if (inSum > 0 && outSum > 0) const SizedBox(width: 12),
                if (outSum > 0)
                  Text('−${money(outSum, lang)}', style: TextStyle(color: negativeOf(context))),
              ]),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _account == null || fresh == 0
              ? null
              : () {
                  var added = 0;
                  s.mutate((r) => added = r.importStatement(rows, _account!));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.statementAdded(added))));
                  Navigator.pop(context);
                },
          child: Text(l.statementImportN(fresh)),
        ),
        const SizedBox(height: 16),
        Group(margin: EdgeInsets.zero, children: [
          for (var i = 0; i < rows.length && i < 200; i++)
            ListTile(
              dense: true,
              title: Text(rows[i].details ?? '—', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(dup.contains(i) ? '${shortDate(rows[i].at, lang)} · ${l.statementInKise}' : shortDate(rows[i].at, lang)),
              trailing: Text(
                money(rows[i].direction == Direction.credit ? rows[i].amount : -rows[i].amount, lang, signed: true),
                style: TextStyle(
                  color: dup.contains(i)
                      ? mutedOf(context)
                      : rows[i].direction == Direction.credit
                          ? positiveOf(context)
                          : negativeOf(context),
                  decoration: dup.contains(i) ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}
