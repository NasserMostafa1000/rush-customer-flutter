import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum RushButtonVariant { filled, outlined, soft }

/// Brand CTA button used across the app.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.variant = RushButtonVariant.filled,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final RushButtonVariant variant;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final onTap = enabled ? onPressed : null;

    final Widget content = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: variant == RushButtonVariant.filled
                  ? AppColors.white
                  : AppColors.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          );

    switch (variant) {
      case RushButtonVariant.filled:
        return ElevatedButton(
          onPressed: onTap,
          style: color == null
              ? null
              : ElevatedButton.styleFrom(backgroundColor: color),
          child: content,
        );
      case RushButtonVariant.outlined:
        return OutlinedButton(onPressed: onTap, child: content);
      case RushButtonVariant.soft:
        return ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primarySoft,
            foregroundColor: AppColors.primaryDeep,
            disabledBackgroundColor: AppColors.grey100,
            disabledForegroundColor: AppColors.grey400,
          ),
          child: content,
        );
    }
  }
}
