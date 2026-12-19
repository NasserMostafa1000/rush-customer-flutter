import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/app_colors.dart';
import '../services/road_route.dart';
import 'rush_map.dart';

/// A lat/lng pair used by [MapCanvas] without pulling in a map SDK at call sites.
class MapPoint {
  const MapPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// Real Google Map surface used in checkout / address flows.
class MapCanvas extends ConsumerWidget {
  const MapCanvas({
    super.key,
    this.pickup,
    this.dropoff,
    this.rider,
    this.height = 220,
    this.radius = 20,
    this.routeProgress,
    this.simplified = false,
    this.interactive = false,
  });

  final MapPoint? pickup;
  final MapPoint? dropoff;
  final MapPoint? rider;
  final double height;
  final double radius;

  /// Kept for API compatibility with older painted canvas.
  final double? routeProgress;

  /// Kept for API compatibility with older painted canvas.
  final bool simplified;

  /// Preview maps default to non-interactive so parent taps open the location picker.
  final bool interactive;

  LatLng _toLatLng(MapPoint p) => LatLng(p.latitude, p.longitude);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = <MapPoint>[
      if (pickup != null) pickup!,
      if (dropoff != null) dropoff!,
      if (rider != null) rider!,
    ];
    final center = points.isNotEmpty
        ? _toLatLng(points.first)
        : const LatLng(25.0772, 55.1396); // Dubai Marina fallback

    final route = <LatLng>[
      if (pickup != null) _toLatLng(pickup!),
      if (rider != null) _toLatLng(rider!),
      if (dropoff != null) _toLatLng(dropoff!),
    ];
    final line = route.length >= 2 ? roadLine(ref, route) : const <LatLng>[];
    // Figma: the rider sits on the line halfway between the two pins.
    final riderPoint = rider != null
        ? _toLatLng(rider!)
        : (line.length >= 2 ? line[line.length ~/ 2] : null);
    final l10n = context.l10n;

    final markers = <RushMapMarker>[
      if (pickup != null)
        RushMapMarker(
          point: _toLatLng(pickup!),
          icon: Icons.place_rounded,
          kind: MapMarkerKind.routePickup,
          label: l10n.mapPickup,
        ),
      if (dropoff != null)
        RushMapMarker(
          point: _toLatLng(dropoff!),
          icon: Icons.place_rounded,
          kind: MapMarkerKind.routeDropoff,
          label: l10n.mapDropoff,
        ),
      if (riderPoint != null)
        RushMapMarker(
          point: riderPoint,
          icon: Icons.delivery_dining_rounded,
          kind: MapMarkerKind.routeRider,
        ),
    ];

    final map = RushMap(
      center: center,
      markers: markers,
      route: line,
      height: height.isFinite ? height : 220,
      zoom: simplified ? 14.2 : 13.5,
      interactive: interactive,
    );

    if (radius <= 0) return map;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: map,
    );
  }
}
