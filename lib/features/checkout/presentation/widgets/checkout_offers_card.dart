part of 'checkout_shared_widgets.dart';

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
