import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import '../security/key_manager.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pass = TextEditingController();
  bool _working = false;
  String? _error;
  bool _prompted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = AppScope.read(context);
    if (!_prompted && s.mode == ProtectionMode.device) {
      _prompted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _device());
    }
  }

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  Future<void> _device() async {
    final l = L.of(context);
    setState(() => _working = true);
    try {
      await AppScope.read(context).unlockDevice(title: l.unlockTitle, subtitle: l.unlockReason);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _passphrase() async {
    final l = L.of(context);
    setState(() {
      _working = true;
      _error = null;
    });
    final ok = await AppScope.read(context).unlockPassphrase(_pass.text);
    if (!mounted) return;
    setState(() {
      _working = false;
      if (!ok) _error = l.wrongPassphrase;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = AppScope.of(context);
    final theme = Theme.of(context);
    final passMode = s.mode == ProtectionMode.passphrase;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Icon(Icons.lock_outline, size: 48, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(l.unlockTitle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 32),
                  if (passMode) ...[
                    TextField(
                      controller: _pass,
                      obscureText: true,
                      autofocus: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      decoration: InputDecoration(labelText: l.passphrase, errorText: _error),
                      onSubmitted: (_) => _passphrase(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _working
                      ? const Center(child: CircularProgressIndicator())
                      : FilledButton.icon(
                          icon: Icon(passMode ? Icons.lock_open : Icons.fingerprint),
                          label: Text(l.unlock),
                          onPressed: passMode ? _passphrase : _device,
                        ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
