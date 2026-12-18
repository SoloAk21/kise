import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/data/repository.dart';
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
    expect(cardNumber('4669', null, '1000****4669'), '1000 •••• 4669');
    expect(cardNumber('4669', null, '1000**234669'), '1000 •• 23 4669');
    expect(cardNumber('5678', null, '1*****5678'), '1 •••• 5678');
    expect(cardNumber('1755', null, '1*******1755'), '1 •••• 1755');
    expect(cardNumber('1755', null, '********1755'), '•••• •••• 1755');
  });

  test('the fullest account number is pieced together from the masks banks print', () {
    var n = Repository.mergeNumber('', '1000****4669');
    expect(n, '1000****4669');
    n = Repository.mergeNumber(n, '1*****234669');
    expect(n, '1000**234669');
    n = Repository.mergeNumber(n, '100012xxxxxx');
    expect(n, '100012234669');
    expect(Repository.mergeNumber(n, '4669'), n, reason: 'a shorter form adds nothing');
    expect(Repository.mergeNumber('1*******1755', '2*******9999'), '1*******1755', reason: 'another account');
    expect(Repository.mergeNumber('', '1000123456789'), '1000123456789');
  });

  test('Amharic messages give the account number too', () {
    final p = parseSms('CBE', 'ውድ ደንበኛችን ሂሳብ ቁጥርዎ 1000****4669 በ ብር 440.66 ገቢ ተደርጓል። ቀሪ ሂሳብዎ ብር 493.00 ነው።');
    expect(p?.accountHint, '1000****4669');
  });

  test('every card keeps its text readable and its brand colour', () {
    for (final p in providers) {
      final pal = CardPalette.of(p.id, p.color);
      for (final c in [pal.top, pal.bottom]) {
        final x = pal.ink.computeLuminance(), y = c.computeLuminance();
        final contrast = (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
        expect(contrast, greaterThan(4.5), reason: '${p.id} ${c.toARGB32().toRadixString(16)}');
      }
    }
    // Light brands keep their colour with dark text instead of turning brown.
    expect(CardPalette.of('boa', 0).top, const Color(0xFFF0AB2E));
    expect(CardPalette.of('boa', 0).ink.computeLuminance(), lessThan(0.1));
    expect(CardPalette.of('cbe', 0).ink, Colors.white);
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
