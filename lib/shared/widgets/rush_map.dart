import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import 'map_marker_icons.dart';

export 'map_marker_icons.dart' show MapMarkerKind;

/// Google Maps (requires the Maps API key in the Android/iOS native config).
class RushMap extends StatefulWidget {
  /// Golden tests cannot host the native map view; they set this to draw a
  /// plain placeholder instead.
  @visibleForTesting
  static bool placeholderForTests = false;

  const RushMap({
    super.key,
    required this.center,
    this.markers = const [],
    this.route = const [],
    this.height = 180,
    this.zoom = 13.5,
    this.onRecenter,
    this.heading,
    this.badge,
    this.interactive = true,
  });

  final LatLng center;
  final List<RushMapMarker> markers;
  final List<LatLng> route;
  final double height;
  final double zoom;
  final VoidCallback? onRecenter;

  /// Live heading of the vehicle in degrees (phone compass); when null the
  /// heading follows the direction of travel.
  final double? heading;
  final String? badge;

  /// When false, gestures are disabled so parent InkWell/GestureDetector can open pickers.
  final bool interactive;

  @override
  State<RushMap> createState() => _RushMapState();
}

class _RushMapState extends State<RushMap> with SingleTickerProviderStateMixin {
  // Vehicle glides between GPS updates instead of jumping.
  late final AnimationController _glide = AnimationController(
    vsync: this,
    // About one GPS interval, linear: the car keeps moving instead of
    // stopping and starting at every update.
    duration: const Duration(milliseconds: 1000),
  )..addListener(() => setState(() {}));
  LatLng? _vehicleFrom;
  LatLng? _vehicleTo;
  // Heading in degrees from north, turned smoothly with the glide.
  double _bearingFrom = 0;
  double _bearingTo = 0;
  Timer? _waveTimer;

  // Camera follows the vehicle until the user drags the map.
  bool _follow = true;

  void _stopFollowing() {
    if (_follow) setState(() => _follow = false);
  }

  void _resumeFollowing() {
    setState(() => _follow = true);
    if (_follow) _moveTo(widget.center);
  }

  int _frame = 0;

  RushMapMarker? get _vehicle {
    for (final m in widget.markers) {
      if (m.kind == MapMarkerKind.car || m.kind == MapMarkerKind.motorcycle) {
        return m;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _vehicleTo = _vehicle?.point;
    _loadIcons();
  }

  Future<void> _loadIcons() async {
    final kinds = {for (final m in widget.markers) m.kind};
    for (final m in widget.markers) {
      await MapMarkerIcons.load(m.kind, m.label);
    }
    if (!mounted) return;
    setState(() {});
    // Recipient bobs and the vehicle halo pulses.
    final waving = kinds.any(
      (k) => k == MapMarkerKind.person || MapMarkerIcons.isVehicle(k),
    );
    if (waving && _waveTimer == null) {
      _waveTimer = Timer.periodic(const Duration(milliseconds: 650), (_) {
        if (mounted) setState(() => _frame++);
      });
    }
  }

  @override
  void dispose() {
    _waveTimer?.cancel();
    _glide.dispose();
    super.dispose();
  }

  LatLng _vehicleNow(LatLng target) {
    final from = _vehicleFrom;
    if (from == null || !_glide.isAnimating) return target;
    final t = _glide.value;
    return LatLng(
      from.latitude + (target.latitude - from.latitude) * t,
      from.longitude + (target.longitude - from.longitude) * t,
    );
  }

  double _bearingNow() {
    if (!_glide.isAnimating) return _bearingTo;
    var diff = _bearingTo - _bearingFrom;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    // Turns in the first quarter of the glide, like Google Maps.
    final t = math.min(1.0, _glide.value * 4);
    return (_bearingFrom + diff * t) % 360;
  }

  static double _bearing(LatLng a, LatLng b) {
    final lat1 = a.latitude * math.pi / 180;
    final lat2 = b.latitude * math.pi / 180;
    final dLng = (b.longitude - a.longitude) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  gmaps.BitmapDescriptor _iconFor(RushMapMarker m) =>
      MapMarkerIcons.cached(m.kind, _frame, m.label) ??
      gmaps.BitmapDescriptor.defaultMarkerWithHue(_hueFor(m));

  final Completer<gmaps.GoogleMapController> _controller =
      Completer<gmaps.GoogleMapController>();

  gmaps.LatLng _toGoogle(LatLng point) =>
      gmaps.LatLng(point.latitude, point.longitude);

  @override
  void didUpdateWidget(covariant RushMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _vehicle?.point;
    if (next != null && _vehicleTo != null && next != _vehicleTo) {
      _vehicleFrom = _vehicleNow(_vehicleTo!);
      // Turn only on real movement (~3 m), not GPS jitter.
      final moved = (next.latitude - _vehicleFrom!.latitude).abs() +
          (next.longitude - _vehicleFrom!.longitude).abs();
      _bearingFrom = _bearingNow();
      if (moved > 0.00003) _bearingTo = _bearing(_vehicleFrom!, next);
      _glide.forward(from: 0);
    }
    _vehicleTo = next;
    _loadIcons();
    if (oldWidget.center == widget.center) return;
    _moveTo(widget.center);
  }

  Future<void> _moveTo(LatLng point) async {
    if (!_controller.isCompleted) return;
    final controller = await _controller.future;
    await controller.animateCamera(
      gmaps.CameraUpdate.newLatLng(_toGoogle(point)),
    );
  }

  double _hueFor(RushMapMarker marker) {
    // The driver must stand out from the pickup and drop-off pins.
    if (marker.icon == Icons.navigation_rounded) {
      return gmaps.BitmapDescriptor.hueAzure;
    }
    final color = marker.color;
    if (color == AppColors.primaryDark) {
      return gmaps.BitmapDescriptor.hueGreen;
    }
    if (color == AppColors.primaryLight) {
      return gmaps.BitmapDescriptor.hueYellow;
    }
    return gmaps.BitmapDescriptor.hueGreen;
  }

  @override
  Widget build(BuildContext context) {
    if (RushMap.placeholderForTests) {
      return SizedBox(
        height: widget.height,
        child: const ColoredBox(color: Color(0xFFE8EFE0)),
      );
    }
    final interactive = widget.interactive;
    final map = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            Listener(
              onPointerDown: (_) => _stopFollowing(),
              child: gmaps.GoogleMap(
                initialCameraPosition: gmaps.CameraPosition(
                  target: _toGoogle(widget.center),
                  zoom: widget.zoom,
                ),
                onMapCreated: (controller) {
                  if (!_controller.isCompleted) {
                    _controller.complete(controller);
                  }
                },
                markers: {
                  for (var i = 0; i < widget.markers.length; i++)
                    gmaps.Marker(
                      markerId: gmaps.MarkerId('marker_$i'),
                      position: _toGoogle(
                        identical(widget.markers[i], _vehicle)
                            ? _vehicleNow(widget.markers[i].point)
                            : widget.markers[i].point,
                      ),
                      icon: _iconFor(widget.markers[i]),
                      anchor:
                          MapMarkerIcons.isVehicle(widget.markers[i].kind) ||
                                  widget.markers[i].kind ==
                                      MapMarkerKind.routeRider
                              ? const Offset(0.5, 0.5)
                              : const Offset(0.5, 1),
                      zIndexInt: identical(widget.markers[i], _vehicle) ? 2 : 1,
                      // Vehicle points where it is heading (arrow on the icon).
                      rotation: identical(widget.markers[i], _vehicle)
                          ? (widget.heading ?? _bearingNow())
                          : 0,
                      flat: identical(widget.markers[i], _vehicle),
                      onTap: widget.markers[i].onTap,
                    ),
                },
                polylines: widget.route.length >= 2
                    ? {
                        gmaps.Polyline(
                          polylineId: const gmaps.PolylineId('route'),
                          points: widget.route.map(_toGoogle).toList(),
                          color: MapMarkerIcons.routeLineColor,
                          width: 5,
                        ),
                      }
                    : <gmaps.Polyline>{},
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                liteModeEnabled: !interactive,
                // Inside scrolling pages the map must win the drag, or it feels frozen.
                gestureRecognizers: interactive
                    ? <Factory<OneSequenceGestureRecognizer>>{
                        const Factory<OneSequenceGestureRecognizer>(
                          EagerGestureRecognizer.new,
                        ),
                      }
                    : const <Factory<OneSequenceGestureRecognizer>>{},
                scrollGesturesEnabled: interactive,
                zoomGesturesEnabled: interactive,
                tiltGesturesEnabled: interactive,
                rotateGesturesEnabled: interactive,
              ),
            ),
            if (!_follow)
              Positioned(
                left: 10,
                bottom: 10,
                child: Material(
                  color: AppColors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: IconButton(
                    onPressed: _resumeFollowing,
                    icon: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            if (widget.badge != null)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.badge!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (interactive && widget.onRecenter != null)
              Positioned(
                right: 10,
                bottom: 10,
                child: Material(
                  color: AppColors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onRecenter,
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.my_location_rounded,
                        size: 18,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (interactive) return map;
    return IgnorePointer(child: map);
  }
}

class RushMapMarker {
  const RushMapMarker({
    required this.point,
    required this.icon,
    this.color = AppColors.primary,
    this.kind = MapMarkerKind.pin,
    this.onTap,
    this.label = '',
  });

  /// Text in the Figma pin bubble (route pickup / drop-off only).
  final String label;

  /// Drawn icon (store, waving person, car, motorcycle) or a plain pin.
  final MapMarkerKind kind;
  final VoidCallback? onTap;

  final LatLng point;
  final IconData icon;
  final Color color;
}
