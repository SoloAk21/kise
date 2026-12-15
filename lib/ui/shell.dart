import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'activity_screen.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart' show offerCloudRestore;
import 'tx_screens.dart' show openAddTransaction;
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerCloudRestore(context);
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
    if (a == 'add') openAddTransaction(context);
    if (a == 'plan') go(2);
  }

  void go(int i) => setState(() => index = i);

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

/// A floating deep-green bar: the selected tab opens into a green pill with its name,
/// the others stay as quiet icons.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.index, required this.onTap, required this.items});
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(color: deepOf(context), borderRadius: BorderRadius.circular(32)),
        child: Row(children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              flex: i == index ? 3 : 2,
              child: Semantics(
                selected: i == index,
                button: true,
                label: items[i].$3,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      height: 44,
                      padding: EdgeInsets.symmetric(horizontal: i == index ? 14 : 10),
                      decoration: BoxDecoration(
                        color: i == index ? Kc.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(i == index ? items[i].$2 : items[i].$1,
                            size: 22, color: i == index ? Colors.white : Colors.white.withValues(alpha: 0.6)),
                        if (i == index) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(items[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: theme.textTheme.labelLarge
                                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
