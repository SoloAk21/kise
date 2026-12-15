import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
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
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
        child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet), label: l.home),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long), label: l.activity),
          NavigationDestination(icon: const Icon(Icons.flag_outlined), selectedIcon: const Icon(Icons.flag), label: l.plan),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights),
              label: l.reports),
        ],
      ),
      ),
    );
  }
}
