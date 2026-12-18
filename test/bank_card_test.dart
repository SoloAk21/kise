import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart' show kiseLocalizationsDelegates;
import 'package:kise/ui/bank_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('account numbers are grouped like a card, or masked to the known digits', () {
    expect(cardNumber('1755', '1000123456781755'), '1000 1234 5678 1755');
    expect(cardNumber('1755', '1000 1234 5678 1755'), '1000 1234 5678 1755');
    expect(cardNumber('1755', null), '•••• •••• 1755');
    expect(cardNumber('', null), '');
    expect(cardNumber('', '0911223344'), '0911 2233 44');
    expect(cardNumber('6556', '1000223346556'), '1000 2233 4655 6');
  });

  test('white text stays readable on every bank colour', () {
    for (final p in providers) {
      final (top, bottom) = cardColors(Color(p.color));
      for (final c in [top, bottom]) {
        final contrast = 1.05 / (c.computeLuminance() + 0.05);
        expect(contrast, greaterThan(4.5), reason: '${p.id} ${c.toARGB32().toRadixString(16)}');
      }
    }
  });

  // Small and large phones, every language, the longest bank name, a huge balance and a long name.
  for (final lang in ['en', 'am', 'om', 'ti', 'so']) {
    for (final width in [320.0, 412.0]) {
      testWidgets('$lang at ${width.toInt()}: cards never overflow', (t) async {
        t.view.physicalSize = Size(width * 3, 2400);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final longest = providers.reduce(
          (a, b) => providerFullName(a.id, lang).length >= providerFullName(b.id, lang).length ? a : b,
        );
        final accounts = [
          for (final p in [longest, providers.first, cashProvider, ...providers.where((p) => p.isWallet).take(1)])
            Account(id: 1, providerId: p.id, label: '', numberHint: '4669', balance: -123456789012.34),
        ];
        await t.pumpWidget(
          MaterialApp(
            locale: Locale(lang),
            supportedLocales: L.supportedLocales,
            localizationsDelegates: kiseLocalizationsDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final a in accounts)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: BankCard(
                          account: a,
                          lang: lang,
                          holder: 'Gebremedhin Woldegiorgis Haileselassie Tesfamariam',
                          fullNumber: '1000123456789012345',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  }
}
