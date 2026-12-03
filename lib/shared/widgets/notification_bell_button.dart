import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';

/// Circular notifications bell with a red unread count badge.
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.unread,
    this.onTap,
    this.size = 40,
  });

  final int unread;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final label = unread > 99 ? '99+' : '$unread';

    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.grey200)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => context.push(RoutePaths.notifications),
        child: SizedBox(
          width: size + 4,
          height: size + 4,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: AppColors.grey900,
                ),
              ),
              if (unread > 0)
                PositionedDirectional(
                  top: -2,
                  end: -2,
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
