import 'package:geolocator/geolocator.dart';

import '../../../../shared/models/place.dart';
import 'places_catalog.dart';

/// Resolves the device GPS position for "Use current location".
///
/// Falls back to [PlacesCatalog.currentLocation] when permission/GPS is
/// unavailable (emulator without mock location, etc.).
class DeviceLocationService {
  const DeviceLocationService();

  Future<({Place place, bool fromGps})> resolveCurrent({
    required String currentLocationLabel,
  }) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return (place: PlacesCatalog.currentLocation, fromGps: false);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (place: PlacesCatalog.currentLocation, fromGps: false);
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return (
        place: PlacesCatalog.placeFromCoordinates(
          pos.latitude,
          pos.longitude,
          pinnedLabel: currentLocationLabel,
        ),
        fromGps: true,
      );
    } catch (_) {
      return (place: PlacesCatalog.currentLocation, fromGps: false);
    }
  }
}
