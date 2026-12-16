part of 'details_review_steps.dart';

class _LocContactRow extends StatelessWidget {
  const _LocContactRow({
    required this.label,
    required this.address,
    this.contact,
  });

  final String label;
  final String address;
  final String? contact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.circle, size: 10, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: AppColors.grey500,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (contact != null && contact!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  contact!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "Order Cost Summary" card (matches the Figma summary rows).
class CostSummaryCard extends StatelessWidget {
  const CostSummaryCard({
    super.key,
    required this.price,
    this.shoppingMode = false,
  });

  final PriceBreakdown price;
  final bool shoppingMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      color: AppColors.white,
      borderColor: AppColors.grey200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.costSummary, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (shoppingMode) ...[
            if (price.orderValue > 0)
              SummaryRow(
                label: l10n.orderValueEstimated,
                value: context.money(price.orderValue),
              ),
            SummaryRow(
              label: l10n.personalShoppingServices,
              value: context.money(price.deliveryFee),
            ),
          ] else ...[
            if (price.distanceKm > 0)
              SummaryRow(
                label: l10n.distanceLabel,
                value: l10n.distanceKm(Formatters.km(price.distanceKm)),
              ),
            SummaryRow(
              label: l10n.serviceFee,
              value: l10n.pricePerKmRate(context.money(price.perKmRate)),
            ),
            if (price.minOrderFee > 0)
              SummaryRow(
                label: l10n.minOrderFeeLabel,
                value: context.money(price.minOrderFee),
              ),
            if (price.rushFee > 0)
              SummaryRow(
                label: l10n.rushFeeLabel,
                value: context.money(price.rushFee),
              ),
            SummaryRow(
              label: l10n.distanceCharge(
                context.money(price.perKmRate),
                Formatters.km(price.distanceKm),
              ),
              value: context.money(price.distanceFee),
            ),
            if (price.vehicleFee > 0)
              SummaryRow(
                label: l10n.vehicleSurcharge,
                value: context.money(price.vehicleFee),
              ),
            SummaryRow(
              label: l10n.appCommissionFixed(
                context.money(price.appCommission),
              ),
              value: context.money(price.appCommission),
            ),
            if (price.orderValue > 0)
              SummaryRow(
                label: l10n.orderValue,
                value: context.money(price.orderValue),
              ),
          ],
          if (price.discount > 0)
            SummaryRow(
              label: l10n.discountLabel,
              value: '- ${context.money(price.discount)}',
              valueColor: AppColors.success,
            ),
          if (price.tip > 0)
            SummaryRow(label: l10n.tipLabel, value: context.money(price.tip)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SummaryRow(
              label: l10n.totalToPay,
              value: context.money(price.total),
              bold: true,
            ),
          ),
        ],
      ),
    );
  }
}

extension _ShoppingReviewSections on _ReviewStepState {
  List<Widget> _shoppingReview(
    OrderDraft draft,
    StopDraft stop,
    PriceBreakdown price,
    String shoppingContact,
  ) {
    final l10n = context.l10n;
    return [
      // Figma Content sheet: Locations & contacts (not package copy).
      _ReviewSectionHeader(title: l10n.locationsAndContacts),
      const SizedBox(height: 10),
      RushCard(
        child: Column(
          children: [
            _LocContactRow(
              label: l10n.pickupLocation.toUpperCase(),
              address: draft.firstPickup?.fullAddress ?? '—',
              contact:
                  stop.storeName.trim().isEmpty ? null : stop.storeName.trim(),
            ),
            const Divider(height: 22),
            _LocContactRow(
              label: l10n.dropoffLocation.toUpperCase(),
              address: draft.lastDropoff?.fullAddress ?? '—',
              contact: shoppingContact.isEmpty ? null : shoppingContact,
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _ReviewSectionHeader(title: l10n.shoppingRequest),
      const SizedBox(height: 10),
      RushCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                if (stop.storeName.trim().isNotEmpty) stop.storeName.trim(),
                if (stop.details.trim().isNotEmpty) stop.details.trim(),
              ].join(' · '),
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (draft.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                draft.notes.trim(),
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              draft.alreadyPaid ? l10n.alreadyPaid : l10n.notPaid,
              style: context.textTheme.labelLarge?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _ReviewSectionHeader(title: l10n.timeAndPayment),
      const SizedBox(height: 10),
      RushCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              draft.speed == DeliverySpeed.rush
                  ? l10n.rushInMinutes
                  : l10n.standard,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.minutesShort('${price.estimatedDeliveryMinutes}')}',
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              draft.paymentMethod == PaymentMethod.cash
                  ? l10n.payWithCash
                  : l10n.payWithCard,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      CostSummaryCard(price: price, shoppingMode: true),
      const SizedBox(height: 18),
    ];
  }
}
