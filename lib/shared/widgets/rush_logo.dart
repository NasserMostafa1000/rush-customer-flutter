import 'package:flutter/material.dart';

import '../../core/constants/asset_paths.dart';
import '../../core/theme/app_colors.dart';

/// Rush brand mark from Figma-matched assets.
class RushLogo extends StatelessWidget {
  const RushLogo({
    super.key,
    this.size = 72,
    this.showWordmark = false,
    this.onDark = false,
  });

  final double size;
  final bool showWordmark;

  /// Use white wordmark variant on green / dark backgrounds.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (showWordmark) {
      return Image.asset(
        onDark ? AssetPaths.logoWhite : AssetPaths.logo,
        height: size * 1.1,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => _FallbackMark(size: size, onDark: onDark),
      );
    }

    return Image.asset(
      AssetPaths.logoMark,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => _FallbackMark(size: size, onDark: onDark),
    );
  }
}

class _FallbackMark extends StatelessWidget {
  const _FallbackMark({required this.size, required this.onDark});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDark ? AppColors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      alignment: Alignment.center,
      child: Text(
        'R',
        style: TextStyle(
          color: onDark ? AppColors.primary : AppColors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.48,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
