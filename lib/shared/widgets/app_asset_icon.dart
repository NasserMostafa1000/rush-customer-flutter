import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Displays a PNG asset icon with optional tint / circular soft background.
class AppAssetIcon extends StatelessWidget {
  const AppAssetIcon(
    this.asset, {
    super.key,
    this.size = 40,
    this.padded = false,
    this.backgroundColor,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String asset;
  final double size;
  final bool padded;
  final Color? backgroundColor;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(
        fallbackIcon,
        size: size * 0.72,
        color: AppColors.primary,
      ),
    );

    if (!padded && backgroundColor == null) return image;

    return Container(
      width: size + (padded ? 16 : 0),
      height: size + (padded ? 16 : 0),
      padding: padded ? const EdgeInsets.all(8) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: image,
    );
  }
}
