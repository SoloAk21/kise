import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kise/l10n/app_localizations.dart';
import 'package:kise/main.dart';
import 'package:kise/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Google Play: SMS may only be requested after the app has said what it reads and the person agreed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('kise/native');
  final calls = <String>[];
  var granted = false;

  setUp(() {
    calls.clear();
    granted = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
      calls.add(c.method);
      if (c.method == 'sms.requestPermission') return granted = true;
      return granted;
    });
  });

  Future<List<bool>> open(WidgetTester tester) async {
    final results = <bool>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: kiseLocalizationsDelegates,
      supportedLocales: L.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await askSmsAccess(context)),
          child: const Text('go'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('explains first, asks Android only after a yes', (tester) async {
    final results = await open(tester);
    final l = L.of(tester.element(find.text('go')));
    expect(find.textContaining(l.smsDisclosure), findsOneWidget);
    expect(calls, isNot(contains('sms.requestPermission')));
    await tester.tap(find.text(l.allowSms));
    await tester.pumpAndSettle();
    expect(calls, contains('sms.requestPermission'));
    expect(results, [true]);
  });

  testWidgets('a no, or a tap outside, never asks Android', (tester) async {
    final results = await open(tester);
    final l = L.of(tester.element(find.text('go')));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.textContaining(l.smsDisclosure), findsOneWidget);
    await tester.tap(find.text(l.notNow));
    await tester.pumpAndSettle();
    expect(calls, isNot(contains('sms.requestPermission')));
    expect(results, [false]);
  });

  testWidgets('no explanation when access is already there', (tester) async {
    granted = true;
    final results = await open(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(results, [true]);
  });
}
