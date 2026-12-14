import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../shared/models/place.dart';

/// One row of search-as-you-type results.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.title,
    required this.subtitle,
  });

  final String placeId;
  final String title;
  final String subtitle;
}

/// Real place search (companies, restaurants, landmarks, streets) via
/// Google Places API (New) + reverse geocoding via the Geocoding API.
///
/// Uses the same Maps key as the map (read from AndroidManifest through the
/// `rush/maps_config` channel). Every method returns `null` when the key is
/// missing or the APIs are not enabled, so callers can fall back to the local
/// catalog instead of breaking.
class GooglePlacesService {
  GooglePlacesService._();

  static final GooglePlacesService instance = GooglePlacesService._();

  static const _channel = MethodChannel('rush/maps_config');

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );

  Map<String, String>? _headers;
  String? _apiKey;
  bool _configLoaded = false;

  /// One token per picker session groups autocomplete + details for billing.
  String newSessionToken() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  Future<bool> _ensureConfig() async {
    if (_configLoaded) return _apiKey != null;
    _configLoaded = true;
    try {
      final cfg = await _channel.invokeMapMethod<String, dynamic>('get');
      final key = (cfg?['apiKey'] as String?)?.trim() ?? '';
      if (key.isEmpty || key.startsWith(r'${')) return false;
      _apiKey = key;
      final pkg = cfg?['package'];
      final cert = cfg?['cert'];
      _headers = {
        'X-Goog-Api-Key': key,
        if (pkg is String) 'X-Android-Package': pkg,
        if (cert is String) 'X-Android-Cert': cert,
      };
      return true;
    } on Object catch (e) {
      debugPrint('GooglePlacesService config unavailable: $e');
      return false;
    }
  }

  /// Encoded street polyline through [points] (lat,lng pairs) in order,
  /// from Google Routes API; null when unavailable.
  Future<String?> roadPolyline(List<(double, double)> points) async {
    if (points.length < 2 || !await _ensureConfig()) return null;
    Map<String, dynamic> wp((double, double) p) => {
          'location': {
            'latLng': {'latitude': p.$1, 'longitude': p.$2},
          },
        };
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'https://routes.googleapis.com/directions/v2:computeRoutes',
        data: {
          'origin': wp(points.first),
          'destination': wp(points.last),
          if (points.length > 2)
            'intermediates': [
              for (final p in points.sublist(1, points.length - 1)) wp(p),
            ],
          'travelMode': 'DRIVE',
        },
        options: Options(
          headers: {
            ..._headers!,
            'X-Goog-FieldMask': 'routes.polyline.encodedPolyline',
          },
        ),
      );
      final routes = (res.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) return null;
      return ((routes.first as Map)['polyline'] as Map?)?['encodedPolyline']
          as String?;
    } on DioException catch (e) {
      debugPrint('Routes failed: ${e.response?.data ?? e.message}');
      return null;
    }
  }

  /// Search-as-you-type suggestions biased to the user's area, UAE only.
  Future<List<PlaceSuggestion>?> autocomplete(
    String input, {
    required double latitude,
    required double longitude,
    required String sessionToken,
    String languageCode = 'en',
  }) async {
    if (input.trim().isEmpty || !await _ensureConfig()) return null;
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        'https://places.googleapis.com/v1/places:autocomplete',
        options: Options(headers: _headers),
        data: {
          'input': input.trim(),
          'sessionToken': sessionToken,
          'languageCode': languageCode,
          'includedRegionCodes': ['ae'],
          'locationBias': {
            'circle': {
              'center': {'latitude': latitude, 'longitude': longitude},
              'radius': 50000.0,
            },
          },
        },
      );
      final list = (res.data?['suggestions'] as List?) ?? const [];
      return [
        for (final s in list)
          if (s is Map<String, dynamic> &&
              s['placePrediction'] is Map<String, dynamic>)
            _suggestion(s['placePrediction'] as Map<String, dynamic>),
      ].whereType<PlaceSuggestion>().toList();
    } on DioException catch (e) {
      debugPrint(
        'Places autocomplete failed: ${e.response?.data ?? e.message}',
      );
      return null;
    }
  }

  static String? _text(Object? node) =>
      node is Map<String, dynamic> ? node['text'] as String? : null;

  PlaceSuggestion? _suggestion(Map<String, dynamic> p) {
    final id = p['placeId'] as String?;
    if (id == null) return null;
    final fmt = p['structuredFormat'];
    final main = fmt is Map<String, dynamic> ? _text(fmt['mainText']) : null;
    final secondary =
        fmt is Map<String, dynamic> ? _text(fmt['secondaryText']) : null;
    final full = _text(p['text']) ?? '';
    return PlaceSuggestion(
      placeId: id,
      title: main ?? full,
      subtitle: secondary ?? (main == null ? '' : full),
    );
  }

  /// Resolves a suggestion to coordinates + formatted address.
  Future<Place?> details(
    String placeId, {
    required String sessionToken,
    String languageCode = 'en',
  }) async {
    if (!await _ensureConfig()) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'https://places.googleapis.com/v1/places/$placeId',
        queryParameters: {
          'sessionToken': sessionToken,
          'languageCode': languageCode,
        },
        options: Options(
          headers: {
            ..._headers!,
            'X-Goog-FieldMask': 'id,displayName,formattedAddress,location',
          },
        ),
      );
      final d = res.data;
      final loc = d?['location'] as Map?;
      final lat = (loc?['latitude'] as num?)?.toDouble();
      final lng = (loc?['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      final name = (d?['displayName'] as Map?)?['text'] as String? ?? '';
      final address = d?['formattedAddress'] as String? ?? name;
      return Place(
        name: name.isEmpty ? address : name,
        address: address,
        latitude: lat,
        longitude: lng,
      );
    } on DioException catch (e) {
      debugPrint('Places details failed: ${e.response?.data ?? e.message}');
      return null;
    }
  }

  /// Driving distance in km along real streets (Google Routes API).
  /// Returns null when the API is unavailable, so callers can fall back.
  Future<double?> drivingDistanceKm(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng, {
    bool twoWheeler = false,
  }) async {
    if (!await _ensureConfig()) return null;
    final key = '${fromLat.toStringAsFixed(5)},${fromLng.toStringAsFixed(5)}'
        '>${toLat.toStringAsFixed(5)},${toLng.toStringAsFixed(5)}:$twoWheeler';
    final cached = _routeCache[key];
    if (cached != null) return cached;
    Map<String, dynamic> waypoint(double lat, double lng) => {
          'location': {
            'latLng': {'latitude': lat, 'longitude': lng},
          },
        };
    Future<double?> request(String mode) async {
      final res = await _dio.post<Map<String, dynamic>>(
        'https://routes.googleapis.com/directions/v2:computeRoutes',
        data: {
          'origin': waypoint(fromLat, fromLng),
          'destination': waypoint(toLat, toLng),
          'travelMode': mode,
        },
        options: Options(
          headers: {
            ..._headers!,
            'X-Goog-FieldMask': 'routes.distanceMeters',
          },
        ),
      );
      final routes = (res.data?['routes'] as List?) ?? const [];
      if (routes.isEmpty) return null;
      final meters =
          ((routes.first as Map)['distanceMeters'] as num?)?.toDouble();
      return meters == null ? null : meters / 1000;
    }

    try {
      double? km;
      if (twoWheeler) {
        // Motorcycle routing is not offered everywhere; fall back to car roads.
        try {
          km = await request('TWO_WHEELER');
        } on DioException {
          km = null;
        }
      }
      km ??= await request('DRIVE');
      if (km != null) _routeCache[key] = km;
      return km;
    } on DioException catch (e) {
      debugPrint('Routes failed: ${e.response?.data ?? e.message}');
      return null;
    }
  }

  final Map<String, double> _routeCache = {};

  /// Street address for a map pin.
  Future<Place?> reverseGeocode(
    double latitude,
    double longitude, {
    String languageCode = 'en',
  }) async {
    if (!await _ensureConfig()) return null;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {
          'latlng': '$latitude,$longitude',
          'language': languageCode,
          'key': _apiKey,
        },
        options: Options(headers: _headers),
      );
      final results = (res.data?['results'] as List?) ?? const [];
      if (res.data?['status'] != 'OK' || results.isEmpty) {
        debugPrint(
          'Geocoding: ${res.data?['status']} ${res.data?['error_message'] ?? ''}',
        );
        return null;
      }
      final first = results.first as Map;
      final address = first['formatted_address'] as String? ?? '';
      final parts = address.split(',');
      return Place(
        name: parts.first.trim(),
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
    } on DioException catch (e) {
      debugPrint('Geocoding failed: ${e.message}');
      return null;
    }
  }
}
