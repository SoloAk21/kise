/// The opening: the Kise logo is put together like a real pocket (ኪስ), then gives way to the app.
library;

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'widgets.dart' show kisePocket;

/// Covers [child] while the app starts, once per cold start. The app loads underneath at the same time.
///
/// The first frame is the plain green circle that Android's own splash shows
/// (`res/drawable/launch_circle.xml`, same size and place), so the two join without a cut.
class LaunchCover extends StatefulWidget {
  const LaunchCover({super.key, required this.ready, this.shift = 0, required this.child});

  /// The first screen is there to be shown.
  final bool ready;

  /// How far (physical pixels) this view's middle lies below the window's, where the splash is centred.
  final double shift;
  final Widget child;

  static const sewing = Duration(milliseconds: 950);
  static const leave = Duration(milliseconds: 180);

  /// Diameter of the circle; keep in step with `launch_circle.xml`.
  static const size = 160.0;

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

  void _finish() {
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
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _LaunchPainter(
                  _built,
                  _left,
                  page: Theme.of(context).scaffoldBackgroundColor,
                  up: widget.shift / MediaQuery.devicePixelRatioOf(context),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _LaunchPainter extends CustomPainter {
  _LaunchPainter(this.built, this.left, {required this.page, required this.up})
    : super(repaint: Listenable.merge([built, left]));
  final ValueNotifier<double> built, left;
  final Color page;
  final double up;

  @override
  void paint(Canvas canvas, Size size) {
    final gone = Curves.easeIn.transform(left.value);
    final fade = gone > 0;
    if (fade) canvas.saveLayer(Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: 1 - gone));
    canvas.drawRect(Offset.zero & size, Paint()..color = page);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2 - up);
    canvas.scale(LaunchCover.size / 108);
    canvas.translate(-54, -54);
    paintPocket(canvas, built.value);
    canvas.restore();
    if (fade) canvas.restore();
  }

  @override
  bool shouldRepaint(_LaunchPainter old) => old.page != page || old.up != up;
}

/// The logo at moment [t] of being made, on its 108-unit grid: 0 is the bare green circle and
/// 1 is exactly the logo.
///
/// Two pieces of cloth meet, the hem comes down on them, a thread sews them together, and the
/// finished pocket opens to take in a banknote.
void paintPocket(Canvas canvas, double t) {
  double part(double from, double to, [Curve c = Curves.easeInOut]) =>
      c.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

  final white = Paint()..color = Colors.white;
  final circle = Rect.fromCircle(center: const Offset(54, 54), radius: 54);
  canvas.drawOval(circle, Paint()..color = Kc.accent);
  if (t <= 0) return;
  if (t < 1) {
    canvas.save();
    canvas.clipPath(Path()..addOval(circle));
  }

  const joined = .40;
  if (t < joined) {
    final cloth = part(0, .30, Curves.easeOutCubic), hem = part(.12, joined, Curves.easeOutCubic);
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(54 + side * 48 * (1 - cloth), 60 + 14 * (1 - cloth));
      canvas.rotate(side * .5 * (1 - cloth));
      canvas.translate(-54, -60);
      canvas.clipRect(side < 0 ? const Rect.fromLTRB(30, 47, 54, 82) : const Rect.fromLTRB(54, 47, 78, 82));
      canvas.drawPath(kisePocket(), white);
      canvas.restore();
    }
    if (hem > 0) canvas.drawRect(Rect.fromLTWH(36, 38 - 50 * (1 - hem), 36, 9), white);
  } else {
    // How far the mouth of the pocket stands open.
    final open = part(.48, .62) * (1 - part(.80, .96));
    if (open > 0) {
      canvas.drawPath(
        Path()
          ..moveTo(36, 38)
          ..quadraticBezierTo(54, 38 - 7 * open, 72, 38)
          ..quadraticBezierTo(54, 38 + 11 * open, 36, 38),
        Paint()..color = Kc.brand.last,
      );
    }
    final note = part(.54, .84);
    if (note > 0 && note < 1) _paintNote(canvas, -18 + 68 * note);
    canvas.drawPath(kisePocket(dip: 11 * open), white);

    final thread = Paint()
      ..color = Kc.accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final sewn = part(joined, .66), seam = 1 - part(.80, .96);
    if (seam > 0) _sew(canvas, sewn, thread..strokeWidth = 1.3, seam);
    final line = part(.44, .66);
    if (line > 0) {
      final dip = 9 * open;
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(36, 40, 38.5 + 31.5 * line, 60));
      canvas.drawPath(
        Path()
          ..moveTo(40, 47)
          ..quadraticBezierTo(54, 47 + dip, 68, 47),
        thread
          ..color = Kc.accent
          ..strokeWidth = 2.5,
      );
      canvas.restore();
    }
  }
  if (t < 1) canvas.restore();
}

/// A plain banknote in the logo's own green, tinted light; [top] is its upper edge.
void _paintNote(Canvas canvas, double top) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(43, top, 22, 17), const Radius.circular(1.6)),
    Paint()..color = const Color(0xFFBFE6D6),
  );
  final ink = Paint()
    ..color = Kc.accent
    ..style = PaintingStyle.stroke
    ..strokeWidth = .9;
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(45, top + 2, 18, 13), const Radius.circular(.8)), ink);
  canvas.drawCircle(Offset(54, top + 8.5), 3.1, ink);
}

/// The stitches just inside the pocket's edge, laid one after another up to [upTo] (0 to 1).
final PathMetric _seam = (Path()
      ..moveTo(39, 51)
      ..lineTo(39, 60)
      ..cubicTo(39, 67, 46.5, 72, 54, 75.6)
      ..cubicTo(61.5, 72, 69, 67, 69, 60)
      ..lineTo(69, 51))
    .computeMetrics()
    .first;

void _sew(Canvas canvas, double upTo, Paint thread, double opacity) {
  thread.color = Kc.accent.withValues(alpha: opacity);
  const count = 15;
  final step = _seam.length / (count - .45);
  for (var i = 0; i < count; i++) {
    final from = i * step, to = math.min(from + step * .55, upTo * _seam.length);
    if (to <= from) break;
    canvas.drawPath(_seam.extractPath(from, to), thread);
  }
}
