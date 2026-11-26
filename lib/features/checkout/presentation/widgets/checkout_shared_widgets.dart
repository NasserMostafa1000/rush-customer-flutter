import 'package:flutter/material.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/primary_button.dart';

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
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(28),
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
              : Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8, end: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.black,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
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
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        border: useFigmaStyle
            ? null
            : Border(top: BorderSide(color: context.colorScheme.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: useFigmaStyle
              ? CheckoutContinueButton(
                  label: label,
                  loading: loading,
                  onPressed: onNext,
                )
              : PrimaryButton(
                  label: label,
                  loading: loading,
                  onPressed: onNext,
                ),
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

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey800),
              if (badge)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.primary,
                  ),
                ),
            ],
          ),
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

class _TipPill extends StatelessWidget {
  const _TipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.grey900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Offers & Rewards block (promo + loyalty + total discount).
class CheckoutOffersRewardsCard extends StatelessWidget {
  const CheckoutOffersRewardsCard({
    super.key,
    required this.discountLabel,
    required this.discountValue,
    required this.onPromoTap,
    required this.onLoyaltyTap,
    required this.loyaltyActive,
  });

  final String discountLabel;
  final String discountValue;
  final VoidCallback onPromoTap;
  final VoidCallback onLoyaltyTap;
  final bool loyaltyActive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                AssetPaths.iconOffersHeader,
                width: 22,
                height: 22,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.card_giftcard_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.offersRewards,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.grey900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.grey200),
            ),
            child: Column(
              children: [
                _OfferRow(
                  iconPath: AssetPaths.iconPromo,
                  fallbackIcon: Icons.percent_rounded,
                  title: l10n.applyPromoCode,
                  subtitle: l10n.haveDiscountCode,
                  onTap: onPromoTap,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _OfferRow(
                  iconPath: AssetPaths.iconLoyaltyGift,
                  fallbackIcon: Icons.card_giftcard_rounded,
                  title: l10n.redeemLoyaltyPoints,
                  subtitle: l10n.loyaltyRedeemHint,
                  trailing: loyaltyActive
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 22,
                        )
                      : null,
                  onTap: onLoyaltyTap,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Text(
                  discountLabel,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.grey800,
                  ),
                ),
                const Spacer(),
                Text(
                  discountValue,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({
    required this.iconPath,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final String iconPath;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Image.asset(
              iconPath,
              width: 40,
              height: 40,
              errorBuilder: (_, __, ___) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(fallbackIcon, color: AppColors.primary, size: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.grey900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.grey400,
                ),
          ],
        ),
      ),
    );
  }
}

/// Tip driver card with icon + pills.
class CheckoutTipCard extends StatelessWidget {
  const CheckoutTipCard({
    super.key,
    required this.selectedTip,
    required this.onSelect,
    required this.onCustom,
  });

  final double selectedTip;
  final ValueChanged<double> onSelect;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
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
              Image.asset(
                AssetPaths.iconTipDriver,
                width: 26,
                height: 26,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.volunteer_activism_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: l10n.tipYourDriverOption
                            .replaceAll(RegExp(r'\s*\(.*\)\s*$'), ''),
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.grey900,
                        ),
                      ),
                      TextSpan(
                        text: ' ${l10n.invoiceOptional}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          CheckoutTipPills(
            selectedTip: selectedTip,
            onSelect: onSelect,
            onCustom: onCustom,
            customLabel: l10n.tipCustom,
          ),
        ],
      ),
    );
  }
}
