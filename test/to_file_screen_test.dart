// "What were these for?" in every language on a small phone with large text, and its one-tap answers.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/app_state.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/filing.dart';
import 'package:kise/data/repository.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart';
import 'package:kise/security/key_manager.dart';
import 'package:kise/ui/manage_screens.dart';
import 'package:kise/ui/theme.dart';
import 'package:kise/ui/to_file_screen.dart';
import 'package:kise/ui/tx_screens.dart';
import 'package:kise/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

class _NoWrapper implements KeyWrapper {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnsupportedError('no keys in this test');
}

void main() {
  late Repository r;
  late AppState state;
  final now = DateTime.now();
  var bal = 200000.0;
  RawSms sent(int id, String name, double amount, int daysAgo) {
    bal -= amount;
    return RawSms(
      id: id,
      address: 'CBE',
      body:
          'Dear Selam, You have transfered ETB $amount to $name on 03/11/2026 at 10:22:33 from your account '
          '1*****1234. Your Current Balance is ETB $bal.',
      date: now.subtract(Duration(days: daysAgo)),
    );
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('kise/native'),
      (_) async => null,
    );
    bal = 200000;
    r = Repository(openDatabase(':memory:', null))
      ..seedIfEmpty()
      ..reconcile()
      ..importSms([
        for (var m = 0; m < 4; m++) sent(10 + m, 'Girma Tolosa', 8000, 95 - 30 * m),
        sent(1, 'Almaz Tola', 20000, 12),
        sent(2, 'Almaz Tola', 5000, 11),
        sent(3, 'Gebremariam Weldegiorgis Tesfamichael', 100, 10),
      ]);
    state = AppState()
      ..keys = KeyManager(_NoWrapper(), File('${Directory.systemTemp.path}/kise_no_such_key'))
      ..openForTest(r);
  });
  tearDown(() => r.close());

  Widget app(Widget home, String lang) => AppScope(
    state: state,
    child: MaterialApp(
      theme: buildTheme(Brightness.dark),
      locale: Locale(lang),
      localizationsDelegates: kiseLocalizationsDelegates,
      supportedLocales: L.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: MediaQuery.withClampedTextScaling(minScaleFactor: 1.3, maxScaleFactor: 1.3, child: home),
    ),
  );
  void size(WidgetTester t, double w) {
    t.view.physicalSize = Size(w, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
    testWidgets('fits a small phone in $lang', (tester) async {
      size(tester, 320);
      await tester.pumpWidget(app(const ToFileScreen(), lang));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Group), findsNWidgets(3));
      await tester.pumpWidget(app(const CategoriesScreen(), lang));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('one tap files a payee; asked once a week', (tester) async {
    size(tester, 400);
    expect(state.fileThisWeek, isTrue);
    await tester.pumpWidget(app(const ToFileScreen(), 'en'));
    await tester.pumpAndSettle();
    expect(state.fileThisWeek, isFalse);
    // The monthly one comes first, with rent as its first answer.
    await tester.tap(find.text('Rent & home').first);
    await tester.pumpAndSettle();
    String? of(int sms) => state.category(state.txs.firstWhere((t) => t.smsId == sms).categoryId)?.name;
    expect([for (var m = 10; m < 14; m++) of(m)], List.filled(4, 'Rent & home'));
    expect(find.text('3 other payments with Girma Tolosa filed too'), findsOneWidget);
    await tester.tap(find.text('Only this one'));
    await tester.pumpAndSettle();
    expect([for (var m = 10; m < 14; m++) of(m)], ['Transfers out', 'Transfers out', 'Transfers out', 'Rent & home']);
    await tester.tap(find.text('Leave it').last);
    await tester.pumpAndSettle();
    expect([for (final u in state.toFile) u.name], ['Girma Tolosa', 'Almaz Tola']);
    r.setSetting('to_file_seen_at', '${now.subtract(const Duration(days: 8)).millisecondsSinceEpoch}');
    expect(state.fileThisWeek, isTrue);
  });

  testWidgets('a category picked on the payment itself counts for the payee', (tester) async {
    size(tester, 400);
    final t = state.txs.firstWhere((t) => t.smsId == 2);
    await tester.pumpWidget(app(TxDetailScreen(id: t.id), 'en'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfers out').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Health').last);
    await tester.pumpAndSettle();
    expect(
      [
        for (final t in state.txs)
          if (t.counterparty == 'Almaz Tola') state.category(t.categoryId)?.name,
      ],
      ['Health', 'Health'],
    );
    expect(r.filedPayees().single.name, 'Almaz Tola');
  });

  // KISE_SHOTS=folder writes a picture of the screen (see balance_gaps_screen_test.dart).
  final shots = Platform.environment['KISE_SHOTS'];
  if (shots != null) {
    testWidgets('pictures', (tester) async {
      await tester.runAsync(() async {
        for (final f in ['Roboto', 'MaterialIcons']) {
          final loader = FontLoader(f);
          for (final p in Platform.environment['KISE_FONT_$f']!.split(':')) {
            loader.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
          }
          await loader.load();
        }
      });
      tester.view.physicalSize = const Size(780, 1500);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const ToFileScreen(), 'en'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('$shots/to_file.png'));
    });
  }
}
