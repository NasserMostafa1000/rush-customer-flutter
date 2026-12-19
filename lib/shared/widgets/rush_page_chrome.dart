import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';
import 'figma_icons.dart';

/// Shared Figma chrome used across Profile / Support / Info screens:
/// 40px round back + support + bell, 24 w600 title, 13 #737373 subtitle.
class RushPageChrome extends StatelessWidget {
  const RushPageChrome({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.showSupport = true,
    this.showNotifications = true,
    this.unread,
    this.trailing,
    this.overline,
  });

  /// Small green line above the title (e.g. the order number).
  final String? overline;

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showSupport;
  final bool showNotifications;
  final int? unread;
  final Widget? trailing;

  static const bg = Color(0xFFF8FBF6);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              FigmaRoundIcon(
                asset: FigmaIcons.arrowLeft,
                flipInRtl: true,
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
              FigmaHeaderActions(
                unread: unread,
                showSupport: showSupport,
                showNotifications: showNotifications,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (overline != null) ...[
          Text(
            overline!,
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: Color(0xFF245501),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
            height: 1.4,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF737373),
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}
