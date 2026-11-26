import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A lat/lng pair used by [MapCanvas] without pulling in a map SDK.
class MapPoint {
  const MapPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// Stylised map surface drawn with a [CustomPainter].
///
/// Shows a street grid, a route between [pickup] and [dropoff], and an
/// optional [rider] marker. Swap this widget for `google_maps_flutter` once an
/// API key is available — the call sites only pass lat/lng points.
class MapCanvas extends StatelessWidget {
  const MapCanvas({
    super.key,
    this.pickup,
    this.dropoff,
    this.rider,
    this.height = 220,
    this.radius = 20,
    this.routeProgress,
    this.simplified = false,
  });

  final MapPoint? pickup;
  final MapPoint? dropoff;
  final MapPoint? rider;
  final double height;
  final double radius;

  /// 0..1 portion of the route already travelled (draws it solid).
  final double? routeProgress;

  /// Fewer grid lines / lighter pins — for full-screen pickers.
  final bool simplified;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvas = CustomPaint(
      isComplex: true,
      willChange: false,
      painter: _MapPainter(
        pickup: pickup,
        dropoff: dropoff,
        rider: rider,
        isDark: isDark,
        progress: routeProgress,
        simplified: simplified,
      ),
      child: height.isFinite
          ? SizedBox(height: height, width: double.infinity)
          : const SizedBox.expand(),
    );
    if (radius <= 0) return canvas;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: canvas,
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.pickup,
    required this.dropoff,
    required this.rider,
    required this.isDark,
    required this.progress,
    this.simplified = false,
  });

  final MapPoint? pickup;
  final MapPoint? dropoff;
  final MapPoint? rider;
  final bool isDark;
  final double? progress;
  final bool simplified;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = isDark ? const Color(0xFF1B2114) : const Color(0xFFEFF3E4);
    final road = isDark ? const Color(0xFF2B3320) : AppColors.white;
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    if (!simplified) {
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * 0.08,
              size.height * 0.12,
              size.width * 0.22,
              size.height * 0.2,
            ),
            const Radius.circular(10),
          ),
          Paint()..color = AppColors.primaryLight.withValues(alpha: 0.18),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * 0.66,
              size.height * 0.62,
              size.width * 0.3,
              size.height * 0.26,
            ),
            const Radius.circular(14),
          ),
          Paint()..color = AppColors.info.withValues(alpha: 0.14),
        );
    }

    // Street grid (lighter when simplified for fast full-screen pickers).
    final roadPaint = Paint()
      ..color = road
      ..strokeWidth = simplified ? 5 : 7
      ..strokeCap = StrokeCap.round;
    final minor = Paint()
      ..color = road
      ..strokeWidth = simplified ? 2.5 : 3.5;
    final rowDiv = simplified ? 4 : 6;
    final colDiv = simplified ? 5 : 8;
    for (var i = 1; i < rowDiv; i++) {
      final y = size.height * i / rowDiv;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y + (i.isEven ? 8 : -6)),
        i == rowDiv ~/ 2 ? roadPaint : minor,
      );
    }
    for (var i = 1; i < colDiv; i++) {
      final x = size.width * i / colDiv;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + (i.isOdd ? 10 : -8), size.height),
        i == colDiv ~/ 2 ? roadPaint : minor,
      );
    }
    canvas.drawLine(
      Offset(0, size.height * 0.9),
      Offset(size.width, size.height * 0.1),
      roadPaint,
    );

    final pts = <MapPoint>[
      if (pickup != null) pickup!,
      if (dropoff != null) dropoff!,
      if (rider != null) rider!,
    ];
    if (pts.isEmpty) return;

    final minLat = pts.map((p) => p.latitude).reduce(math.min);
    final maxLat = pts.map((p) => p.latitude).reduce(math.max);
    final minLng = pts.map((p) => p.longitude).reduce(math.min);
    final maxLng = pts.map((p) => p.longitude).reduce(math.max);
    final latSpan = math.max(maxLat - minLat, 0.004);
    final lngSpan = math.max(maxLng - minLng, 0.004);
    const pad = 44.0;

    Offset project(MapPoint p) {
      final x = pad + (p.longitude - minLng) / lngSpan * (size.width - pad * 2);
      final y = pad + (1 - (p.latitude - minLat) / latSpan) * (size.height - pad * 2);
      return Offset(x, y);
    }

    if (pickup != null && dropoff != null) {
      final a = project(pickup!);
      final b = project(dropoff!);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);

      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      if (progress != null) {
        for (final metric in path.computeMetrics()) {
          canvas.drawPath(
            metric.extractPath(0, metric.length * progress!.clamp(0.0, 1.0)),
            Paint()
              ..color = AppColors.primary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        }
      }
    }

    // Picker mode draws a fixed center pin in the overlay — skip map pin.
    if (!simplified && pickup != null) {
      _pin(canvas, project(pickup!), AppColors.primary, Icons.arrow_upward_rounded);
    }
    if (dropoff != null) {
      _pin(canvas, project(dropoff!), AppColors.secondary, Icons.flag_rounded);
    }
    if (rider != null) {
      final c = project(rider!);
      canvas
        ..drawCircle(c, 22, Paint()..color = AppColors.primary.withValues(alpha: 0.18))
        ..drawCircle(c, 14, Paint()..color = AppColors.white)
        ..drawCircle(c, 10, Paint()..color = AppColors.primaryDeep);
      _icon(canvas, c, Icons.two_wheeler_rounded, AppColors.white, 13);
    }
  }

  void _pin(Canvas canvas, Offset c, Color color, IconData icon) {
    canvas
      ..drawCircle(c.translate(0, 3), 16, Paint()..color = AppColors.black.withValues(alpha: 0.12))
      ..drawCircle(c, 16, Paint()..color = AppColors.white)
      ..drawCircle(c, 12.5, Paint()..color = color);
    _icon(canvas, c, icon, AppColors.white, 15);
  }

  void _icon(Canvas canvas, Offset c, IconData icon, Color color, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.pickup != pickup ||
      old.dropoff != dropoff ||
      old.rider != rider ||
      old.progress != progress ||
      old.isDark != isDark ||
      old.simplified != simplified;
}
