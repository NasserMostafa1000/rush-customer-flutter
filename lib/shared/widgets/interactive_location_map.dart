import 'dart:async';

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
  });

  final double latitude;
  final double longitude;
  final void Function(double latitude, double longitude) onMoved;
  final VoidCallback? onMoveEnd;

  @override
  State<InteractiveLocationMap> createState() => _InteractiveLocationMapState();
}

class _InteractiveLocationMapState extends State<InteractiveLocationMap> {
  final Completer<gmaps.GoogleMapController> _controller =
      Completer<gmaps.GoogleMapController>();
  bool _programmaticMove = false;

  @override
  void didUpdateWidget(covariant InteractiveLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moved = oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude;
    if (!moved || !_controller.isCompleted) return;
    _programmaticMove = true;
    _controller.future.then((controller) async {
      await controller.animateCamera(
        gmaps.CameraUpdate.newLatLng(
          gmaps.LatLng(widget.latitude, widget.longitude),
        ),
      );
      _programmaticMove = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        gmaps.GoogleMap(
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
            if (_programmaticMove) return;
            widget.onMoved(
              position.target.latitude,
              position.target.longitude,
            );
          },
          onCameraIdle: () {
            if (_programmaticMove) return;
            widget.onMoveEnd?.call();
          },
          // Blue dot shows where the user really is while picking a pin.
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
        ),
        const IgnorePointer(
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 36),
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
      ],
    );
  }
}
