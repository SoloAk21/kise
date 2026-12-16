import 'package:flutter_test/flutter_test.dart';
import 'package:kise/main.dart' show kiseLocalizationsDelegates;
import 'package:kise/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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
}
