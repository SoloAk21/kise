import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/core/model/models.dart';
import 'package:kise/core/sms/parser.dart';
import 'package:kise/core/sms/providers.dart';
import 'package:kise/data/repository.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart' show kiseLocalizationsDelegates;
import 'package:kise/ui/bank_card.dart';
import 'package:kise/ui/provider_logos.dart';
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

  Set<String> files(String folder) => {
    for (final f in Directory(folder).listSync())
      if (f.path.endsWith('.webp')) f.uri.pathSegments.last.replaceAll('.webp', ''),
  };

  test('every logo has its card mark (run tool/make_marks.py after adding one)', () {
    expect(files('assets/marks'), files('assets/providers'));
  });

  testWidgets('no card mark is a block: the background is gone and the shape has gaps', (t) async {
    await t.runAsync(() async {
      for (final id in files('assets/marks')) {
        final codec = await ui.instantiateImageCodec(File('assets/marks/$id.webp').readAsBytesSync());
        final im = (await codec.getNextFrame()).image;
        final px = (await im.toByteData())!;
        final n = im.width;
        var left = n, top = n, right = 0, bottom = 0, ink = 0.0;
        for (var y = 0; y < n; y++) {
          for (var x = 0; x < n; x++) {
            final a = px.getUint8((y * n + x) * 4 + 3);
            ink += a / 255;
            if (a < 40) continue;
            if (x < left) left = x;
            if (x > right) right = x;
            if (y < top) top = y;
            if (y > bottom) bottom = y;
          }
        }
        final w = right - left + 1, h = bottom - top + 1;
        // All the same size and in the middle, so that every card looks alike.
        expect(w > h ? w : h, closeTo(n * 0.72, 6), reason: '$id size');
        expect((left + right) / 2, closeTo(n / 2, 5), reason: '$id across');
        expect((top + bottom) / 2, closeTo(n / 2, 5), reason: '$id down');
        // A plain rectangle would fill its box; a disc fills 79 %.
        expect(ink / (w * h), inInclusiveRange(0.05, 0.82), reason: '$id is a block or is empty');
        im.dispose();
      }
    });
  });

  for (final (width, scale, brightness) in [
    (265.0, 1.0, Brightness.light), // the card on a 320 wide phone
    (265.0, 2.0, Brightness.light),
    (320.0, 2.0, Brightness.dark),
    (412.0, 1.3, Brightness.light),
    (800.0, 1.0, Brightness.dark),
  ]) {
    testWidgets('every institution at ${width.toInt()}, text x$scale, ${brightness.name}: its mark, no letters', (
      t,
    ) async {
      await t.runAsync(loadProviderLogos);
      t.view.physicalSize = Size(width, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final p in [...providers, cashProvider]) {
        await t.pumpWidget(
          MaterialApp(
            theme: ThemeData(brightness: brightness),
            supportedLocales: L.supportedLocales,
            localizationsDelegates: kiseLocalizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: Center(
                child: BankCard(
                  account: Account(id: 1, providerId: p.id, label: '', numberHint: '4669', balance: 37854459),
                  lang: 'en',
                  holder: 'Abebe Kebede',
                ),
              ),
            ),
          ),
        );
        await t.pump();
        expect(t.takeException(), isNull, reason: p.id);
        final mark = find.byWidgetPredicate(
          (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.startsWith('assets/marks/'),
        );
        expect(mark, providerLogos.containsKey(p.id) ? findsOneWidget : findsNothing, reason: p.id);
        if (providerLogos.containsKey(p.id)) {
          expect(((t.widget(mark) as Image).image as AssetImage).assetName, 'assets/marks/${p.id}.webp');
        }
      }
    });
  }
}
