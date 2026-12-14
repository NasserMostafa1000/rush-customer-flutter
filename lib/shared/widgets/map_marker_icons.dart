import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

/// What a map marker stands for; each kind gets its own drawn avatar.
enum MapMarkerKind { pin, store, person, car, motorcycle }

/// Ride-hailing style markers drawn from vector icons (no emoji):
/// pin-shaped avatars for the store / recipient, and a pulsing round
/// avatar for the moving vehicle. Drawn once and cached.
abstract final class MapMarkerIcons {
  static final Map<String, gmaps.BitmapDescriptor> _cache = {};

  static const _brandGreen = Color(0xFF1B8A4B);
  static const _brandGreenDark = Color(0xFF0F5E32);
  static const _orange = Color(0xFFFF8A00);
  static const _orangeDark = Color(0xFFE65100);
  static const _blue = Color(0xFF1E88E5);
  static const _blueDark = Color(0xFF0D47A1);

  static IconData _icon(MapMarkerKind kind) => switch (kind) {
        MapMarkerKind.store => Icons.storefront_rounded,
        MapMarkerKind.person => Icons.person_rounded,
        MapMarkerKind.car => Icons.directions_car_filled_rounded,
        MapMarkerKind.motorcycle => Icons.two_wheeler_rounded,
        MapMarkerKind.pin => Icons.place_rounded,
      };

  static (Color, Color) _colors(MapMarkerKind kind) => switch (kind) {
        MapMarkerKind.store => (_brandGreen, _brandGreenDark),
        MapMarkerKind.person => (_orange, _orangeDark),
        MapMarkerKind.car || MapMarkerKind.motorcycle => (_blue, _blueDark),
        MapMarkerKind.pin => (const Color(0xFF616161), const Color(0xFF424242)),
      };

  static bool isVehicle(MapMarkerKind k) =>
      k == MapMarkerKind.car || k == MapMarkerKind.motorcycle;

  /// Cached descriptor; null until drawn (call [load] first).
  static gmaps.BitmapDescriptor? cached(MapMarkerKind kind, [int frame = 0]) =>
      _cache['${kind.name}_${frame % 2}'];

  static Future<void> load(MapMarkerKind kind) async {
    for (final frame in [0, 1]) {
      final key = '${kind.name}_$frame';
      if (_cache.containsKey(key)) continue;
      _cache[key] = isVehicle(kind)
          ? await _drawVehicle(kind, frame)
          : await _drawPin(kind, frame);
    }
  }

  static const _scale = 3.0;

  static void _paintIcon(
    Canvas canvas,
    IconData icon,
    Offset center,
    double size,
    Color color,
  ) {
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
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  static Future<gmaps.BitmapDescriptor> _finish(
    ui.PictureRecorder recorder,
    double w,
    double h,
  ) async {
    final image = await recorder
        .endRecording()
        .toImage((w * _scale).round(), (h * _scale).round());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return gmaps.BytesMapBitmap(
      bytes!.buffer.asUint8List(),
      width: w,
      height: h,
    );
  }

  /// Teardrop pin: gradient head with a white ring + white avatar icon.
  /// Frame 1 lifts the head a little so the recipient "waves" / bobs.
  static Future<gmaps.BitmapDescriptor> _drawPin(
    MapMarkerKind kind,
    int frame,
  ) async {
    final big = kind == MapMarkerKind.store;
    final w = big ? 64.0 : 56.0;
    final h = w * 1.3;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_scale);
    final (light, dark) = _colors(kind);
    final lift = frame.isOdd ? 3.0 : 0.0;
    final r = w / 2 - 4;
    final c = Offset(w / 2, r + 4 - lift);
    final tip = Offset(w / 2, h - 2);

    // Ground shadow under the tip.
    canvas.drawOval(
      Rect.fromCenter(center: tip, width: w * 0.35, height: 6),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    // One outline (head + tail) so there is no seam between them.
    final tail = Path()
      ..moveTo(c.dx - r * 0.62, c.dy + r * 0.55)
      ..quadraticBezierTo(c.dx - r * 0.2, h * 0.84, tip.dx, tip.dy - 2)
      ..quadraticBezierTo(c.dx + r * 0.2, h * 0.84, c.dx + r * 0.62, c.dy + r * 0.55)
      ..close();
    final body = Path.combine(
      PathOperation.union,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      tail,
    );
    canvas.drawShadow(body, const Color(0xFF000000), 3, false);
    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, c.dy - r),
          Offset(0, h),
          [light, dark],
        ),
    );
    canvas.drawCircle(c, r - 5, Paint()..color = Colors.white);
    canvas.drawCircle(c, r - 9, Paint()..color = light.withValues(alpha: 0.14));
    _paintIcon(canvas, _icon(kind), c, r * 1.05, dark);
    return _finish(recorder, w, h);
  }

  /// Round vehicle avatar with a soft pulsing halo (frame toggles the halo).
  static Future<gmaps.BitmapDescriptor> _drawVehicle(
    MapMarkerKind kind,
    int frame,
  ) async {
    const w = 72.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_scale);
    final (light, dark) = _colors(kind);
    const c = Offset(w / 2, w / 2);

    final halo = frame.isEven ? w / 2 - 1 : w / 2 - 7;
    canvas.drawCircle(
      c,
      halo,
      Paint()..color = light.withValues(alpha: frame.isEven ? 0.18 : 0.30),
    );
    const r = 20.0;
    final disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    canvas.drawShadow(disc, const Color(0xFF000000), 4, false);
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(
      c,
      r - 3,
      Paint()
        ..shader = ui.Gradient.linear(
          c - const Offset(0, r),
          c + const Offset(0, r),
          [light, dark],
        ),
    );
    // Heading arrow above the disc. The marker is rotated to the bearing,
    // so "up" here is the direction the driver is moving.
    final arrow = Path()
      ..moveTo(c.dx, c.dy - r - 13)
      ..lineTo(c.dx - 8, c.dy - r - 1)
      ..lineTo(c.dx + 8, c.dy - r - 1)
      ..close();
    canvas.drawShadow(arrow, const Color(0xFF000000), 2, false);
    canvas.drawPath(arrow, Paint()..color = dark);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _paintIcon(canvas, _icon(kind), c, r * 1.15, Colors.white);
    return _finish(recorder, w, w);
  }
}
