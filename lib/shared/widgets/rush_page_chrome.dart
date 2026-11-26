import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';

/// Shared Figma chrome used across Profile / Support / Info screens.
class RushPageChrome extends StatelessWidget {
  const RushPageChrome({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.showSupport = true,
    this.showNotifications = true,
    this.unread = 0,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showSupport;
  final bool showNotifications;
  final int unread;
  final Widget? trailing;

  static const bg = Color(0xFFF7F7F5);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _RoundIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: onBack ?? () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(RoutePaths.home);
                }
              },
            ),
            const Spacer(),
            if (trailing != null) trailing!,
            if (showSupport) ...[
              _RoundIcon(
                icon: Icons.headset_mic_outlined,
                onTap: () => context.push(RoutePaths.support),
              ),
              const SizedBox(width: 10),
            ],
            if (showNotifications)
              _RoundIcon(
                icon: Icons.notifications_none_rounded,
                showDot: unread > 0,
                onTap: () => context.push(RoutePaths.notifications),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.grey900,
            height: 1.1,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.grey500,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.grey200)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey900),
              if (showDot)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(width: 7, height: 7),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
