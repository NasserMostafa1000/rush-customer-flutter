import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Green curved route used between Pick up / Drop off.
class PickupRouteArt extends StatelessWidget {
  const PickupRouteArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      painter: _RoutePainter(showDots: true),
      child: SizedBox(width: double.infinity, height: 120),
    );
  }
}

/// Tracking visual: ETA card + live route toward the door.
class TrackingRouteArt extends StatelessWidget {
  const TrackingRouteArt({
    super.key,
    required this.etaLabel,
    required this.liveLabel,
    required this.closerLabel,
  });

  final String etaLabel;
  final String liveLabel;
  final String closerLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.grey200),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(
                etaLabel,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 8, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      liveLabel,
                      style: const TextStyle(
                        color: AppColors.grey600,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 88,
          width: double.infinity,
          child: CustomPaint(
            painter: const _RoutePainter(showDots: true, endPin: true),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                closerLabel,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({this.showDots = false, this.endPin = false});

  final bool showDots;
  final bool endPin;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(8, size.height * 0.2)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.05,
        size.width * 0.4,
        size.height * 0.95,
        size.width * 0.62,
        size.height * 0.55,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.28,
        size.width * 0.88,
        size.height * 0.35,
        size.width - 12,
        size.height * 0.42,
      );

    final stroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, stroke);

    if (showDots) {
      final metric = path.computeMetrics().first;
      const dash = 10.0;
      var distance = 0.0;
      while (distance < metric.length) {
        final extract = metric.extractPath(distance, distance + 4);
        canvas.drawPath(
          extract,
          Paint()
            ..color = AppColors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
        distance += dash;
      }

      canvas.drawCircle(
        const Offset(8, 0).translate(0, size.height * 0.2),
        5,
        Paint()..color = AppColors.primary,
      );
    }

    if (endPin) {
      final pin = Offset(size.width - 14, size.height * 0.42);
      canvas.drawCircle(pin, 9, Paint()..color = AppColors.primary);
      canvas.drawCircle(pin, 4, Paint()..color = AppColors.white);
    } else {
      final tip = Offset(size.width - 12, size.height * 0.42);
      final arrow = Path()
        ..moveTo(tip.dx - 10, tip.dy - 7)
        ..lineTo(tip.dx + 2, tip.dy)
        ..lineTo(tip.dx - 10, tip.dy + 7)
        ..close();
      canvas.drawPath(arrow, Paint()..color = AppColors.primary);
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.showDots != showDots || oldDelegate.endPin != endPin;
}
