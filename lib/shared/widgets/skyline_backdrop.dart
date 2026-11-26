import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';

/// Soft green wave + city skyline backdrop used on splash / onboarding / auth
/// screens (mirrors the Figma welcome screens).
class SkylineBackdrop extends StatelessWidget {
  const SkylineBackdrop({super.key, required this.child, this.skylineHeight});

  final Widget child;
  final double? skylineHeight;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final height = skylineHeight ?? 260;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.darkBackground, Color(0xFF1B2412)],
              )
            : AppColors.backdropGradient,
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height,
            child: IgnorePointer(
              child: Opacity(
                opacity: isDark ? 0.45 : 0.85,
                child: Image.asset(
                  AssetPaths.splashSkyline,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  color: isDark ? AppColors.primaryLight : null,
                  colorBlendMode: isDark ? BlendMode.srcATop : null,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
