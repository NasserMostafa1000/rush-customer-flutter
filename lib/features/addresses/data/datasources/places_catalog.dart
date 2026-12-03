import '../../../../core/utils/geo_utils.dart';
import '../../../../shared/models/place.dart';

/// Offline list of well-known Dubai places used by the location picker and
/// mock data. Replace with a geocoding / places API when available.
abstract final class PlacesCatalog {
  static const Place downtown = Place(
    name: 'Downtown Dubai',
    address: 'Burj Khalifa Blvd, Downtown Dubai',
    latitude: 25.1972,
    longitude: 55.2744,
  );
  static const Place marina = Place(
    name: 'Dubai Marina',
    address: 'Marina Walk, Dubai Marina',
    latitude: 25.0805,
    longitude: 55.1403,
  );
  static const Place jlt = Place(
    name: 'Jumeirah Lakes Towers',
    address: 'Cluster D, JLT, Dubai',
    latitude: 25.0693,
    longitude: 55.1426,
  );
  static const Place businessBay = Place(
    name: 'Business Bay',
    address: 'Bay Square, Business Bay',
    latitude: 25.1860,
    longitude: 55.2620,
  );
  static const Place dubaiMall = Place(
    name: 'The Dubai Mall',
    address: 'Financial Center Rd, Downtown Dubai',
    latitude: 25.1985,
    longitude: 55.2796,
  );
  static const Place moe = Place(
    name: 'Mall of the Emirates',
    address: 'Sheikh Zayed Rd, Al Barsha 1',
    latitude: 25.1181,
    longitude: 55.2008,
  );
  static const Place laMer = Place(
    name: 'La Mer',
    address: 'Jumeirah 1, Jumeirah Beach Rd',
    latitude: 25.2330,
    longitude: 55.2640,
  );
  static const Place deira = Place(
    name: 'Deira City Centre',
    address: 'Baniyas Rd, Deira',
    latitude: 25.2532,
    longitude: 55.3307,
  );
  static const Place barsha = Place(
    name: 'Al Barsha Heights',
    address: 'Tecom, Al Barsha Heights',
    latitude: 25.0990,
    longitude: 55.1760,
  );
  static const Place difc = Place(
    name: 'DIFC Gate Village',
    address: 'Gate Village, DIFC',
    latitude: 25.2133,
    longitude: 55.2796,
  );
  static const Place alQuoz = Place(
    name: 'Al Quoz Creative Zone',
    address: 'Alserkal Avenue, Al Quoz',
    latitude: 25.1420,
    longitude: 55.2250,
  );
  static const Place airport = Place(
    name: 'Dubai International Airport',
    address: 'Terminal 3, Al Garhoud',
    latitude: 25.2528,
    longitude: 55.3644,
  );

  static const List<Place> all = [
    downtown,
    marina,
    jlt,
    businessBay,
    dubaiMall,
    moe,
    laMer,
    deira,
    barsha,
    difc,
    alQuoz,
    airport,
  ];

  /// Fallback when GPS is unavailable (emulator without mock location).
  static const Place currentLocation = Place(
    name: 'Current location',
    address: 'Business Bay, Dubai',
    latitude: 25.1860,
    longitude: 55.2620,
  );

  static List<Place> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Nearest catalog place, or `null` if farther than [maxKm].
  static Place? nearest(
    double latitude,
    double longitude, {
    double maxKm = 1.2,
  }) {
    Place? best;
    var bestKm = double.infinity;
    for (final p in all) {
      final km =
          GeoUtils.distanceKm(latitude, longitude, p.latitude, p.longitude);
      if (km < bestKm) {
        bestKm = km;
        best = p;
      }
    }
    if (best == null || bestKm > maxKm) return null;
    return best;
  }

  /// Builds a [Place] for a map pin (nearest known area, else pinned coords).
  static Place placeFromCoordinates(
    double latitude,
    double longitude, {
    String pinnedLabel = 'Pinned location',
  }) {
    final near = nearest(latitude, longitude);
    if (near != null) return near;
    return Place(
      name: pinnedLabel,
      address:
          '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
      latitude: latitude,
      longitude: longitude,
    );
  }
}
