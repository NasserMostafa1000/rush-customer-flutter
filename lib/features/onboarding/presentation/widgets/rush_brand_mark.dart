import 'package:flutter/material.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// Compact horizontal RUSH wordmark used on intro screens.
class RushBrandMark extends StatelessWidget {
  const RushBrandMark({super.key, this.height = 40});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AssetPaths.logoWordmark,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'R',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                fontSize: height * 0.72,
              ),
            ),
            TextSpan(
              text: 'USH',
              style: TextStyle(
                color: AppColors.grey900,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                fontSize: height * 0.72,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared app bar for onboarding: circular back · centered logo · Skip.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.onBack,
    required this.onSkip,
    required this.skipLabel,
  });

  final VoidCallback onBack;
  final VoidCallback onSkip;
  final String skipLabel;

  static const _skipGreen = Color(0xFF3F5A05);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Material(
              color: AppColors.white,
              elevation: 2,
              shadowColor: AppColors.black.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: AppColors.grey900,
                  ),
                ),
              ),
            ),
            const Expanded(child: Center(child: RushBrandMark(height: 36))),
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: _skipGreen,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(
                skipLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
