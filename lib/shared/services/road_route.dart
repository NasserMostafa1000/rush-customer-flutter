import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

/// Road geometry and length through waypoints (free OSRM routing).
class RoadRoute {
  const RoadRoute(this.points, this.distanceMeters);
  final List<LatLng> points;
  final double distanceMeters;
}

final Dio _dio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 8),
  ),
);

/// Street route through [points] in order; null when unavailable.
Future<RoadRoute?> fetchRoadRoute(List<LatLng> points) async {
  if (points.length < 2) return null;
  final coords =
      points.map((p) => '${p.longitude},${p.latitude}').join(';');
  try {
    final res = await _dio.get<Map<String, dynamic>>(
      'https://router.project-osrm.org/route/v1/driving/$coords',
      queryParameters: {'overview': 'full', 'geometries': 'polyline'},
    );
    final routes = (res.data?['routes'] as List?) ?? const [];
    if (routes.isEmpty) return null;
    final r = routes.first as Map;
    return RoadRoute(
      decodePolyline((r['geometry'] as String?) ?? ''),
      ((r['distance'] as num?) ?? 0).toDouble(),
    );
  } on DioException catch (e) {
    debugPrint('Road route failed: ${e.message}');
    return null;
  }
}

String _k(LatLng p, int d) =>
    '${p.latitude.toStringAsFixed(d)},${p.longitude.toStringAsFixed(d)}';

final _roadRouteProvider =
    FutureProvider.autoDispose.family<List<LatLng>?, String>((ref, key) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 3), link.close);
  ref.onDispose(timer.cancel);
  final pts = key.split('>').map((s) {
    final p = s.split(',');
    return LatLng(double.parse(p[0]), double.parse(p[1]));
  }).toList();
  return (await fetchRoadRoute(pts))?.points;
});

/// Line following the streets through [path]; the straight [path] until the
/// road geometry arrives (or if routing is unavailable).
List<LatLng> roadLine(WidgetRef ref, List<LatLng> path) {
  if (path.length < 2) return path;
  // First point is the moving rider: coarse key so it doesn't refetch often.
  final key = [
    _k(path.first, 3),
    for (final p in path.skip(1)) _k(p, 5),
  ].join('>');
  final pts = ref.watch(_roadRouteProvider(key)).valueOrNull;
  if (pts == null || pts.length < 2) return path;
  return [path.first, ...pts];
}

/// Google/OSRM encoded polyline → points.
List<LatLng> decodePolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;
  while (index < encoded.length) {
    for (var i = 0; i < 2; i++) {
      var shift = 0;
      var result = 0;
      int b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final delta = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      if (i == 0) {
        lat += delta;
      } else {
        lng += delta;
      }
    }
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return points;
}
