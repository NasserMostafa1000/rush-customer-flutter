import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_logo.dart';
import '../../../profile/presentation/providers/language_actions.dart';
import '../../domain/entities/app_user.dart';

part 'auth_controls.dart';

/// Legacy logo + title block (kept for any older screens).
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RushLogo(size: 56),
        const SizedBox(height: 24),
        Text(title, style: context.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style:
              context.textTheme.bodyLarge?.copyWith(color: AppColors.grey600),
        ),
      ],
    );
  }
}

/// Figma auth chrome: beige header · circular back · logo · eyebrow · title.
class AuthScreenHeader extends StatelessWidget {
  const AuthScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  static const headerBg = Color(0xFFF7F7F5);
  static const eyebrow = Color(0xFF6B9608);
  static const headline = Color(0xFF1F1F1F);
  static const muted = Color(0xFF8A8A8A);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      color: headerBg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Material(
                      color: AppColors.white,
                      elevation: 1.5,
                      shadowColor: AppColors.black.withValues(alpha: 0.1),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBack ??
                            () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RoutePaths.welcome);
                              }
                            },
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: AppColors.grey900,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Image.asset(
                      AssetPaths.logoWordmark,
                      height: 36,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.signInEyebrow,
                style: const TextStyle(
                  color: eyebrow,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: headline,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Customer | Store segmented control.
class AccountTypeToggle extends StatelessWidget {
  const AccountTypeToggle({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final UserType type;
  final ValueChanged<UserType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleChip(
              selected: type == UserType.personal,
              icon: Icons.person_outline_rounded,
              label: l10n.accountPersonal,
              onTap: () => onChanged(UserType.personal),
            ),
          ),
          Expanded(
            child: _ToggleChip(
              selected: type == UserType.store,
              icon: Icons.storefront_outlined,
              label: l10n.accountStore,
              onTap: () => onChanged(UserType.store),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.grey200,
          width: 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? AppColors.primaryDeep : AppColors.grey600,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: selected ? AppColors.primaryDeep : AppColors.grey600,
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
