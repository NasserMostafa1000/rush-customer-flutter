import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';

/// Figma backdrop of the order screens: faint green UAE skyline standing on
/// soft green waves at the bottom of the page. Sits behind the content.
class SkylineBackdrop extends StatelessWidget {
  const SkylineBackdrop({super.key, required this.child});

  final Widget child;

  static const _green = Color(0xFF8DBF3A);

  // Black silhouette on a light background → green, background transparent.
  static const _tint = ColorFilter.matrix(<double>[
    0, 0, 0, 0, 0x8D, //
    0, 0, 0, 0, 0xBF, //
    0, 0, 0, 0, 0x3A, //
    -0.33, -0.33, -0.33, 0, 255, //
  ]);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final waveHeight = size.height * 0.11;
    return Stack(
      children: [
        // Light green wash from the top, as in Figma.
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF1F7E6), Color(0xFFFAFBF7)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: waveHeight * 0.55,
          child: Opacity(
            opacity: 0.16,
            child: ColorFiltered(
              colorFilter: _tint,
              child: Image.asset(
                AssetPaths.uaeSkyline,
                width: size.width,
                height: size.height * 0.16,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: waveHeight,
          child: const CustomPaint(painter: _WavesPainter()),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Three soft overlapping green waves, lightest at the back.
class _WavesPainter extends CustomPainter {
  const _WavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void wave(double top, List<double> ys, Color color) {
      // ys: wave crest heights (0..1 of h) across the width.
      final path = Path()..moveTo(0, h * ys.first + top);
      final step = w / (ys.length - 1);
      for (var i = 1; i < ys.length; i++) {
        final x0 = step * (i - 1);
        final x1 = step * i;
        final y0 = h * ys[i - 1] + top;
        final y1 = h * ys[i] + top;
        path.cubicTo(x0 + step / 2, y0, x1 - step / 2, y1, x1, y1);
      }
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    wave(
      0,
      [0.30, 0.05, 0.35, 0.10, 0.30],
      SkylineBackdrop._green.withValues(alpha: 0.10),
    );
    wave(
      0,
      [0.55, 0.30, 0.50, 0.25, 0.45],
      SkylineBackdrop._green.withValues(alpha: 0.14),
    );
    wave(
      0,
      [0.75, 0.60, 0.80, 0.55, 0.70],
      SkylineBackdrop._green.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
