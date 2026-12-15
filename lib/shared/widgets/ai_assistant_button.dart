import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/route_paths.dart';
import '../../core/theme/app_colors.dart';

/// Round "AI" button next to support / notifications: opens the assistant.
/// Hidden for now: flip [enabled] to bring it back everywhere.
class AiAssistantButton extends StatelessWidget {
  const AiAssistantButton({super.key, this.size = 42});

  static const bool enabled = false;

  final double size;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: _button(context),
    );
  }

  Widget _button(BuildContext context) {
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
