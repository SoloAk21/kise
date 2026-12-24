/// The opening: one thread draws the pocket (ኪስ), the pocket fills, and the app opens out of it.
library;

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart' show SystemChrome, SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart' show kisePocket;

/// Covers [child] while the app starts, once per cold start. The app loads underneath at the same time.
///
/// The first frame is what Android's own splash shows: a green screen with only the logo's short line
/// on it (`res/drawable/launch_line.xml`, same size and place), so the two join without a cut.
class LaunchCover extends StatefulWidget {
  const LaunchCover({super.key, required this.ready, this.shift = 0, required this.child});

  /// The first screen is there to be shown.
  final bool ready;

  /// How far (physical pixels) this view's middle lies below the window's, where the splash is centred.
  final double shift;
  final Widget child;

  static const sewing = Duration(milliseconds: 880);
  static const leave = Duration(milliseconds: 360);

  /// Logical pixels per unit of the logo's 108-unit grid; keep in step with `launch_line.xml`.
  static const scale = 2.4;

  /// The middle of the pocket on that grid, which sits in the middle of the screen.
  static const middle = Offset(54, 58.5);

  @override
  State<LaunchCover> createState() => _LaunchCoverState();
}

class _LaunchCoverState extends State<LaunchCover> with SingleTickerProviderStateMixin {
  /// Opening the database holds up a few frames. Counting at most this much per frame makes the
  /// pocket wait for them instead of jumping ahead.
  static const _longestStep = Duration(milliseconds: 32);

  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _built = ValueNotifier(0.0), _left = ValueNotifier(0.0);
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Remove animations" is on: the finished logo while the app loads, and nothing after that.
    if (MediaQuery.disableAnimationsOf(context)) {
      _built.value = 1;
      if (widget.ready) _finish();
    }
  }

  @override
  void didUpdateWidget(LaunchCover old) {
    super.didUpdateWidget(old);
    if (_done || !widget.ready || old.ready) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _finish();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  /// The system bars belong to the green screen while it is up (Android 14 and older draw them apart).
  static const _bars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Kc.accent,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  /// How Android had them before; pages with an app bar then set their own on top.
  static const _barsAfter = SystemUiOverlayStyle(
    statusBarColor: Color(0x40000000),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  void _finish() {
    SystemChrome.setSystemUIOverlayStyle(_barsAfter);
    _ticker.stop();
    _done = true; // Always followed by a build, or inside setState.
  }

  void _tick(Duration now) {
    final gone = now - _last;
    _last = now;
    final us = math.min(gone.inMicroseconds, _longestStep.inMicroseconds);
    if (_built.value < 1) {
      _built.value = math.min(1, _built.value + us / LaunchCover.sewing.inMicroseconds);
    } else if (!widget.ready) {
      _ticker.stop(); // The logo is whole and waits; didUpdateWidget goes on from here.
    } else {
      _left.value = math.min(1, _left.value + us / LaunchCover.leave.inMicroseconds);
      if (_left.value == 1) setState(_finish);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _built.dispose();
    _left.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    textDirection: TextDirection.ltr,
    children: [
      widget.child,
      if (!_done)
        ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _built.value = 1, // In a hurry: a tap skips to the end.
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: _bars,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _LaunchPainter(_built, _left, up: widget.shift / MediaQuery.devicePixelRatioOf(context)),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _LaunchPainter extends CustomPainter {
  _LaunchPainter(this.built, this.left, {required this.up}) : super(repaint: Listenable.merge([built, left]));
  final ValueNotifier<double> built, left;
  final double up;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Offset.zero & size, green = Paint()..color = Kc.accent;
    final centre = Offset(size.width / 2, size.height / 2 - up);
    const middle = LaunchCover.middle;
    if (left.value == 0) {
      canvas.drawRect(screen, green);
      canvas.translate(centre.dx, centre.dy);
      canvas.scale(LaunchCover.scale);
      canvas.translate(-middle.dx, -middle.dy);
      paintOpening(canvas, built.value);
      return;
    }
    // The pocket grows until the whole screen is inside it, and the app is what it holds.
    // From its middle, the pocket reaches at least 14 units sideways and 9 down.
    final full = math.max(size.width / 2 / 14, (size.height / 2 + up.abs()) / 9);
    final way = Curves.easeInOutSine.transform(left.value);
    final scale = LaunchCover.scale * math.pow(full / LaunchCover.scale, way);
    final m = Matrix4.identity()
      ..translateByDouble(centre.dx, centre.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
    final pocket = kisePocket().transform(m.storage);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(screen)
        ..addPath(pocket, Offset.zero),
      green,
    );
    final cloth = 1 - Curves.easeOut.transform((left.value / .6).clamp(0.0, 1.0));
    if (cloth == 0) return;
    canvas.drawPath(pocket, Paint()..color = Colors.white.withValues(alpha: cloth));
    canvas.save();
    canvas.transform(m.storage);
    canvas.drawPath(_line, _thread(Kc.accent.withValues(alpha: cloth * cloth)));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LaunchPainter old) => old.up != up;
}

/// The one thing that never moves: the short line of the logo.
final _line = Path()
  ..moveTo(40, 47)
  ..lineTo(68, 47);

/// The thread runs on from the line's right end, up to the corner and once around the pocket, lying just
/// inside its edge.
const _fine = 1.3;
final PathMetric _run = (Path()
      ..moveTo(68, 47)
      ..cubicTo(70.4, 47, 71.35, 45.4, 71.35, 43)
      ..lineTo(71.35, 38.65)
      ..lineTo(36.65, 38.65)
      ..lineTo(36.65, 60)
      ..cubicTo(36.65, 68.5, 45.2, 74.3, 54, 78.25)
      ..cubicTo(62.8, 74.3, 71.35, 68.5, 71.35, 60)
      ..lineTo(71.35, 43))
    .computeMetrics()
    .first;

Paint _thread(Color c, [double width = 2.5]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The mark on its green ground at moment [t], on the logo's 108-unit grid: 0 is the short line alone,
/// 1 is exactly the logo's pocket.
///
/// A single thread leaves the line and draws the pocket, then the pocket fills from the bottom. The line
/// stays where it is throughout: white on the green, green once the white has risen past it.
void paintOpening(Canvas canvas, double t) {
  double part(double from, double to, Curve c) => c.transform(((t - from) / (to - from)).clamp(0.0, 1.0));
  final filled = part(.50, .90, Curves.easeInOutCubic);
  final white = Paint()..color = Colors.white;
  if (filled == 1) {
    canvas.drawPath(kisePocket(), white);
    canvas.drawPath(_line, _thread(Kc.accent));
    return;
  }

  canvas.drawPath(_line, _thread(Colors.white));
  final run = part(.04, .60, Curves.easeInOutCubic);
  if (run == 0) return;
  canvas.drawPath(_run.extractPath(0, _run.length * run), _thread(Colors.white, _fine));
  if (filled > 0) {
    canvas.save();
    final level = 81 - 45 * filled, tilt = 4 * math.sin(filled * math.pi * 2) * (1 - filled);
    canvas.clipPath(
      Path()
        ..moveTo(36, level + tilt)
        ..cubicTo(48, level + tilt, 60, level - tilt, 72, level - tilt)
        ..lineTo(72, 82)
        ..lineTo(36, 82)
        ..close(),
    );
    canvas.drawPath(kisePocket(), white);
    canvas.drawPath(_line, _thread(Kc.accent));
    canvas.restore();
  }
}
