import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart';
import 'theme.dart';
import 'widgets.dart';

/// Shown when the saved data will not open: says what happened, and lets the person try again or,
/// when the key is lost for good, start again from a backup and their inbox.
class UnreadableScreen extends StatefulWidget {
  const UnreadableScreen({super.key});
  @override
  State<UnreadableScreen> createState() => _UnreadableScreenState();
}

class _UnreadableScreenState extends State<UnreadableScreen> {
  bool _working = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => _working = true);
    try {
      await f();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _startOver() async {
    final l = L.of(context);
    final s = AppScope.read(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.recFresh),
        content: Text(l.recConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.recFresh)),
        ],
      ),
    );
    if (ok == true) await _run(s.startOver);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = AppScope.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Center(child: KiseLogo(size: 72)),
              const SizedBox(height: 20),
              Text(l.recTitle, textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                s.unreadableForGood ? l.recBody : l.recBodyRetry,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(color: mutedOf(context)),
              ),
              const SizedBox(height: 32),
              if (_working)
                const Center(child: CircularProgressIndicator())
              else ...[
                FilledButton(onPressed: () => _run(s.retryOpen), child: Text(l.recRetry)),
                if (s.unreadableForGood) ...[
                  const SizedBox(height: 8),
                  TextButton(onPressed: _startOver, child: Text(l.recFresh)),
                ],
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
