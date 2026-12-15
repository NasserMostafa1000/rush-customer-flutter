import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import '../../core/theme/app_colors.dart';

/// Drag-the-map picker with a fixed center pin on Google Maps.
class InteractiveLocationMap extends StatefulWidget {
  const InteractiveLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onMoved,
    this.onMoveEnd,
    this.embedded = false,
    this.bottomInset = 0,
  });

  final double latitude;
  final double longitude;
  final void Function(double latitude, double longitude) onMoved;
  final VoidCallback? onMoveEnd;

  /// Inside a scrolling page: the map keeps its own drag gestures.
  final bool embedded;

  /// Height of a sheet covering the bottom of the map. The camera target and
  /// the pin both sit in the middle of the part that is still visible, so the
  /// pin always marks the exact point that will be saved.
  final double bottomInset;

  @override
  State<InteractiveLocationMap> createState() => _InteractiveLocationMapState();
}

class _InteractiveLocationMapState extends State<InteractiveLocationMap> {
  final Completer<gmaps.GoogleMapController> _controller =
      Completer<gmaps.GoogleMapController>();

  /// True only while the camera is moving because the user touched the map.
  /// Moves made by code (search result, my-location) must never be reported
  /// back, or a mid-animation point overwrites the chosen address.
  bool _userGesture = false;

  @override
  void didUpdateWidget(covariant InteractiveLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moved = oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude;
    if (!moved || !_controller.isCompleted) return;
    _userGesture = false;
    _controller.future.then((controller) async {
      await controller.animateCamera(
        gmaps.CameraUpdate.newLatLng(
          gmaps.LatLng(widget.latitude, widget.longitude),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Listener(
          onPointerDown: (_) => _userGesture = true,
          child: gmaps.GoogleMap(
            initialCameraPosition: gmaps.CameraPosition(
              target: gmaps.LatLng(widget.latitude, widget.longitude),
              zoom: 15.2,
            ),
            onMapCreated: (controller) {
              if (!_controller.isCompleted) {
                _controller.complete(controller);
              }
            },
            onCameraMove: (position) {
              if (!_userGesture) return;
              widget.onMoved(
                position.target.latitude,
                position.target.longitude,
              );
            },
            onCameraIdle: () {
              if (!_userGesture) return;
              _userGesture = false;
              widget.onMoveEnd?.call();
            },
            gestureRecognizers: widget.embedded
                ? <Factory<OneSequenceGestureRecognizer>>{
                    const Factory<OneSequenceGestureRecognizer>(
                      EagerGestureRecognizer.new,
                    ),
                  }
                : const <Factory<OneSequenceGestureRecognizer>>{},
            // Blue dot shows where the user really is while picking a pin.
            padding: EdgeInsets.only(bottom: widget.bottomInset),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: widget.bottomInset,
          child: const IgnorePointer(
            child: Center(
              child: Padding(
                // Lifts the 48px icon so its tip (not its middle) is on the
                // camera target.
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 48,
                  color: AppColors.primary,
                  shadows: [
                    Shadow(
                      color: Color(0x44000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
