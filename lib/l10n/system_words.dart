import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Flutter and intl ship nothing for Afaan Oromoo, Tigrinya or Somali. This file adds the few
/// system words Kise shows (dialog buttons, the date picker, text menus) and Gregorian month and
/// weekday names, so those languages no longer drop into English or Amharic.

class _Words {
  const _Words({
    required this.base,
    required this.months,
    required this.shortMonths,
    required this.weekdays,
    required this.shortWeekdays,
    required this.ampm,
  });
  final String base;
  final List<String> months, shortMonths, weekdays, shortWeekdays, ampm;
}

// Weekdays start on Sunday, as intl expects.
const _dates = {
  'om': _Words(
    base: 'en',
    months: ['Amajjii', 'Guraandhala', 'Bitootessa', 'Elba', 'Caamsaa', 'Waxabajjii', 'Adoolessa', 'Hagayya', 'Fulbaana', 'Onkoloolessa', 'Sadaasa', 'Muddee'],
    shortMonths: ['Ama', 'Gur', 'Bit', 'Elb', 'Cam', 'Wax', 'Ado', 'Hag', 'Ful', 'Onk', 'Sad', 'Mud'],
    weekdays: ['Dilbata', 'Wiixata', 'Kibxata', 'Roobii', 'Kamiisa', 'Jimaata', 'Sanbata'],
    shortWeekdays: ['Dil', 'Wix', 'Kib', 'Rob', 'Kam', 'Jim', 'San'],
    ampm: ['WD', 'WB'],
  ),
  'so': _Words(
    base: 'en',
    months: ['Jannaayo', 'Febraayo', 'Maarso', 'Abriil', 'May', 'Juun', 'Luuliyo', 'Ogost', 'Sebtembar', 'Oktoobar', 'Nofembar', 'Desembar'],
    shortMonths: ['Jan', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Lul', 'Ogs', 'Seb', 'Okt', 'Nof', 'Des'],
    weekdays: ['Axad', 'Isniin', 'Talaado', 'Arbaco', 'Khamiis', 'Jimco', 'Sabti'],
    shortWeekdays: ['Axd', 'Isn', 'Tld', 'Arb', 'Khm', 'Jmc', 'Sbt'],
    ampm: ['GH', 'GD'],
  ),
  'ti': _Words(
    base: 'am',
    months: ['ጥሪ', 'ለካቲት', 'መጋቢት', 'ሚያዝያ', 'ግንቦት', 'ሰነ', 'ሓምለ', 'ነሓሰ', 'መስከረም', 'ጥቅምቲ', 'ሕዳር', 'ታሕሳስ'],
    shortMonths: ['ጥሪ', 'ለካ', 'መጋ', 'ሚያ', 'ግን', 'ሰነ', 'ሓም', 'ነሓ', 'መስ', 'ጥቅ', 'ሕዳ', 'ታሕ'],
    weekdays: ['ሰንበት', 'ሰኑይ', 'ሰሉስ', 'ረቡዕ', 'ሓሙስ', 'ዓርቢ', 'ቀዳም'],
    shortWeekdays: ['ሰን', 'ሰኑ', 'ሰሉ', 'ረቡ', 'ሓሙ', 'ዓር', 'ቀዳ'],
    ampm: ['ቅ.ቀ.', 'ድ.ቀ.'],
  ),
};

bool _datesReady = false;

/// Makes DateFormat work for om, so and ti. Safe to call more than once.
void ensureKiseDates() {
  if (_datesReady) return;
  initializeDateFormatting(); // en and am (and the rest) are compiled in; this is synchronous
  final symbols = dateTimeSymbolMap();
  final patterns = dateTimePatternMap();
  _dates.forEach((code, w) {
    final m = Map<String, dynamic>.from(symbols[w.base]!.serializeToMap());
    final narrowM = [for (final x in w.months) x.characters.first];
    final narrowD = [for (final x in w.weekdays) x.characters.first];
    m
      ..['NAME'] = code
      ..['MONTHS'] = w.months
      ..['STANDALONEMONTHS'] = w.months
      ..['SHORTMONTHS'] = w.shortMonths
      ..['STANDALONESHORTMONTHS'] = w.shortMonths
      ..['NARROWMONTHS'] = narrowM
      ..['STANDALONENARROWMONTHS'] = narrowM
      ..['WEEKDAYS'] = w.weekdays
      ..['STANDALONEWEEKDAYS'] = w.weekdays
      ..['SHORTWEEKDAYS'] = w.shortWeekdays
      ..['STANDALONESHORTWEEKDAYS'] = w.shortWeekdays
      ..['NARROWWEEKDAYS'] = narrowD
      ..['STANDALONENARROWWEEKDAYS'] = narrowD
      ..['AMPMS'] = w.ampm;
    initializeDateFormattingCustom(
      locale: code,
      symbols: DateSymbols.deserializeFromMap(m),
      patterns: patterns[w.base]!,
    );
  });
  _datesReady = true;
}

/// The date picker, dialog and text-menu words for om, so and ti.
class KiseMaterialDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const KiseMaterialDelegate();

  @override
  bool isSupported(Locale locale) => _dates.containsKey(locale.languageCode);

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    ensureKiseDates();
    final c = locale.languageCode;
    final f = (
      fullYear: DateFormat.y(c),
      compact: DateFormat.yMd(c),
      short: DateFormat.yMMMd(c),
      medium: DateFormat.MMMEd(c),
      long: DateFormat.yMMMMEEEEd(c),
      yearMonth: DateFormat.yMMMM(c),
      monthDay: DateFormat.MMMd(c),
      decimal: NumberFormat.decimalPattern('en'),
      twoDigits: NumberFormat('00', 'en'),
    );
    final MaterialLocalizations l = switch (c) {
      'om' => _Om(c, f),
      'so' => _So(c, f),
      _ => _Ti(c, f),
    };
    return SynchronousFuture(l);
  }

  @override
  bool shouldReload(KiseMaterialDelegate old) => false;
}

typedef _F = ({
  DateFormat fullYear,
  DateFormat compact,
  DateFormat short,
  DateFormat medium,
  DateFormat long,
  DateFormat yearMonth,
  DateFormat monthDay,
  NumberFormat decimal,
  NumberFormat twoDigits,
});

class _Om extends MaterialLocalizationEn {
  _Om(String name, _F f)
      : super(
          localeName: name,
          fullYearFormat: f.fullYear,
          compactDateFormat: f.compact,
          shortDateFormat: f.short,
          mediumDateFormat: f.medium,
          longDateFormat: f.long,
          yearMonthFormat: f.yearMonth,
          shortMonthDayFormat: f.monthDay,
          decimalFormat: f.decimal,
          twoDigitZeroPaddedFormat: f.twoDigits,
        );
  @override String get okButtonLabel => 'Tole';
  @override String get cancelButtonLabel => 'Dhiisi';
  @override String get closeButtonLabel => 'Cufi';
  @override String get closeButtonTooltip => 'Cufi';
  @override String get backButtonTooltip => 'Duubatti';
  @override String get saveButtonLabel => "Olkaa'i";
  @override String get deleteButtonTooltip => 'Haqi';
  @override String get clearButtonTooltip => 'Haqi';
  @override String get moreButtonTooltip => 'Dabalata';
  @override String get showMenuTooltip => 'Filannoo agarsiisi';
  @override String get searchFieldLabel => 'Barbaadi';
  @override String get copyButtonLabel => 'Garagalchi';
  @override String get cutButtonLabel => 'Muri';
  @override String get pasteButtonLabel => 'Maxxansi';
  @override String get selectAllButtonLabel => 'Hunda fili';
  @override String get datePickerHelpText => 'Guyyaa filadhu';
  @override String get dateHelpText => 'jj/gg/wwww';
  @override String get dateInputLabel => 'Guyyaa galchi';
  @override String get dateOutOfRangeLabel => 'Daangaa ala.';
  @override String get invalidDateFormatLabel => 'Bifni guyyaa sirrii miti.';
  @override String get inputDateModeButtonLabel => 'Barreessuun galchi';
  @override String get calendarModeButtonLabel => 'Gara dhaha guyyaatti deebi\'i';
  @override String get nextMonthTooltip => "Ji'a itti aanu";
  @override String get previousMonthTooltip => "Ji'a darbe";
  @override String get selectYearSemanticsLabel => 'Waggaa fili';
  @override String get modalBarrierDismissLabel => 'Cufi';
  @override String get dialogLabel => 'Gaaffii';
  @override String get alertDialogLabel => 'Beeksisa';
}

class _So extends MaterialLocalizationEn {
  _So(String name, _F f)
      : super(
          localeName: name,
          fullYearFormat: f.fullYear,
          compactDateFormat: f.compact,
          shortDateFormat: f.short,
          mediumDateFormat: f.medium,
          longDateFormat: f.long,
          yearMonthFormat: f.yearMonth,
          shortMonthDayFormat: f.monthDay,
          decimalFormat: f.decimal,
          twoDigitZeroPaddedFormat: f.twoDigits,
        );
  @override String get okButtonLabel => 'Haye';
  @override String get cancelButtonLabel => 'Jooji';
  @override String get closeButtonLabel => 'Xir';
  @override String get closeButtonTooltip => 'Xir';
  @override String get backButtonTooltip => 'Dib u noqo';
  @override String get saveButtonLabel => 'Kaydi';
  @override String get deleteButtonTooltip => 'Tirtir';
  @override String get clearButtonTooltip => 'Tirtir';
  @override String get moreButtonTooltip => 'Wax kale';
  @override String get showMenuTooltip => 'Muuji liiska';
  @override String get searchFieldLabel => 'Raadi';
  @override String get copyButtonLabel => 'Koobiyee';
  @override String get cutButtonLabel => 'Jar';
  @override String get pasteButtonLabel => 'Dheji';
  @override String get selectAllButtonLabel => 'Dooro dhammaan';
  @override String get datePickerHelpText => 'Dooro taariikh';
  @override String get dateHelpText => 'bb/mm/ssss';
  @override String get dateInputLabel => 'Geli taariikh';
  @override String get dateOutOfRangeLabel => 'Waa ka baxsan xadka.';
  @override String get invalidDateFormatLabel => 'Qaabka taariikhdu ma saxna.';
  @override String get inputDateModeButtonLabel => 'U beddel qoraal';
  @override String get calendarModeButtonLabel => 'U beddel kalandarka';
  @override String get nextMonthTooltip => 'Bisha xigta';
  @override String get previousMonthTooltip => 'Bishii hore';
  @override String get selectYearSemanticsLabel => 'Dooro sannadka';
  @override String get modalBarrierDismissLabel => 'Xir';
  @override String get dialogLabel => 'Wada-hadal';
  @override String get alertDialogLabel => 'Digniin';
}

class _Ti extends MaterialLocalizationAm {
  _Ti(String name, _F f)
      : super(
          localeName: name,
          fullYearFormat: f.fullYear,
          compactDateFormat: f.compact,
          shortDateFormat: f.short,
          mediumDateFormat: f.medium,
          longDateFormat: f.long,
          yearMonthFormat: f.yearMonth,
          shortMonthDayFormat: f.monthDay,
          decimalFormat: f.decimal,
          twoDigitZeroPaddedFormat: f.twoDigits,
        );
  @override String get okButtonLabel => 'ሕራይ';
  @override String get cancelButtonLabel => 'ሰርዝ';
  @override String get closeButtonLabel => 'ዕጸው';
  @override String get closeButtonTooltip => 'ዕጸው';
  @override String get backButtonTooltip => 'ተመለስ';
  @override String get saveButtonLabel => 'ዓቅብ';
  @override String get deleteButtonTooltip => 'ደምስስ';
  @override String get clearButtonTooltip => 'ደምስስ';
  @override String get moreButtonTooltip => 'ተወሳኺ';
  @override String get showMenuTooltip => 'ዝርዝር ኣርኢ';
  @override String get searchFieldLabel => 'ድለ';
  @override String get copyButtonLabel => 'ቅዳሕ';
  @override String get cutButtonLabel => 'ቁረጽ';
  @override String get pasteButtonLabel => 'ለጥፍ';
  @override String get selectAllButtonLabel => 'ኩሉ ምረጽ';
  @override String get datePickerHelpText => 'ዕለት ምረጽ';
  @override String get dateHelpText => 'ወ/ዕ/ዓዓዓዓ';
  @override String get dateInputLabel => 'ዕለት ኣእቱ';
  @override String get dateOutOfRangeLabel => 'ካብ ደረት ወጻኢ እዩ።';
  @override String get invalidDateFormatLabel => 'ቅርጺ ዕለት ግጉይ እዩ።';
  @override String get inputDateModeButtonLabel => 'ብጽሑፍ ኣእቱ';
  @override String get calendarModeButtonLabel => 'ናብ ዓውደ ኣዋርሕ ተመለስ';
  @override String get nextMonthTooltip => 'ዝመጽእ ወርሒ';
  @override String get previousMonthTooltip => 'ዝሓለፈ ወርሒ';
  @override String get selectYearSemanticsLabel => 'ዓመት ምረጽ';
  @override String get modalBarrierDismissLabel => 'ዕጸው';
  @override String get dialogLabel => 'መዘራረቢ';
  @override String get alertDialogLabel => 'መጠንቀቕታ';
}
