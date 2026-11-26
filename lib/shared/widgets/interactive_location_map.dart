import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';

/// Familiar “drag the map under a fixed pin” picker surface.
///
/// Uses the Figma route-map illustration as the backdrop — no Google Maps
/// API key required. Pan updates coordinates via a cheap translate.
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

  static const double _degPerPx = 0.000085;

  @override
  State<InteractiveLocationMap> createState() => _InteractiveLocationMapState();
}

class _InteractiveLocationMapState extends State<InteractiveLocationMap> {
  late double _lat = widget.latitude;
  late double _lng = widget.longitude;
  late final double _originLat = widget.latitude;
  late final double _originLng = widget.longitude;
  Offset _mapOffset = Offset.zero;

  @override
  void didUpdateWidget(covariant InteractiveLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude) {
      _lat = widget.latitude;
      _lng = widget.longitude;
      _mapOffset = Offset(
        (_originLng - _lng) / InteractiveLocationMap._degPerPx,
        (_lat - _originLat) / InteractiveLocationMap._degPerPx,
      );
    }
  }

  void _panBy(Offset delta) {
    final lat =
        (_lat + delta.dy * InteractiveLocationMap._degPerPx).clamp(24.8, 25.5);
    final lng =
        (_lng - delta.dx * InteractiveLocationMap._degPerPx).clamp(54.8, 55.7);
    _lat = lat;
    _lng = lng;
    setState(() {
      _mapOffset = Offset(
        (_originLng - lng) / InteractiveLocationMap._degPerPx,
        (lat - _originLat) / InteractiveLocationMap._degPerPx,
      );
    });
    widget.onMoved(lat, lng);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => _panBy(d.delta),
      onPanEnd: (_) => widget.onMoveEnd?.call(),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          const ColoredBox(color: Color(0xFFEFF3E4)),
          Transform.translate(
            offset: _mapOffset,
            child: Transform.scale(
              scale: 1.25,
              child: Image.asset(
                AssetPaths.homeRouteMap,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFEFF3E4),
                  child: Center(
                    child: Icon(
                      Icons.map_rounded,
                      size: 64,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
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
      ),
    );
  }
}
