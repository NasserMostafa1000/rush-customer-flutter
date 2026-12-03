import 'package:flutter/material.dart';

/// Vector splash wordmark — typography only (no road-R emblem).
class RushSplashMark extends StatelessWidget {
  const RushSplashMark({super.key, this.width = 300});

  final double width;

  static const Color green = Color(0xFF6B9608);
  static const Color charcoal = Color(0xFF3F4A1C);

  @override
  Widget build(BuildContext context) {
    final height = width * (438 / 1953);
    final rushSize = height * 0.72;
    final tagSize = height * 0.16;

    return Semantics(
      label: 'Rush Delivery Services',
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'R',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      fontSize: rushSize,
                      height: 0.9,
                      letterSpacing: -1.5,
                    ),
                  ),
                  TextSpan(
                    text: 'USH',
                    style: TextStyle(
                      color: charcoal,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      fontSize: rushSize,
                      height: 0.9,
                      letterSpacing: -1.5,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
            ),
            SizedBox(height: height * 0.08),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: Size(height * 0.32, tagSize * 0.55),
                    painter: const _WingPainter(flip: false),
                  ),
                  SizedBox(width: height * 0.06),
                  Text(
                    'DELIVERY SERVICES',
                    style: TextStyle(
                      color: charcoal,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                      fontSize: tagSize,
                      letterSpacing: 1.2,
                      height: 1,
                    ),
                  ),
                  SizedBox(width: height * 0.06),
                  CustomPaint(
                    size: Size(height * 0.32, tagSize * 0.55),
                    painter: const _WingPainter(flip: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WingPainter extends CustomPainter {
  const _WingPainter({required this.flip});

  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = RushSplashMark.green;
    final path = Path();
    if (!flip) {
      path
        ..moveTo(0, size.height * 0.5)
        ..lineTo(size.width * 0.82, size.height * 0.08)
        ..lineTo(size.width, size.height * 0.5)
        ..lineTo(size.width * 0.82, size.height * 0.92)
        ..close();
    } else {
      path
        ..moveTo(size.width, size.height * 0.5)
        ..lineTo(size.width * 0.18, size.height * 0.08)
        ..lineTo(0, size.height * 0.5)
        ..lineTo(size.width * 0.18, size.height * 0.92)
        ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WingPainter oldDelegate) =>
      oldDelegate.flip != flip;
}
