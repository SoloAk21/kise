import 'dart:isolate';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../core/export/locked_files.dart';
import '../l10n/app_localizations.dart';
import '../platform/native.dart';
import 'passphrase_field.dart';
import 'widgets.dart';

/// What the person chose for an export: a password to lock it with, or null to leave it open; and
/// whether accounts that aren't their own go in too.
typedef ExportLock = ({String? password, bool others});

/// Asks before every export whether to lock the file, and for the password. Null if cancelled.
/// [zip]: the format can't lock itself, so a locked zip is saved and the dialog says how to open it.
/// [others]: there are payments on accounts that aren't the person's, so offer to include them.
Future<ExportLock?> askExportLock(BuildContext context, {bool zip = false, bool others = false}) async {
  final l = L.of(context);
  var include = false;
  final lock = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
      title: Text(l.exLockTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.exLockBody),
          if (others)
            SwitchTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.exOthers),
              value: include,
              onChanged: (v) => set(() => include = v),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            icon: const Icon(Icons.lock_outline, size: 18),
            label: Text(l.exLockYes),
            onPressed: () => Navigator.pop(ctx, true),
          ),
          const SizedBox(height: 4),
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.exLockNo)),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        ]),
      ),
    )),
  );
  if (lock == null) return null;
  if (!lock) return (password: null, others: include);
  if (!context.mounted) return null;
  final p = await askNewPassphrase(
    context,
    title: l.exPw,
    body: zip ? '${l.exPwBody}\n\n${l.exPwZip}' : l.exPwBody,
    action: l.next,
    minLength: minExportPassword,
    minBits: minExportBits,
    englishOnly: true,
  );
  return p == null ? null : (password: p, others: include);
}

/// Saves an export where the person picks, locked as they chose. A file that can't be locked throws
/// a [LockFailed] and nothing is saved.
Future<bool> saveExport(String name, String mime, Uint8List bytes, ExportLock lock) async {
  final password = lock.password;
  if (password == null) return Native.saveFile(name, mime, bytes);
  final kind = name.substring(name.lastIndexOf('.') + 1);
  final Uint8List locked;
  try {
    locked = await _lock(kind, name, bytes, password);
  } catch (_) {
    throw const LockFailed();
  }
  final own = kind == 'pdf' || kind == 'xlsx';
  return own ? Native.saveFile(name, mime, locked) : Native.saveFile('$name.zip', 'application/zip', locked);
}

class LockFailed implements Exception {
  const LockFailed();
}

Future<Uint8List> _lock(String kind, String name, Uint8List bytes, String password) => Isolate.run(
  () => switch (kind) {
    'pdf' => lockPdf(bytes, password),
    'xlsx' => lockXlsx(bytes, password),
    _ => lockedZip(name, bytes, password),
  },
);
