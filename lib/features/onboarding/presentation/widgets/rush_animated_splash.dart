import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Figma "RUSH · Splash 01→04": location pin with glow → route draws to the
/// destination → journey slides down while the RUSH logo is revealed.
/// Geometry is in the design's 300×200 "Journey" frame and scaled.
class RushAnimatedSplash extends StatefulWidget {
  const RushAnimatedSplash({super.key, this.onFinished});

  final VoidCallback? onFinished;

  static const Duration duration = Duration(milliseconds: 2600);
  static const Color background = Color(0xFFF8FBF6);

  @override
  State<RushAnimatedSplash> createState() => _RushAnimatedSplashState();
}

class _RushAnimatedSplashState extends State<RushAnimatedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: RushAnimatedSplash.duration,
  )
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onFinished?.call();
    })
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _seg(double t, double a, double b) =>
      Curves.easeInOut.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = math.min(box.maxWidth * 0.77, 340.0);
        final s = w / 300;
        final journeyH = 200 * s;
        final logoH = 222 * s;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final pinIn = _seg(t, 0.0, 0.18);
            final route = _seg(t, 0.2, 0.55);
            final dest = _seg(t, 0.5, 0.62);
            final slide = _seg(t, 0.62, 0.85);
            final logo = _seg(t, 0.68, 0.95);
            final cy = box.maxHeight / 2;
            // Journey starts centred, ends just below the logo (Figma 04).
            final journeyTop =
                (cy - journeyH / 2) + slide * (logoH / 2 + 4 * s);
            return Stack(
              children: [
                Positioned(
                  left: (box.maxWidth - w) / 2,
                  top: cy - logoH / 2 - (1 - logo) * 12 * s - slide * 60 * s,
                  width: w,
                  height: logoH,
                  child: Opacity(
                    opacity: logo,
                    child: Image.asset(
                      'assets/images/splash/rush_logo.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  left: (box.maxWidth - w) / 2,
                  top: journeyTop,
                  width: w,
                  height: journeyH,
                  child: CustomPaint(
                    painter: _JourneyPainter(
                      pin: pinIn,
                      route: route,
                      destination: dest,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _JourneyPainter extends CustomPainter {
  _JourneyPainter({
    required this.pin,
    required this.route,
    required this.destination,
  });

  final double pin;
  final double route;
  final double destination;

  static const _light = Color(0xFF84CC16);
  static const _main = Color(0xFF65A30D);
  static const _dark = Color(0xFF245501);

  Path _pinPath(double cx, double top, double w, double h) {
    // Teardrop pin with a round hole, matching Figma "Pin silhouette".
    final r = w / 2;
    final cyc = top + r;
    final outer = Path()
      ..moveTo(cx, top + h)
      ..cubicTo(cx, top + h, cx - r, cyc + r * 0.8, cx - r, cyc)
      ..arcToPoint(Offset(cx + r, cyc), radius: Radius.circular(r))
      ..cubicTo(cx + r, cyc + r * 0.8, cx, top + h, cx, top + h)
      ..close();
    final hole = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cyc), radius: r * 0.45));
    return Path.combine(PathOperation.difference, outer, hole);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300;
    canvas.scale(s);

    // Glow halos centred on the origin pin (Figma "Location glow").
    final glow = Paint()..color = _light;
    for (final (r, o) in [(60.0, 0.035), (44.0, 0.055), (30.0, 0.065)]) {
      canvas.drawCircle(
        const Offset(150, 100),
        r * (0.6 + 0.4 * pin),
        glow..color = _light.withValues(alpha: o * pin),
      );
    }

    // Route, drawn progressively.
    if (route > 0) {
      final path = Path()
        ..moveTo(75, 151.5)
        ..cubicTo(75, 131.5, 144, 133.5, 157, 118.5)
        ..cubicTo(179, 93.5, 195, 105.5, 225, 91.5);
      final metric = path.computeMetrics().first;
      final drawn = metric.extractPath(0, metric.length * route);
      canvas.drawPath(
        drawn,
        Paint()
          ..color = _main
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      // Moving point along the route.
      final tan = metric.getTangentForOffset(metric.length * route);
      if (tan != null && route < 1) {
        canvas.drawCircle(tan.position, 5, Paint()..color = _dark);
      }
      if (route >= 1) {
        canvas.drawCircle(const Offset(153, 121.5), 5, Paint()..color = _dark);
      }
    }

    // Origin pin: moves from centre to the route start as the route draws.
    final ox = 150 + (75 - 150) * route;
    final oy = 73 + (113.7 - 73) * route;
    final osc = 1 - 0.3 * route; // 40×54 → ~28×38
    canvas.save();
    canvas.translate(ox, oy + 54 * osc * (1 - pin) * 0.3);
    canvas.drawPath(
      _pinPath(0, 0, 40 * osc, 54 * osc),
      Paint()..color = _light.withValues(alpha: pin),
    );
    canvas.restore();

    // Destination pin pops in at the end of the route.
    if (destination > 0) {
      canvas.save();
      canvas.translate(225, 91.5);
      canvas.scale(destination);
      canvas.translate(-225, -91.5);
      canvas.drawPath(
        _pinPath(225, 48.3, 32, 43.2),
        Paint()..color = _light.withValues(alpha: destination),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_JourneyPainter old) =>
      old.pin != pin || old.route != route || old.destination != destination;
}
