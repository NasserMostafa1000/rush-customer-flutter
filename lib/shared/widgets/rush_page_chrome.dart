import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';
import 'ai_assistant_button.dart';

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
              onTap: onBack ??
                  () {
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
              const AiAssistantButton(),
              const SizedBox(width: 8),
              _RoundIcon(
                icon: Icons.headset_mic_outlined,
                onTap: () => context.push(RoutePaths.support),
              ),
              const SizedBox(width: 10),
            ],
            if (showNotifications)
              _RoundIcon(
                icon: Icons.notifications_none_rounded,
                badgeCount: unread,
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
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final label = badgeCount > 99 ? '99+' : '$badgeCount';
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
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey900),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
