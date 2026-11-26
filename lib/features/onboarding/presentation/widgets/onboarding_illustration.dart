import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Circular framed illustration for an onboarding slide (PNG asset).
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.asset,
    this.fallbackIcon = Icons.inventory_2_rounded,
  });

  final String asset;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          FractionallySizedBox(
            widthFactor: 0.92,
            heightFactor: 0.92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          ),
          FractionallySizedBox(
            widthFactor: 0.78,
            heightFactor: 0.78,
            child: ClipOval(
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.brandGradient,
                  ),
                  child: Icon(fallbackIcon, size: 64, color: AppColors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
