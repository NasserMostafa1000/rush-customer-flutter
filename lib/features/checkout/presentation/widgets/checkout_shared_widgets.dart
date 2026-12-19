import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';

part 'checkout_offers_card.dart';
part 'checkout_tip_card.dart';

/// Reusable green pill CTA used across Figma checkout steps.
class CheckoutContinueButton extends StatelessWidget {
  const CheckoutContinueButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Material(
      color: enabled ? AppColors.primary : AppColors.grey300,
      borderRadius: BorderRadius.circular(65),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(65),
        child: SizedBox(
          height: 56,
          width: double.infinity,
          child: loading
              ? const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.white,
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 20,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Bottom safe-area bar wrapping either Figma CTA or [PrimaryButton].
class CheckoutBottomBar extends StatelessWidget {
  const CheckoutBottomBar({
    super.key,
    required this.label,
    required this.onNext,
    this.loading = false,
    this.useFigmaStyle = false,
  });

  final String label;
  final VoidCallback? onNext;
  final bool loading;
  final bool useFigmaStyle;

  @override
  Widget build(BuildContext context) {
    // Figma: the button floats over the skyline backdrop, no white strip.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: CheckoutContinueButton(
          label: label,
          loading: loading,
          onPressed: onNext,
        ),
      ),
    );
  }
}

/// Round white icon button (back / support / notifications).
class CheckoutRoundIconButton extends StatelessWidget {
  const CheckoutRoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  /// Figma 40px circle, #E5E7E2 border; Material icons map to the Figma
  /// SVGs (back arrow, headset, bell).
  @override
  Widget build(BuildContext context) {
    final String? svg = switch (icon) {
      Icons.arrow_back_ios_new_rounded ||
      Icons.arrow_back_rounded ||
      Icons.arrow_back =>
        FigmaIcons.arrowLeft,
      Icons.headset_mic_outlined ||
      Icons.support_agent_rounded =>
        FigmaIcons.support,
      Icons.notifications_none_rounded ||
      Icons.notifications_outlined =>
        badge ? FigmaIcons.bellBadged : FigmaIcons.bell,
      _ => null,
    };
    if (svg != null) {
      return FigmaRoundIcon(
        asset: svg,
        flipInRtl: svg == FigmaIcons.arrowLeft,
        onTap: onTap,
      );
    }
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: Color(0xFFE5E7E2))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppColors.black),
        ),
      ),
    );
  }
}

/// Review section card with title + Edit — used by shopping & package review.
class CheckoutReviewCard extends StatelessWidget {
  const CheckoutReviewCard({
    super.key,
    required this.title,
    required this.onEdit,
    required this.child,
  });

  final String title;
  final VoidCallback onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: Text(context.l10n.edit),
              ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

/// Selectable tip amount pills (5 / 10 / 15 / Custom).
class CheckoutTipPills extends StatelessWidget {
  const CheckoutTipPills({
    super.key,
    required this.selectedTip,
    required this.onSelect,
    required this.onCustom,
    required this.customLabel,
  });

  final double selectedTip;
  final ValueChanged<double> onSelect;
  final VoidCallback onCustom;
  final String customLabel;

  @override
  Widget build(BuildContext context) {
    final isCustom = selectedTip > 0 &&
        selectedTip != 5 &&
        selectedTip != 10 &&
        selectedTip != 15;

    return Row(
      children: [
        for (final tip in [5.0, 10.0, 15.0]) ...[
          Expanded(
            child: _TipPill(
              label: '${tip.toInt()}',
              selected: selectedTip == tip,
              onTap: () => onSelect(tip),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: _TipPill(
            label: customLabel,
            selected: isCustom,
            onTap: onCustom,
          ),
        ),
      ],
    );
  }
}
