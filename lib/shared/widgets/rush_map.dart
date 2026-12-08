import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';

/// Google Maps (requires the Maps API key in the Android/iOS native config).
class RushMap extends StatefulWidget {
  const RushMap({
    super.key,
    required this.center,
    this.markers = const [],
    this.route = const [],
    this.height = 180,
    this.zoom = 13.5,
    this.onRecenter,
    this.badge,
    this.interactive = true,
  });

  final LatLng center;
  final List<RushMapMarker> markers;
  final List<LatLng> route;
  final double height;
  final double zoom;
  final VoidCallback? onRecenter;
  final String? badge;

  /// When false, gestures are disabled so parent InkWell/GestureDetector can open pickers.
  final bool interactive;

  @override
  State<RushMap> createState() => _RushMapState();
}

class _RushMapState extends State<RushMap> {
  final Completer<gmaps.GoogleMapController> _controller =
      Completer<gmaps.GoogleMapController>();

  gmaps.LatLng _toGoogle(LatLng point) =>
      gmaps.LatLng(point.latitude, point.longitude);

  @override
  void didUpdateWidget(covariant RushMap oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    final interactive = widget.interactive;
    final map = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            gmaps.GoogleMap(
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
                    position: _toGoogle(widget.markers[i].point),
                    icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
                      _hueFor(widget.markers[i]),
                    ),
                  ),
              },
              polylines: widget.route.length >= 2
                  ? {
                      gmaps.Polyline(
                        polylineId: const gmaps.PolylineId('route'),
                        points: widget.route.map(_toGoogle).toList(),
                        color: AppColors.primary,
                        width: 5,
                      ),
                    }
                  : <gmaps.Polyline>{},
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
              liteModeEnabled: !interactive,
              scrollGesturesEnabled: interactive,
              zoomGesturesEnabled: interactive,
              tiltGesturesEnabled: interactive,
              rotateGesturesEnabled: interactive,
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
  });

  final LatLng point;
  final IconData icon;
  final Color color;
}
