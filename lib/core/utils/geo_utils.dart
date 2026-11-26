import 'dart:math' as math;

/// Small geo helpers (no map SDK required).
abstract final class GeoUtils {
  /// Great-circle distance in kilometres (haversine).
  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(a.toDouble()));
  }

  /// Road distance is longer than the straight line; apply a typical factor.
  static double roadDistanceKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) =>
      distanceKm(lat1, lng1, lat2, lng2) * 1.3;

  static double lerp(double a, double b, double t) => a + (b - a) * t;

  static double _rad(double deg) => deg * math.pi / 180;
}
