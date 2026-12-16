import 'package:flutter_test/flutter_test.dart';
import 'package:kise/main.dart' show kiseLocalizationsDelegates;
import 'package:kise/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:kise/l10n/system_words.dart';

void main() {
  for (final lang in ['om', 'ti', 'so', 'am', 'en']) {
    testWidgets('$lang: a page with a back button builds', (t) async {
      await t.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: L.supportedLocales,
        localizationsDelegates: kiseLocalizationsDelegates,
        home: Builder(
          builder: (c) => Scaffold(
            appBar: AppBar(leading: const BackButton(), title: Text(L.of(c).settings)),
            body: const TextField(),
          ),
        ),
      ));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(BackButton), findsOneWidget);
    });
  }
  test('Oromo, Somali and Tigrinya dates use their own month names', () {
    ensureKiseDates();
    final d = DateTime(2026, 12, 16);
    expect(DateFormat.yMMMM('om').format(d), contains('Muddee'));
    expect(DateFormat.yMMMM('so').format(d), contains('Desembar'));
    expect(DateFormat.yMMMM('ti').format(d), contains('ታሕሳስ'));
  });

  for (final lang in ['om', 'so', 'ti']) {
    testWidgets('$lang: own Cancel and OK words', (t) async {
      late MaterialLocalizations m;
      await t.pumpWidget(MaterialApp(
        locale: Locale(lang),
        supportedLocales: L.supportedLocales,
        localizationsDelegates: kiseLocalizationsDelegates,
        home: Builder(builder: (c) {
          m = MaterialLocalizations.of(c);
          return const SizedBox();
        }),
      ));
      expect(m.cancelButtonLabel, isNot('Cancel'));
      expect(m.cancelButtonLabel, isNot('ይቅር'));
      expect(m.formatMediumDate(DateTime(2026, 12, 16)), isNotEmpty);
    });
  }
}
