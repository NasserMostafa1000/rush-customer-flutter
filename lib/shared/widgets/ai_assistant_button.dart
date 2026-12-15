import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';

/// Round "AI" button next to support / notifications: opens the assistant.
class AiAssistantButton extends StatelessWidget {
  const AiAssistantButton({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push(RoutePaths.assistant),
        child: SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: Text(
              'AI',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
