/// Thin wrappers over the app's own Kotlin code (android/app/src/main/kotlin).
/// No third-party plugin touches SMS, keys or files.
library;

import 'package:flutter/services.dart';

import '../core/model/models.dart';

class Native {
  static const _ch = MethodChannel('kise/native');

  // ---------------------------------------------------------------- SMS
  static Future<bool> hasSmsPermission() async => await _ch.invokeMethod<bool>('sms.hasPermission') ?? false;

  static Future<bool> requestSmsPermission() async => await _ch.invokeMethod<bool>('sms.requestPermission') ?? false;

  /// Inbox messages with id > [sinceId] whose sender matches one of [senders]
  /// (normalised aliases). Filtering happens in Kotlin so personal messages are
  /// never copied into the Dart side.
  /// Senders Kise does not know whose messages look like money alerts, busiest first.
  static Future<List<SenderHint>> findSenders(List<String> known) async {
    final list = await _ch.invokeListMethod<Map<Object?, Object?>>('sms.senders', {'known': known}) ?? const [];
    return [
      for (final m in list)
        SenderHint(
          address: m['address'] as String? ?? '',
          count: (m['count'] as num?)?.toInt() ?? 0,
          money: (m['money'] as num?)?.toInt() ?? 0,
          sample: m['sample'] as String? ?? '',
          last: DateTime.fromMillisecondsSinceEpoch((m['date'] as num?)?.toInt() ?? 0),
        ),
    ];
  }

  /// A statement drawn as a PDF by Android itself; returns the file's bytes.
  static Future<Uint8List> statementPdf({
    required String title,
    required String subtitle,
    required List<String> summary,
    required List<String> header,
    required List<List<String>> rows,
    required List<double> widths,
    required List<bool> right,
    required String footer,
    List<String> tones = const [],
    String owner = '',
  }) async => (await _ch.invokeMethod<Uint8List>('pdf.statement', {
    'title': title,
    'subtitle': subtitle,
    'summary': summary,
    'header': header,
    'rows': rows,
    'widths': widths,
    'right': right,
    'footer': footer,
    'tones': tones,
    'owner': owner,
  }))!;

  /// Messages from exactly these senders received after [since] (phone package news).
  static Future<List<RawSms>> readRecentSms({required DateTime since, required List<String> senders}) async {
    final list =
        await _ch.invokeListMethod<Map<Object?, Object?>>('sms.recent', {
          'sinceMs': since.millisecondsSinceEpoch,
          'senders': senders,
        }) ??
        const [];
    return [
      for (final m in list)
        RawSms(
          id: (m['id'] as num).toInt(),
          address: m['address'] as String? ?? '',
          body: m['body'] as String? ?? '',
          date: DateTime.fromMillisecondsSinceEpoch((m['date'] as num).toInt()),
        ),
    ];
  }

  static Future<List<RawSms>> readSms({required int sinceId, required List<String> senders}) async {
    final list =
        await _ch.invokeListMethod<Map<Object?, Object?>>('sms.read', {'sinceId': sinceId, 'senders': senders}) ??
        const [];
    return [
      for (final m in list)
        RawSms(
          id: (m['id'] as num).toInt(),
          address: m['address'] as String? ?? '',
          body: m['body'] as String? ?? '',
          date: DateTime.fromMillisecondsSinceEpoch((m['date'] as num).toInt()),
        ),
    ];
  }

  // ---------------------------------------------------------------- keystore
  /// Encrypts [data] with a non-exportable AES-256-GCM key in the Android Keystore.
  static Future<Uint8List> keystoreWrap(Uint8List data) async =>
      (await _ch.invokeMethod<Uint8List>('keystore.wrap', {'data': data}))!;

  static Future<Uint8List> keystoreUnwrap(Uint8List data) async =>
      (await _ch.invokeMethod<Uint8List>('keystore.unwrap', {'data': data}))!;

  static Future<void> keystoreDelete() => _ch.invokeMethod('keystore.delete');

  // ---------------------------------------------------------------- auth
  static Future<void> copySensitive(String text) => _ch.invokeMethod('clip.sensitive', {'text': text});

  static Future<bool> canAuthenticate() async => await _ch.invokeMethod<bool>('auth.available') ?? false;

  /// Shows the system biometric / device PIN prompt.
  static Future<bool> authenticate(String title, String subtitle) async =>
      await _ch.invokeMethod<bool>('auth.prompt', {'title': title, 'subtitle': subtitle}) ?? false;

  // ---------------------------------------------------------------- files (Storage Access Framework)
  /// Lets the user choose where to save [bytes] (phone storage or any storage
  /// app such as Google Drive or Nextcloud). Returns false if cancelled.
  static Future<bool> saveFile(String name, String mime, Uint8List bytes) async =>
      await _ch.invokeMethod<bool>('files.save', {'name': name, 'mime': mime, 'bytes': bytes}) ?? false;

  /// Lets the user pick a file; returns its bytes or null if cancelled.
  static Future<Uint8List?> openFile() => _ch.invokeMethod<Uint8List>('files.open');

  /// Lets the user pick a folder for automatic backups; returns a persisted URI.
  static Future<String?> pickFolder() => _ch.invokeMethod<String>('files.pickFolder');

  static Future<void> writeToFolder(String treeUri, String name, Uint8List bytes, {int keep = 5}) =>
      _ch.invokeMethod('files.writeToFolder', {'uri': treeUri, 'name': name, 'bytes': bytes, 'keep': keep});

  /// Lets the user create one backup file in any storage app (Google Drive included), writes
  /// [bytes] to it and keeps write access; returns its URI or null if cancelled.
  static Future<String?> linkFile(String name, Uint8List bytes) =>
      _ch.invokeMethod<String>('files.linkFile', {'name': name, 'bytes': bytes});

  static Future<void> writeFile(String uri, Uint8List bytes) =>
      _ch.invokeMethod('files.writeFile', {'uri': uri, 'bytes': bytes});

  static Future<String?> folderName(String treeUri) => _ch.invokeMethod<String>('files.folderName', {'uri': treeUri});

  // ---------------------------------------------------------------- system
  static Future<String> databasePath() async => (await _ch.invokeMethod<String>('sys.dbPath'))!;

  /// Test builds made with --dart-define=KISE_SCREENSHOTS=true never set FLAG_SECURE, so screens can be captured.
  static const _screenshotBuild = bool.fromEnvironment('KISE_SCREENSHOTS');
  static Future<void> setSecureWindow(bool on) => _ch.invokeMethod('sys.secure', {'on': on && !_screenshotBuild});

  /// How far (pixels) the system bars push Kise's view below the window's middle. Only places the
  /// launch animation, so any failure means 0 and never holds up the start.
  static Future<double> launchShift() async {
    try {
      return await _ch.invokeMethod<double>('sys.launchShift') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> deleteDatabaseFiles() => _ch.invokeMethod('sys.deleteDb');

  /// The one file Android's backup copies to the user's Google account (already encrypted by us).
  static Future<String> cloudBackupPath() async => (await _ch.invokeMethod<String>('sys.cloudPath'))!;
  static Future<void> cloudBackupChanged() => _ch.invokeMethod('sys.cloudChanged');
  static Future<String> cloudKeyPath() async => (await _ch.invokeMethod<String>('sys.cloudKeyPath'))!;

  /// Android 9+ with a screen lock: Google's phone backup is end-to-end encrypted.
  static Future<bool> autoBackupOk() async => await _ch.invokeMethod<bool>('sys.autoBackupOk') ?? false;

  // ---------------------------------------------------------------- live updates
  /// Calls [onChange] while the app is open whenever the SMS inbox changes.
  static void onSmsChanged(void Function() onChange) => _ch.setMethodCallHandler((call) async {
    if (call.method == 'sms.changed') onChange();
    if (call.method == 'app.action') onAction?.call();
  });

  /// Called when the widget, an app shortcut or a notification asks for a screen while Kise is open.
  static void Function()? onAction;

  /// "add" or "plan" from the widget, app shortcuts or a budget alert; null when there is none.
  static Future<String?> takeAction() => _ch.invokeMethod<String>('app.takeAction');

  /// The receipt PDF shared or opened with Kise, taken once.
  static Future<Uint8List?> takeSharedPdf() => _ch.invokeMethod<Uint8List>('app.takePdf');

  /// Text for the home-screen widget, already formatted (and masked when amounts are hidden).
  static Future<void> updateWidget(String label, String value, String sub) =>
      _ch.invokeMethod('widget.update', {'label': label, 'value': value, 'sub': sub});

  static Future<void> budgetAlert(int id, String channel, String title, String text) =>
      _ch.invokeMethod('alerts.budget', {'id': id, 'channel': channel, 'title': title, 'text': text});

  /// Asks for RECEIVE_SMS and, on Android 13+, POST_NOTIFICATIONS.
  static Future<bool> requestAlertPermissions() async => await _ch.invokeMethod<bool>('alerts.request') ?? false;
  static Future<bool> alertsAllowed() async => await _ch.invokeMethod<bool>('alerts.allowed') ?? false;

  /// What the SMS receiver needs while the app is closed: no financial data.
  /// Brand-green pop-up card over other apps: on only when switched on and "display over apps" is granted.
  static Future<void> openBackupSettings() => _ch.invokeMethod('backup.settings');
  static Future<void> openLockSettings() => _ch.invokeMethod('lock.settings');
  static Future<bool> batteryOk() async => await _ch.invokeMethod<bool>('battery.ok') ?? true;
  static Future<void> openBatterySettings() => _ch.invokeMethod('battery.open');
  static Future<void> shareText(String subject, String text) =>
      _ch.invokeMethod('share.text', {'subject': subject, 'text': text});

  /// Only Kise's own GitHub pages; opens in the browser, Kise itself stays offline.
  /// The text lines of a PDF statement, read by Android itself. Throws [PdfTextError] when the file
  /// is locked ("password"), this phone cannot read PDF text ("unsupported") or it is damaged.
  static Future<List<String>> pdfText(Uint8List bytes, {String? password}) async {
    final r = await _ch.invokeMapMethod<String, Object?>('pdf.text', {'bytes': bytes, 'password': password});
    final error = r?['error'] as String?;
    if (error != null || r == null) throw PdfTextError(error ?? 'unreadable');
    return (r['lines'] as List).cast<String>();
  }

  /// Every permission this installed copy asks Android for.
  static Future<List<String>> permissions() async => await _ch.invokeListMethod<String>('sys.permissions') ?? const [];

  /// SHA-256 of the certificate this copy is signed with, in groups of four.
  static Future<String> signer() async => await _ch.invokeMethod<String>('sys.signer') ?? '';

  /// Android's own page about Kise (permissions, storage, uninstall).
  static Future<void> openAppInfo() => _ch.invokeMethod('sys.appInfo');

  /// Opens a bank's receipt page in the browser (https only).
  static Future<void> openReceipt(String url) => _ch.invokeMethod('open.receipt', {'url': url});

  static Future<void> openUrl(String url) => _ch.invokeMethod('open.url', {'url': url});

  /// Whether this copy came from Google Play, which then also delivers its updates.
  static Future<bool> fromPlay() async => await _ch.invokeMethod<bool>('app.fromPlay') ?? false;

  /// Kise's page in Google Play for a copy from there, otherwise the GitHub download page.
  static Future<void> openUpdate() => _ch.invokeMethod('open.update');
  static Future<String> appVersion() async => await _ch.invokeMethod<String>('app.version') ?? '';
  static Future<bool> popupState() async => await _ch.invokeMethod<bool>('popup.state') ?? false;
  static Future<bool> setPopup(bool on) async => await _ch.invokeMethod<bool>('popup.set', {'on': on}) ?? false;

  /// Whether Android lets Kise draw over other apps (the pop-up card needs it).
  static Future<bool> popupAllowed() async => await _ch.invokeMethod<bool>('popup.allowed') ?? false;

  static Future<void> configureAlerts({
    required bool on,
    required bool hide,
    required Map<String, String> senders,
    List<String> dropped = const [],
    required String publicText,
    required String channel,
    required String balanceLabel,
    List<String> labels = const [],
  }) => _ch.invokeMethod('alerts.configure', {
    'on': on,
    'hide': hide,
    'senders': senders,
    'dropped': dropped,
    'public': publicText,
    'channel': channel,
    'balance': balanceLabel,
    'labels': labels,
  });
}

/// A sender on the phone that may be a bank Kise doesn't know yet.
class SenderHint {
  const SenderHint({
    required this.address,
    required this.count,
    required this.money,
    required this.sample,
    required this.last,
  });
  final String address;
  final int count;
  final int money;
  final String sample;
  final DateTime last;
}

class PdfTextError implements Exception {
  const PdfTextError(this.reason);

  /// "password", "unsupported" or "unreadable".
  final String reason;
}
