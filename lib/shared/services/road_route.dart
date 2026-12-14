import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../features/addresses/data/datasources/google_places_service.dart';

String _k(LatLng p, int d) =>
    '${p.latitude.toStringAsFixed(d)},${p.longitude.toStringAsFixed(d)}';

final _roadRouteProvider =
    FutureProvider.autoDispose.family<List<LatLng>?, String>((ref, key) async {
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 3), link.close);
  ref.onDispose(timer.cancel);
  final pts = key.split('>').map((s) {
    final p = s.split(',');
    return (double.parse(p[0]), double.parse(p[1]));
  }).toList();
  final encoded = await GooglePlacesService.instance.roadPolyline(pts);
  return encoded == null ? null : decodePolyline(encoded);
});

/// Line following the streets through [path] (Google Routes API); the
/// straight [path] until the road geometry arrives or if it's unavailable.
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

/// Google encoded polyline → points.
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
