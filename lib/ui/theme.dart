import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/calendar/calendar.dart';

/// Design tokens: "brand" style (1.11, see DESIGN.md). A true-black page, charcoal cards, white
/// text, Kise green for money in, growth and primary actions (green reads as money and safety),
/// red for money out and warnings, and the logo's green gradient reserved for the balance card. Light tokens stay for the system pickers and are not the default.
class Kc {
  static const accent = Color(0xFF0E7A5A); // brand green
  static const positive = Color(0xFF0E7A5A);
  static const negative = Color(0xFFEF5A5F); // money out, over budget, errors (dark page)
  static const negativeLight = Color(0xFFC62E36); // the same red on the light page
  static const warning = Color(0xFFF5A524);
  static const ink = Color(0xFF101814);
  static const muted = Color(0xFF66706B);
  static const line = Color(0xFFE3E8E5);
  static const fill = Color(0xFFFFFFFF);
  static const page = Color(0xFFF1F4F2);
  static const deep = Color(0xFF0B3B2C);

  static const inkDark = Color(0xFFF5F5F5);
  static const mutedDark = Color(0xFF9A9EA6);
  static const lineDark = Color(0xFF2A2C31);
  static const fillDark = Color(0xFF1C1D21); // cards
  static const bgDark = Color(0xFF000000); // page
  static const deepDark = Color(0xFF16181C); // bars and raised controls
  static const accentDark = Color(0xFF22C55E); // brand green, lifted for black backgrounds

  /// The logo's green, from its lit edge to its deep fold: the Home balance card and the pop-up.
  static const brand = [Color(0xFF0F8563), Color(0xFF0E7A5A), Color(0xFF0B5E46)];
  static const onBrand = Color(0xFFFFFFFF);
}

/// Corner radius used by every card, field and button.
const kRadius = 22.0;

Color deepOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.deepDark : Kc.deep;

/// Neutral fill for grouped sections and avatars, theme-aware.
Color fillOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.fillDark : Kc.fill;
Color mutedOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.mutedDark : Kc.muted;
Color positiveOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.accentDark : Kc.positive;

/// Amber that stays readable on both pages.
Color warningOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.warning : const Color(0xFF9A5B00);

/// Money out: red, a shade deeper on the light page so it keeps 4.5:1 contrast.
Color negativeOf(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? Kc.negative : Kc.negativeLight;

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final ink = dark ? Kc.inkDark : Kc.ink;
  final muted = dark ? Kc.mutedDark : Kc.muted;
  final line = dark ? Kc.lineDark : Kc.line;
  final bg = dark ? Kc.bgDark : Kc.page;
  final sheet = dark ? Kc.fillDark : Kc.fill;
  final accent = dark ? Kc.accentDark : Kc.accent;

  final scheme = ColorScheme.fromSeed(seedColor: Kc.accent, brightness: b).copyWith(
    primary: accent,
    onPrimary: dark ? Kc.bgDark : Colors.white,
    secondary: accent,
    surface: bg,
    onSurface: ink,
    onSurfaceVariant: muted,
    surfaceContainerHighest: dark ? Kc.fillDark : Kc.fill,
    outline: muted,
    outlineVariant: line,
    error: Kc.negative,
  );

  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: b, splashFactory: InkSparkle.splashFactory);
  // Digits line up in every column (amounts, dates, counts) without each widget asking for it.
  const tabular = [FontFeature.tabularFigures()];
  final t = base.textTheme;

  return base.copyWith(
    scaffoldBackgroundColor: bg,
    dividerColor: line,
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    textTheme: t.copyWith(
      displaySmall: t.displaySmall?.copyWith(fontFeatures: tabular,
          fontSize: 44, fontWeight: FontWeight.w300, letterSpacing: -1.6, height: 1.1, color: ink),
      headlineSmall: t.headlineSmall?.copyWith(fontFeatures: tabular, fontWeight: FontWeight.w600, letterSpacing: -0.4, color: ink),
      titleLarge: t.titleLarge?.copyWith(fontFeatures: tabular, fontWeight: FontWeight.w600, letterSpacing: -0.2, color: ink),
      titleMedium: t.titleMedium?.copyWith(fontFeatures: tabular, fontWeight: FontWeight.w500, color: ink),
      titleSmall: t.titleSmall?.copyWith(fontFeatures: tabular, color: muted, fontWeight: FontWeight.w500),
      bodyLarge: t.bodyLarge?.copyWith(fontFeatures: tabular, color: ink, height: 1.45),
      bodyMedium: t.bodyMedium?.copyWith(fontFeatures: tabular, color: ink, height: 1.4),
      bodySmall: t.bodySmall?.copyWith(fontFeatures: tabular, color: muted, height: 1.4),
      labelMedium: t.labelMedium?.copyWith(fontFeatures: tabular, color: muted, fontWeight: FontWeight.w500),
      labelSmall: t.labelSmall?.copyWith(fontFeatures: tabular),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: t.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: ink, fontSize: 26, letterSpacing: -0.6),
      toolbarHeight: 64,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: sheet,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
      margin: EdgeInsets.zero,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      iconColor: muted,
      subtitleTextStyle: t.bodySmall?.copyWith(color: muted, height: 1.35),
      minLeadingWidth: 24,
      horizontalTitleGap: 16,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => t.labelSmall?.copyWith(
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? ink : muted,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? ink : muted)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        backgroundColor: accent,
        foregroundColor: dark ? Colors.black : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: const TextStyle(fontWeight: FontWeight.w600)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: dark ? Colors.black : Colors.white, // white on #22C55E is only 2.3:1
      elevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStatePropertyAll(BorderSide(color: line)),
        backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : sheet),
        foregroundColor:
            WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? (dark ? Colors.black : Colors.white) : ink),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w600)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius))),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: sheet,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius), borderSide: BorderSide(color: line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius), borderSide: BorderSide(color: line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius), borderSide: BorderSide(color: ink, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius), borderSide: const BorderSide(color: Kc.negative)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    chipTheme: base.chipTheme.copyWith(
      side: BorderSide(color: line),
      backgroundColor: sheet,
      selectedColor: accent,
      secondarySelectedColor: accent,
      labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w500),
      secondaryLabelStyle: TextStyle(color: dark ? Colors.black : Colors.white, fontWeight: FontWeight.w600),
      iconTheme: IconThemeData(color: ink, size: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
      showCheckmark: false,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent, linearTrackColor: line),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: sheet,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: sheet,
      headerForegroundColor: ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius + 6)),
      todayBorder: BorderSide(color: ink),
      dayBackgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? accent : null),
      dayForegroundColor:
          WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? (dark ? Colors.black : Colors.white) : null),
    ),
    timePickerTheme: TimePickerThemeData(backgroundColor: sheet),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: sheet, surfaceTintColor: Colors.transparent),
    dialogTheme: DialogThemeData(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius + 6))),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    }),
  );
}

/// When true every amount is masked (the eye toggle on Home). Set by AppState.
bool amountsHidden = false;

String money(double v, String lang, {bool signed = false}) {
  if (amountsHidden) return '•••• ${currencyWord(lang)}';
  final s = NumberFormat('#,##0.00', 'en').format(v.abs());
  final sign = signed ? (v < 0 ? '−' : '+') : (v < 0 ? '−' : '');
  return '$sign$s ${currencyWord(lang)}';
}

/// "ብር" in the Ge'ez-script languages, "ETB" in the Latin-script ones, as bank messages write it.
String currencyWord(String lang) => lang == 'am' || lang == 'ti' ? 'ብር' : 'ETB';

/// Short amount for tight spaces: 1.2K, 3.4M. Respects [amountsHidden].
String compact(double v, String lang) {
  if (amountsHidden) return '••••';
  final a = v.abs();
  final sign = v < 0 ? '−' : '';
  String n;
  if (a >= 1e12) {
    n = '${(a / 1e12).toStringAsFixed(a >= 1e13 ? 0 : 1)}T';
  } else if (a >= 1e9) {
    n = '${(a / 1e9).toStringAsFixed(a >= 1e10 ? 0 : 2)}B';
  } else if (a >= 1e6) {
    n = '${(a / 1e6).toStringAsFixed(a >= 1e7 ? 0 : 1)}M';
  } else if (a >= 1e3) {
    n = '${(a / 1e3).toStringAsFixed(a >= 1e5 ? 0 : 1)}K';
  } else {
    n = a.toStringAsFixed(0);
  }
  return '$sign$n';
}

// Every app language has date words (om, so, ti come from l10n/system_words.dart).
String _loc(String lang) => const {'am', 'om', 'so', 'ti'}.contains(lang) ? lang : 'en';
bool get _eth => activeCalendar == CalendarKind.ethiopian;

String shortDate(DateTime d, String lang) {
  if (!_eth) return DateFormat.MMMd(_loc(lang)).format(d);
  final e = EthDate.fromGregorian(d);
  return '${ethMonthName(e.month, lang, short: true)} ${e.day}';
}

String longDate(DateTime d, String lang) {
  if (!_eth) return DateFormat.yMMMd(_loc(lang)).add_jm().format(d);
  final e = EthDate.fromGregorian(d);
  return '${ethMonthName(e.month, lang)} ${e.day}, ${e.year} · ${DateFormat.jm(_loc(lang)).format(d)}';
}

String monthName(DateTime d, String lang) {
  if (!_eth) return DateFormat.yMMMM(_loc(lang)).format(d);
  final e = EthDate.fromGregorian(d);
  return '${ethMonthName(e.month, lang)} ${e.year}';
}

/// Short month label for chart axes.
String monthShort(DateTime d, String lang) {
  if (!_eth) return DateFormat.MMM(_loc(lang)).format(d);
  return ethMonthName(EthDate.fromGregorian(d).month, lang, short: true);
}

String dateOnly(DateTime d, String lang) {
  if (!_eth) return DateFormat.yMMMd(_loc(lang)).format(d);
  final e = EthDate.fromGregorian(d);
  return '${ethMonthName(e.month, lang)} ${e.day}, ${e.year}';
}
String timeOnly(DateTime d, String lang) => DateFormat.jm(_loc(lang)).format(d);
