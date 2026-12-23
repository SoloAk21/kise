import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/app_state.dart';
import 'package:kise/core/crypto/crypto.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/data/database.dart';
import 'package:kise/data/repository.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart';
import 'package:kise/security/key_manager.dart';
import 'package:kise/ui/wallets_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'key_manager_test.dart' show FakeWrapper;

String cbe(String name, String acct, num bal) =>
    'Dear $name your Account 1*****$acct has been Credited with ETB 100.00 from Abebe Kebede, '
    'on 15/12/2026 at 10:22:11. Your Current Balance is ETB $bal.00. Thank you for Banking with CBE!';

/// The Wallets marks and the account page for accounts that aren't (only) the person's, on a small
/// phone in every language: nothing may overflow, and "Confirm" must keep what Kise filed.
void main() {
  late Directory dir;
  late Repository r;
  late AppState s;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('kise_whose_ui');
    r = Repository(openDatabase('${dir.path}/t.db', Uint8List(32)..fillRange(0, 32, 5)))..seedIfEmpty();
    var id = 0;
    RawSms m(String body) => RawSms(id: ++id, address: 'CBE', body: body, date: DateTime(2026, 12, 1, id));
    r.importSms([
      for (var i = 1; i < 6; i++) m(cbe('Abebe', '1234', i * 100)),
      m(cbe('Yohannes', '7777', 900)),
      m(cbe('Customer', '8888', 300)),
    ]);
    s = AppState()
      ..keys = KeyManager(FakeWrapper(), File('${dir.path}/keys.json'), kdf: KdfParams.testing)
      ..useRepository(r)
      ..autoWhose();
  });
  tearDown(() {
    r.close();
    dir.deleteSync(recursive: true);
  });

  Future<void> show(WidgetTester t, String lang, Widget page) async {
    t.view.physicalSize = const Size(320, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      AppScope(
        state: s,
        child: MaterialApp(
          locale: Locale(lang),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: kiseLocalizationsDelegates,
          home: Scaffold(body: page),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
    testWidgets('marks and account pages fit a small phone: $lang', (t) async {
      final l = lookupL(Locale(lang));
      await show(t, lang, const WalletsScreen());
      expect(find.text(l.confirm), findsNWidgets(2));
      expect(find.text(l.whoseGreets('Yohannes')), findsOneWidget);

      final his = s.accounts.singleWhere((a) => a.numberHint == '7777');
      await show(t, lang, AccountTxScreen(account: his));
      expect(find.text(l.dropAccount), findsOneWidget);
      expect(find.text(l.countInTotal), findsNothing);
      await t.tap(find.text(l.confirm));
      await t.pumpAndSettle();
      expect(s.whoseQuestions, isEmpty);
      expect(s.account(his.id)!.whose, Whose.other);

      s.setWhose(his.id, Whose.joint);
      s.mutate((r) => r.updateAccount(his.id, inTotal: true));
      await t.pumpAndSettle();
      expect(find.text(l.myShare), findsOneWidget);
      expect(find.text(l.countJointBody), findsOneWidget);
    });
  }
}
