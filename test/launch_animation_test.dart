import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kise/ui/launch_animation.dart';
import 'package:kise/ui/theme.dart';
import 'package:kise/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a page under the cover. The page counts taps so a test can tell when it is reachable.
class _App extends StatelessWidget {
  const _App({required this.ready, this.still = false, this.onTap});
  final bool ready, still;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: buildTheme(Brightness.light),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: LaunchCover(ready: ready, child: child!),
    ),
    home: Scaffold(
      body: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: const SizedBox.expand()),
    ),
  );
}

final _cover = find.byWidgetPredicate((w) => w is CustomPaint && '${w.painter.runtimeType}' == '_LaunchPainter');

Future<List<int>> _pixels(void Function(Canvas) draw) async {
  final r = ui.PictureRecorder();
  draw(Canvas(r));
  final image = await r.endRecording().toImage(324, 324);
  return (await image.toByteData())!.buffer.asUint8List();
}

void main() {
  Future<void> run(WidgetTester t, Duration d) async {
    for (var ms = 0; ms < d.inMilliseconds; ms += 16) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('ends on exactly the Kise logo and starts as the bare circle', (t) async {
    await t.runAsync(() async {
      Future<List<int>> at(double moment) => _pixels((c) {
        c.scale(3);
        paintPocket(c, moment);
      });
      late CustomPainter logo;
      await t.pumpWidget(const MaterialApp(home: Center(child: KiseLogo(size: 324))));
      logo = t.widget<CustomPaint>(find.descendant(of: find.byType(KiseLogo), matching: find.byType(CustomPaint))).painter!;
      expect(await at(1), await _pixels((c) => logo.paint(c, const Size.square(324))));
      final bare = await _pixels((c) => c.drawCircle(const Offset(162, 162), 162, Paint()..color = Kc.accent));
      expect(await at(0), bare);
    });
  });

  testWidgets('gives way to the app in about a second', (t) async {
    var taps = 0;
    await t.pumpWidget(_App(ready: true, onTap: () => taps++));
    await run(t, const Duration(milliseconds: 600));
    expect(_cover, findsOneWidget);
    await run(t, const Duration(milliseconds: 650));
    expect(_cover, findsNothing);
    await t.tapAt(const Offset(100, 100));
    expect(taps, 1);
  });

  testWidgets('the whole logo waits while the app is still loading', (t) async {
    await t.pumpWidget(const _App(ready: false));
    await run(t, const Duration(seconds: 3));
    expect(_cover, findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'nothing runs while it waits');
    await t.pumpWidget(const _App(ready: true));
    await run(t, const Duration(milliseconds: 250));
    expect(_cover, findsNothing);
  });

  testWidgets('a held-up frame pauses the pocket instead of skipping it', (t) async {
    await t.pumpWidget(const _App(ready: true));
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(seconds: 2));
    expect(_cover, findsOneWidget);
  });

  testWidgets('a tap skips it and never reaches the page beneath', (t) async {
    var taps = 0;
    await t.pumpWidget(_App(ready: true, onTap: () => taps++));
    await run(t, const Duration(milliseconds: 100));
    await t.tapAt(const Offset(100, 100));
    await run(t, const Duration(milliseconds: 250));
    expect(_cover, findsNothing);
    expect(taps, 0);
  });

  testWidgets('"Remove animations" shows no animation', (t) async {
    await t.pumpWidget(const _App(ready: false, still: true));
    await run(t, const Duration(milliseconds: 100));
    expect(_cover, findsOneWidget);
    await t.pumpWidget(const _App(ready: true, still: true));
    expect(_cover, findsNothing);
  });

  test("Android's own splash shows the same circle on the same page colour", () {
    const res = 'android/app/src/main/res';
    String hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
    expect(File('$res/values/colors.xml').readAsStringSync(), contains(hex(Kc.page)));
    expect(File('$res/values-night/colors.xml').readAsStringSync(), contains(hex(Kc.bgDark)));
    final circle = File('$res/drawable/launch_circle.xml').readAsStringSync();
    expect(circle, contains('#0E7A5A'));
    expect(circle, contains('a${LaunchCover.size ~/ 2},${LaunchCover.size ~/ 2} '));
  });
}
