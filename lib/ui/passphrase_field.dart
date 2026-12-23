import 'package:material_ui/material_ui.dart';

import '../core/crypto/crypto.dart';
import '../core/export/locked_files.dart' show exportPasswordLetters;
import '../l10n/app_localizations.dart';
import '../main.dart' show AppScope;
import '../platform/native.dart';
import 'theme.dart';

const minPassphraseLength = 10;

/// Passphrase + confirmation with a strength meter and an optional generator.
class NewPassphraseFields extends StatefulWidget {
  const NewPassphraseFields({super.key, required this.onChanged, this.allowGenerate = true, this.minBits = 0,
      this.minLength = minPassphraseLength, this.englishOnly = false});

  /// Called with the passphrase when both fields are valid and match, else null.
  final ValueChanged<String?> onChanged;
  final bool allowGenerate;

  /// Weaker ones are not accepted (see [estimateBits]).
  final double minBits;
  final int minLength;

  /// Only letters, numbers and signs of an English keyboard: other programs must read them alike.
  final bool englishOnly;

  @override
  State<NewPassphraseFields> createState() => _NewPassphraseFieldsState();
}

class _NewPassphraseFieldsState extends State<NewPassphraseFields> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _show = false;
  String? _generated;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _changed() {
    final ok = _a.text.length >= widget.minLength &&
        estimateBits(_a.text) >= widget.minBits &&
        (!widget.englishOnly || exportPasswordLetters(_a.text)) &&
        _a.text == _b.text;
    widget.onChanged(ok ? _a.text : null);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final bits = estimateBits(_a.text);
    final (label, color, ratio) = bits < 45
        ? (l.strengthWeak, Kc.negative, 0.25)
        : bits < 70
        ? (l.strengthOk, Kc.warning, 0.6)
        : (l.strengthStrong, Kc.positive, 1.0);
    String? error;
    if (_a.text.isNotEmpty) {
      if (widget.englishOnly && !exportPasswordLetters(_a.text)) {
        error = l.pwEnglishOnly;
      } else if (_a.text.length < widget.minLength) {
        error = l.pwMinLength(widget.minLength);
      } else if (bits < widget.minBits) {
        error = l.pwTooEasy;
      }
    }
    String? error2;
    if (_b.text.isNotEmpty && _a.text != _b.text) error2 = l.passphraseMismatch;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _a,
          obscureText: !_show,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(
            labelText: l.passphrase,
            errorText: error,
            errorMaxLines: 3,
            suffixIcon: IconButton(
              tooltip: _show ? L.of(context).hide : L.of(context).show,
              icon: Icon(_show ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _show = !_show),
            ),
          ),
          onChanged: (_) {
            _generated = null;
            _changed();
          },
        ),
        if (_a.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(value: ratio, color: color, minHeight: 4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: _b,
          obscureText: !_show,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(labelText: l.confirmPassphrase, errorText: error2),
          onChanged: (_) {
            _generated = null;
            _changed();
          },
        ),
        if (_generated != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    _generated!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 0.5),
                  ),
                ),
                IconButton(
                  tooltip: l.copy,
                  icon: const Icon(Icons.copy_outlined, size: 20),
                  onPressed: () async {
                    // Marked sensitive so Android hides it from the clipboard preview; cleared after a minute.
                    await Native.copySensitive(_generated!);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.copied)));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(l.writeItDown, style: Theme.of(context).textTheme.bodySmall),
        ] else if (widget.allowGenerate) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l.generate),
              onPressed: () {
                final k = generateRecoveryKey();
                _a.text = k;
                _b.text = k;
                _generated = k;
                _changed();
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Asks for an existing passphrase. [check] returns an error message, or null when the passphrase worked;
/// the dialog stays open on an error so the person can try again. Returns the accepted passphrase, or null.
Future<String?> askPassphrase(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  Future<String?> Function(String)? check,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _AskPassphrase(title: title, body: body, action: action, check: check),
  );
}

class _AskPassphrase extends StatefulWidget {
  const _AskPassphrase({required this.title, this.body, required this.action, this.check});
  final String title;
  final String? body;
  final String action;
  final Future<String?> Function(String)? check;
  @override
  State<_AskPassphrase> createState() => _AskPassphraseState();
}

class _AskPassphraseState extends State<_AskPassphrase> {
  final _c = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_c.text.isEmpty || _busy) return;
    final check = widget.check;
    if (check == null) return Navigator.pop(context, _c.text);
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await check(_c.text);
    if (!mounted) return;
    if (err == null) return Navigator.pop(context, _c.text);
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.body != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(widget.body!)),
          TextField(
            controller: _c,
            enabled: !_busy,
            obscureText: true,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(labelText: l.passphrase, errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: Text(l.cancel)),
        _busy
            ? const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            : TextButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}

/// Asks for a new passphrase (with confirmation). Returns null if cancelled.
Future<String?> askNewPassphrase(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool allowGenerate = true,
  double minBits = 0,
  int minLength = minPassphraseLength,
  bool englishOnly = false,
}) {
  String? value;
  final l = L.of(context);
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(body),
              const SizedBox(height: 16),
              NewPassphraseFields(
                allowGenerate: allowGenerate,
                minBits: minBits,
                minLength: minLength,
                englishOnly: englishOnly,
                onChanged: (v) => setState(() => value = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          TextButton(onPressed: value == null ? null : () => Navigator.pop(ctx, value), child: Text(action)),
        ],
      ),
    ),
  );
}

/// Sets the backup password, then shows the recovery key once. The key must be ticked as saved
/// before the dialog closes, because Kise does not keep it.
Future<void> setUpBackupPassword(BuildContext context) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  final p = await askNewPassphrase(
    context,
    title: l.bkPw,
    body: l.bkPwBody,
    action: l.next,
    allowGenerate: false, // The recovery key comes next; two generated codes would confuse.
    minBits: 45,
  );
  if (p == null || !context.mounted) return;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
  );
  final String key;
  try {
    key = await s.setBackupPassword(p);
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
  if (context.mounted) await _showRecoveryKey(context, key);
}

/// "Make a new recovery key", for when the old one may have been seen. The password stays the same.
Future<void> renewRecoveryKey(BuildContext context) async {
  final s = AppScope.read(context);
  final l = L.of(context);
  String? key;
  await askPassphrase(
    context,
    title: l.bkNewKey,
    body: l.bkNewKeyAsk,
    action: l.next,
    check: (p) async => (key = await s.renewRecoveryKey(p)) == null ? l.bkPwWrong : null,
  );
  if (key != null && context.mounted) await _showRecoveryKey(context, key!);
}

Future<void> _showRecoveryKey(BuildContext context, String key) async {
  final l = L.of(context);
  var saved = false;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(l.bkKeyTitle),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.bkKeyBody),
              const SizedBox(height: 16),
              SelectableText(key, style: Theme.of(ctx).textTheme.titleLarge),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: Text(l.copy),
                  onPressed: () => Native.copySensitive(key),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: saved,
                title: Text(l.bkKeySaved),
                onChanged: (v) => set(() => saved = v ?? false),
              ),
            ]),
          ),
          actions: [FilledButton(onPressed: saved ? () => Navigator.pop(ctx) : null, child: Text(l.done))],
        ),
      ),
    ),
  );
}
