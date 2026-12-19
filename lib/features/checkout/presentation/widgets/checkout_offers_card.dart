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
    // Figma 373:4030: 40 tall, radius 12, #6B9608 border, selected #F2F8E9.
    return Material(
      color: selected ? const Color(0xFFF2F8E9) : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.primary),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                color: AppColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma "Offers & Rewards" (373:3988): promo + loyalty rows and total discount.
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

  static const _shadow = [
    BoxShadow(color: Color(0x0F0A1F0F), blurRadius: 5, offset: Offset(0, 2)),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9F6),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE8ECE8), width: 0.7),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 9),
            child: Row(
              children: [
                SvgPicture.asset('assets/figma/gift.svg',
                    width: 20, height: 20),
                const SizedBox(width: 5),
                Text(
                  l10n.offersRewards,
                  style: const TextStyle(
                    color: Color(0xFF101714),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE8ECE8), width: 0.7),
              boxShadow: _shadow,
            ),
            child: Column(
              children: [
                _OfferRow(
                  icon: 'assets/figma/percent.svg',
                  title: l10n.applyPromoCode,
                  subtitle: l10n.haveDiscountCode,
                  onTap: onPromoTap,
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 72, end: 3),
                  child: Divider(height: 7, color: Color(0xFFE4E8E2)),
                ),
                _OfferRow(
                  icon: 'assets/figma/gift_alt.svg',
                  title: l10n.redeemLoyaltyPoints,
                  subtitle: l10n.loyaltyRedeemHint,
                  active: loyaltyActive,
                  onTap: onLoyaltyTap,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8E9),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    discountLabel,
                    style: const TextStyle(
                      color: Color(0xFF101714),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  discountValue,
                  style: const TextStyle(
                    color: Color(0xFF167900),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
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
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.active = false,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            const SizedBox(width: 14),
            Container(
              width: 44,
              height: 41,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F8E9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(icon, width: 23, height: 23),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF101714),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF717771),
                      fontSize: 10.8,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            if (active)
              const Icon(Icons.check_circle, size: 16, color: AppColors.primary)
            else
              Directionality.of(context) == TextDirection.rtl
                  ? Transform.flip(
                      flipX: true,
                      child: SvgPicture.asset(
                        'assets/figma/chevron_right.svg',
                        width: 15,
                        height: 15,
                      ),
                    )
                  : SvgPicture.asset(
                      'assets/figma/chevron_right.svg',
                      width: 15,
                      height: 15,
                    ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
