import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../main.dart' show AppScope;
import 'activity_screen.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart' show offerCloudRestore;
import 'receipt_flow.dart';
import 'shared_text.dart';
import 'resume.dart';
import 'tx_screens.dart' show openAddTransaction;
import 'widgets.dart' show openPage;
import '../platform/native.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    // Unlocked soon after locking: back to the tab and pages that were open.
    final back = Resume.take();
    if (back != null) index = back.tab;
    Resume.tab = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (back != null && mounted) {
        for (final p in back.pages) {
          openPage(context, p);
        }
      }
      offerCloudRestore(context);
      AppScope.read(context).upgradeCloudBackup();
      _takeAction();
    });
    Native.onAction = _takeAction;
  }

  @override
  void dispose() {
    if (Native.onAction == _takeAction) Native.onAction = null;
    super.dispose();
  }

  /// Widget, app-shortcut and budget-alert taps.
  Future<void> _takeAction() async {
    final a = await Native.takeAction();
    if (!mounted || a == null) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (a == 'receipt') {
      final pdf = await Native.takeSharedPdf();
      if (pdf != null && mounted) await openReceiptPdf(context, pdf);
      return;
    }
    if (a.startsWith('share:')) {
      await openSharedText(context, a.substring(6));
      return;
    }
    if (a == 'add') openAddTransaction(context);
    if (a == 'plan') go(2);
    if (a == 'activity') go(1);
  }

  void go(int i) => setState(() => Resume.tab = index = i);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: IndexedStack(index: index, children: const [HomeScreen(), ActivityScreen(), PlanScreen(), ReportsScreen()]),
      bottomNavigationBar: _TabBar(
        index: index,
        onTap: go,
        items: [
          (Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, l.home),
          (Icons.receipt_long_outlined, Icons.receipt_long, l.activity),
          (Icons.flag_outlined, Icons.flag, l.plan),
          (Icons.insights_outlined, Icons.insights, l.reports),
        ],
      ),
    );
  }
}

/// Bottom bar: icons on black above a hairline, the selected one sits in a soft green pill with
/// its label bold underneath; the others stay grey.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onTap, required this.items});
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].$3,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onTap(i),
                      radius: 40,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            width: i == index ? 64 : 48,
                            height: 34,
                            decoration: BoxDecoration(
                              color: i == index ? green.withValues(alpha: 0.18) : Colors.transparent,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: Icon(
                              i == index ? items[i].$2 : items[i].$1,
                              size: 24,
                              color: i == index ? green : muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[i].$3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: i == index ? theme.colorScheme.onSurface : muted,
                              fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
