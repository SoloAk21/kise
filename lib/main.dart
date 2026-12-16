import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:intl/date_symbol_data_local.dart';

import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'ui/lock_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/provider_logos.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('KISE_SCREENSHOTS')) {
    // Test builds only: full errors in logcat. Release builds never log app data.
    FlutterError.onError = (d) => debugPrint('kise.error ${d.exception}\n${d.stack}');
  }
  await Future.wait([initializeDateFormatting('en'), initializeDateFormatting('am'), loadProviderLogos()]);
  final state = AppState();
  runApp(KiseApp(state: state));
  await state.start();
}

/// Gives every screen access to [AppState] and rebuilds dependents on change.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

// Built once: ColorScheme.fromSeed is not free and MaterialApp rebuilds on every state change.
final _dark = buildTheme(Brightness.dark);

class KiseApp extends StatelessWidget {
  const KiseApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Kise',
          debugShowCheckedModeBanner: false,
          // Kise is dark by design (black page, brand-green balance card), whatever the phone's setting.
          theme: _dark,
          darkTheme: _dark,
          themeMode: ThemeMode.dark,
          locale: state.phase == Phase.starting ? null : state.locale,
          supportedLocales: L.supportedLocales,
          localizationsDelegates: const [
            L.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          navigatorKey: rootNavigator,
          // Tablets, foldables and landscape: keep a readable column instead of stretching rows across
          // the screen. Very large font settings are capped so figures and rows still fit.
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.6,
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Center(
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
              ),
            ),
          ),
          home: const _Root(),
        ),
      ),
    );
  }
}

/// Picks the screen for the current phase. A widget of its own (not MaterialApp.home) so it rebuilds
/// whenever the phase changes.
class _Root extends StatelessWidget {
  const _Root();
  @override
  Widget build(BuildContext context) => switch (AppScope.of(context).phase) {
        Phase.starting => const Scaffold(body: Center(child: CircularProgressIndicator())),
        Phase.onboarding => const OnboardingScreen(),
        Phase.locked => const LockScreen(),
        Phase.ready => const Shell(),
      };
}

String langOf(BuildContext context) => Localizations.localeOf(context).languageCode;
