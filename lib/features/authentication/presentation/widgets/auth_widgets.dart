import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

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

/// Figma auth header (node 195:645): #F8FBF6 band, 42px bordered back
/// button, green RUSH mark, eyebrow 11 · title 24 · subtitle 13.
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

  static const headerBg = Color(0xFFF8FBF6);
  static const eyebrow = Color(0xFF245501);
  static const headline = Color(0xFF171717);
  static const muted = Color(0xFF737373);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      color: headerBg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FigmaBackButton(onTap: onBack),
                    const RushMark(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.signInEyebrow,
                style: const TextStyle(
                  color: eyebrow,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  color: headline,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma back button: 42px white circle, #E5E7E2 border, 20px arrow.
class FigmaBackButton extends StatelessWidget {
  const FigmaBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: Color(0xFFE5E7E2))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ??
            () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(RoutePaths.welcome);
              }
            },
        child: SizedBox(
          width: 42,
          height: 42,
          child: Center(
            child: Transform.flip(
              flipX: rtl,
              child: SvgPicture.asset(
                'assets/figma/arrow_left.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma RUSH mark (node 456:810): the green "R" of the logo, 49 × 28.
class RushMark extends StatelessWidget {
  const RushMark({super.key, this.width = 49, this.height = 28});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          child: Image.asset(
            'assets/figma/rush_mark.png',
            height: height,
            width: width * 2.3143,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

/// Customer | Store toggle (Figma 195:657): 56px pill, selected half is
/// #F2F8E9 with a #6B9608 border, 24px icons, 16 medium labels.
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
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(54),
        border: Border.all(color: const Color(0xFFD7D7D7)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleChip(
              selected: type == UserType.personal,
              icon: 'assets/figma/person.svg',
              label: l10n.accountPersonal,
              onTap: () => onChanged(UserType.personal),
            ),
          ),
          Expanded(
            child: _ToggleChip(
              selected: type == UserType.store,
              icon: 'assets/figma/store.svg',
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
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.black : const Color(0xFF696969);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: selected
            ? BoxDecoration(
                color: const Color(0xFFF2F8E9),
                borderRadius: BorderRadius.circular(182),
                border: Border.all(color: AppColors.primary),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFE5E7E2),
                    offset: Offset(2, 0),
                    blurRadius: 8.5,
                  ),
                ],
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              icon,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
