import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

/// What a map marker stands for; each kind gets its own drawn icon.
enum MapMarkerKind { pin, store, person, car, motorcycle }

/// Draws emoji "bubble" markers (store, waving person, vehicles) once and
/// caches them, so maps show big recognisable icons instead of plain pins.
abstract final class MapMarkerIcons {
  static final Map<String, gmaps.BitmapDescriptor> _cache = {};

  static String _emoji(MapMarkerKind kind, int frame) => switch (kind) {
        MapMarkerKind.store => '🏪',
        // Two frames: the person waves / bounces while waiting.
        MapMarkerKind.person => frame.isEven ? '🙋' : '🙋‍♂️',
        MapMarkerKind.car => '🚗',
        MapMarkerKind.motorcycle => '🏍️',
        MapMarkerKind.pin => '📍',
      };

  static double _size(MapMarkerKind kind, int frame) => switch (kind) {
        MapMarkerKind.store => 64,
        MapMarkerKind.person => frame.isEven ? 56 : 50,
        MapMarkerKind.car || MapMarkerKind.motorcycle => 58,
        MapMarkerKind.pin => 44,
      };

  static Color _ring(MapMarkerKind kind) => switch (kind) {
        MapMarkerKind.store => const Color(0xFF2E7D32),
        MapMarkerKind.person => const Color(0xFFF57C00),
        MapMarkerKind.car || MapMarkerKind.motorcycle => const Color(0xFF1565C0),
        MapMarkerKind.pin => const Color(0xFF616161),
      };

  /// Cached descriptor; null until drawn (call [load] first).
  static gmaps.BitmapDescriptor? cached(MapMarkerKind kind, [int frame = 0]) =>
      _cache['${kind.name}_${frame % 2}'];

  static Future<void> load(MapMarkerKind kind) async {
    for (final frame in [0, 1]) {
      final key = '${kind.name}_$frame';
      if (_cache.containsKey(key)) continue;
      _cache[key] = await _draw(kind, frame);
    }
  }

  static Future<gmaps.BitmapDescriptor> _draw(
    MapMarkerKind kind,
    int frame,
  ) async {
    const scale = 3.0;
    final logical = _size(kind, frame);
    final px = logical * scale;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(px / 2, px / 2);
    final radius = px / 2 - 4 * scale;

    canvas.drawCircle(
      center.translate(0, 2 * scale),
      radius,
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(center, radius, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = _ring(kind)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * scale,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: _emoji(kind, frame),
        style: TextStyle(fontSize: radius * 1.05),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

    final image =
        await recorder.endRecording().toImage(px.round(), px.round());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return gmaps.BytesMapBitmap(
      bytes!.buffer.asUint8List(),
      width: logical,
      height: logical,
    );
  }
}
