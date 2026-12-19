import 'package:flutter/material.dart';

/// Figma flow background (Frame 94/95): soft green wash with the Dubai
/// skyline and waves at the bottom, exported from the design as one image.
class SkylineBackdrop extends StatelessWidget {
  const SkylineBackdrop({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// When false the child is shown on a plain background.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/figma/services_bg.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
