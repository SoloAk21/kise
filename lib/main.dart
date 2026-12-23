import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;

import 'app_state.dart';
export 'core/languages.dart';
import 'l10n/app_localizations.dart';
import 'l10n/system_words.dart';
import 'platform/native.dart';
import 'ui/launch_animation.dart';
import 'ui/lock_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/provider_logos.dart';
import 'ui/shell.dart';
import 'ui/theme.dart';
import 'ui/unreadable_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (const bool.fromEnvironment('KISE_SCREENSHOTS')) {
    // Test builds only: full errors in logcat. Release builds never log app data.
    // Only debug builds write errors to the system log: a release log can be read over USB.
    FlutterError.onError = (d) {
      if (kDebugMode) debugPrint('kise.error ${d.exception}\n${d.stack}');
    };
  }
  ensureKiseDates();
  final (_, shift) = await (loadProviderLogos(), Native.launchShift()).wait;
  final state = AppState();
  runApp(KiseApp(state: state, launchShift: shift));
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
final _light = buildTheme(Brightness.light);

class KiseApp extends StatelessWidget {
  const KiseApp({super.key, required this.state, this.launchShift = 0});
  final AppState state;

  /// See [LaunchCover.shift].
  final double launchShift;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Kise',
          debugShowCheckedModeBanner: false,
          // Follows the phone unless the person picked light or dark in Settings.
          theme: _light,
          darkTheme: _dark,
          themeMode: state.phase == Phase.starting ? ThemeMode.system : state.themeMode,
          locale: state.phase == Phase.starting ? null : state.locale,
          supportedLocales: L.supportedLocales,
          localizationsDelegates: kiseLocalizationsDelegates,
          navigatorKey: rootNavigator,
          // Tablets, foldables and landscape: keep a readable column instead of stretching rows across
          // the screen. Very large font settings are capped so figures and rows still fit.
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.6,
            child: LaunchCover(
              ready: state.phase != Phase.starting,
              shift: launchShift,
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Center(
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
                ),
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
    Phase.starting => const Scaffold(), // Under LaunchCover.
    Phase.onboarding => const OnboardingScreen(),
    Phase.locked => const LockScreen(),
    Phase.ready => const Shell(),
    Phase.unreadable => const UnreadableScreen(),
  };
}

String langOf(BuildContext context) => Localizations.localeOf(context).languageCode;

const kiseLocalizationsDelegates = <LocalizationsDelegate<Object>>[
  L.delegate,
  // Type arguments matter: Localizations finds each delegate by the type it declares.
  KiseMaterialDelegate(), // om, so, ti: our own words; must come before the fallback
  _Fallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _Fallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _Fallback<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
];

/// Flutter ships its own button and date-picker words only for some languages. For Afaan Oromoo,
/// Tigrinya and Somali, Material words come from [KiseMaterialDelegate]; the rest from a close language.
class _Fallback<T> extends LocalizationsDelegate<T> {
  const _Fallback(this.inner);
  final LocalizationsDelegate<T> inner;
  static const _map = {'om': 'en', 'so': 'en', 'ti': 'am'};
  Locale _to(Locale l) => _map.containsKey(l.languageCode) ? Locale(_map[l.languageCode]!) : l;
  @override
  bool isSupported(Locale locale) => inner.isSupported(_to(locale));
  @override
  Future<T> load(Locale locale) => inner.load(_to(locale));
  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;
}
