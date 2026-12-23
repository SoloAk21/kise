// The balance screens in every language on a small phone with large text: nothing overflows, and the
// one-tap answers do what they say.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/app_state.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart';
import 'package:kise/security/key_manager.dart';
import 'package:kise/ui/balance_gaps.dart';
import 'package:kise/ui/theme.dart';
import 'package:kise/ui/wallets_screen.dart';
import 'package:material_ui/material_ui.dart';

class _NoWrapper implements KeyWrapper {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnsupportedError('no keys in this test');
}

void main() {
  late Repository r;
  late AppState state;
  final t0 = DateTime.now().subtract(const Duration(days: 9));
  RawSms cbe(int id, int hour, String verb, String amount, String balance) => RawSms(
    id: id,
    address: 'CBE',
    body:
        'Dear Customer your Account 1*****1234 has been $verb with ETB $amount. Your Current Balance is ETB $balance.',
    date: t0.add(Duration(hours: hour)),
  );

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('kise/native'),
      (_) async => null,
    );
    r = Repository(openDatabase(':memory:', null))..seedIfEmpty();
    r.importSms([
      cbe(1, 0, 'Credited', '9,000.00', '60,000.00'),
      cbe(2, 5, 'Debited', '100.00', '57,900.00'), // 2,000 cash
      cbe(3, 30, 'Debited', '100.00', '57,788.50'), // 11.50 charge
      cbe(4, 40, 'Debited', '788.50', '55,765.44'), // 1,234.56 out
      cbe(5, 50, 'Debited', '65.44', '55,700.00'),
      cbe(6, 60, 'Credited', '300.00', '61,000.00'), // 5,000 in
      cbe(7, 70, 'Debited', '1,000.00', '60,000.00'),
      cbe(8, 72, 'Debited', '1,000.00', '60,000.00'), // the same one again
      cbe(9, 80, 'Debited', '10.00', '59,990.00'),
      cbe(10, 81, 'Debited', '10.00', '59,980.00'),
      cbe(11, 82, 'Debited', '10.00', '59,970.00'),
      cbe(12, 83, 'Debited', '10.00', '59,960.00'),
      cbe(13, 84, 'Debited', '10.00', '59,950.00'),
      cbe(14, 85, 'Debited', '10.00', '59,940.00'),
      cbe(15, 86, 'Debited', '10.00', '59,930.00'),
      cbe(16, 87, 'Debited', '10.00', '59,920.00'),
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

  for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
    testWidgets('fits a small phone in $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const BalanceGapsScreen(), lang));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(Card), findsNWidgets(4));
      await tester.pumpWidget(app(AccountTxScreen(account: state.accounts.single), lang));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.byType(BalanceStatus), findsOneWidget);
    });
  }

  testWidgets('one tap answers', (tester) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const BalanceGapsScreen(), 'en'));
    await tester.pumpAndSettle();
    expect(state.gapCount, 4);
    await tester.tap(find.text('It was cash'));
    await tester.pumpAndSettle();
    final cash = state.txs.firstWhere((t) => t.manual);
    expect((cash.amount, state.category(cash.categoryId)?.name), (2000, 'Cash withdrawal'));
    await tester.tap(find.text('Remove it'));
    await tester.pumpAndSettle();
    expect(state.txs.where((t) => t.amount == 1000), hasLength(1));
    await tester.tap(find.text('Add them'));
    await tester.pumpAndSettle();
    expect(state.gapCount, 2);
    await tester.tap(find.text('Leave it').first);
    await tester.tap(find.text('Leave it').last);
    await tester.pumpAndSettle();
    expect(state.balanceGaps, isEmpty);
    expect(state.accounts.single.balance, 59920);
  });

  testWidgets('a typed balance asks what the difference was', (tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(AccountTxScreen(account: state.accounts.single), 'en'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '59,420');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bank charge'));
    await tester.pumpAndSettle();
    expect(state.accounts.single.balance, 59420);
    final tx = state.txs.first;
    expect((tx.manual, tx.amount, state.category(tx.categoryId)?.name), (true, 500, 'Bank fees'));
    // The next message agrees: the entry stays, nothing is asked again.
    r.importSms([
      RawSms(
        id: 99,
        address: 'CBE',
        body:
            'Dear Customer your Account 1*****1234 has been Debited with ETB 20.00. Your Current Balance is ETB 59,400.00.',
        date: DateTime.now().add(const Duration(hours: 1)),
      ),
    ]);
    state.reload();
    expect(state.balanceGaps.where((g) => g.afterId == state.txs.first.id), isEmpty);
    expect(state.txs.where((t) => t.manual), hasLength(1));
  });

  // KISE_SHOTS=folder writes pictures of the screens; needs a font folder in KISE_FONTS.
  final shots = Platform.environment['KISE_SHOTS'];
  if (shots != null) {
    testWidgets('pictures', (tester) async {
      Future<ByteData> bytes(String p) async => ByteData.sublistView(File(p).readAsBytesSync());
      await tester.runAsync(() async {
        for (final f in ['Roboto', 'MaterialIcons']) {
          final loader = FontLoader(f);
          for (final p in Platform.environment['KISE_FONT_$f']!.split(':')) {
            loader.addFont(bytes(p));
          }
          await loader.load();
        }
      });
      tester.view.physicalSize = const Size(780, 2900);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      for (final lang in ['en', 'am']) {
        await tester.pumpWidget(app(const BalanceGapsScreen(), lang));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('$shots/gaps_$lang.png'));
        await tester.pumpWidget(app(AccountTxScreen(account: state.accounts.single), lang));
        await tester.pump(const Duration(seconds: 1));
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('$shots/account_$lang.png'));
      }
    });
  }
}
