import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'activity_screen.dart';
import 'home_screen.dart';
import 'plan_screen.dart';
import 'recurring_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart' show offerCloudRestore;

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
    WidgetsBinding.instance.addPostFrameCallback((_) => offerCloudRestore(context));
  }

  void go(int i) => setState(() => index = i);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: IndexedStack(index: index, children: const [HomeScreen(), ActivityScreen(), PlanScreen(), RecurringScreen(), ReportsScreen()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet), label: l.home),
          NavigationDestination(icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long), label: l.activity),
          NavigationDestination(icon: const Icon(Icons.flag_outlined), selectedIcon: const Icon(Icons.flag), label: l.plan),
          NavigationDestination(icon: const Icon(Icons.event_repeat_outlined),
              selectedIcon: const Icon(Icons.event_repeat), label: l.recurringTab),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights),
              label: l.reports),
        ],
      ),
    );
  }
}
