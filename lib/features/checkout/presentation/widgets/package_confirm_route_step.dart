part of 'shopping_flow_steps.dart';

/// Figma "Confirm route" for Send a Package: both locations, distance,
/// full price breakdown and the delivery-time note.
class PackageConfirmRouteStep extends ConsumerWidget {
  const PackageConfirmRouteStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditPickup,
    required this.onEditDropoff,
  });

  final int serviceId;
  final VoidCallback onBack;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDropoff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final price = ref.watch(draftPriceProvider(serviceId));
    final pickup = draft.stops.first.pickup;
    final dropoff = draft.stops.last.dropoff;
    final top = MediaQuery.paddingOf(context).top;
    final isRush = draft.speed == DeliverySpeed.rush;
    final small = context.textTheme.bodySmall?.copyWith(
      color: AppColors.grey600,
      fontSize: 11,
      height: 1.3,
    );

    return Column(
      children: [
        Expanded(
          flex: 30,
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                MapCanvas(
                  height: constraints.maxHeight,
                  radius: 0,
                  pickup: pickup == null
                      ? null
                      : MapPoint(pickup.latitude, pickup.longitude),
                  dropoff: dropoff == null
                      ? null
                      : MapPoint(dropoff.latitude, dropoff.longitude),
                  rider: pickup != null && dropoff != null
                      ? MapPoint(
                          (pickup.latitude + dropoff.latitude) / 2,
                          (pickup.longitude + dropoff.longitude) / 2,
                        )
                      : null,
                ),
                Positioned(
                  top: top + 8,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      _RoundBack(onTap: onBack),
                      const SizedBox(width: 10),
                      _StepPill(text: '2 of 7 · ${l10n.stepRoute}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 70,
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.grey300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.sendPackageTitle} · ${l10n.confirmRouteSubtitle}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      _AddressEditRow(
                        label: l10n.pickupLocation.toUpperCase(),
                        value: pickup?.fullAddress ?? '—',
                        onEdit: onEditPickup,
                        dotAsset: AssetPaths.iconPickupDot,
                      ),
                      const Divider(height: 22),
                      _AddressEditRow(
                        label: l10n.dropoffLocation.toUpperCase(),
                        value: dropoff?.fullAddress ?? '—',
                        onEdit: onEditDropoff,
                        dotAsset: AssetPaths.iconDropoffDot,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.distanceKm(
                                    Formatters.km(price.distanceKm),
                                  ),
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                Text(l10n.routeDistance, style: small),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                context.money(price.deliveryFee),
                                style: context.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              Text(l10n.deliveryFee, style: small),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      if (price.minOrderFee > 0)
                        _CostLine(
                          label: l10n.minOrderFeeLabel,
                          value: context.money(price.minOrderFee),
                        ),
                      if (price.rushFee > 0)
                        _CostLine(
                          label: l10n.rushFeeLabel,
                          value: context.money(price.rushFee),
                        ),
                      _CostLine(
                        label: l10n.distanceCharge(
                          context.money(price.perKmRate),
                          Formatters.km(price.distanceKm),
                        ),
                        value: context.money(price.distanceFee),
                      ),
                      if (price.vehicleFee > 0)
                        _CostLine(
                          label: l10n.vehicleSurcharge,
                          value: context.money(price.vehicleFee),
                        ),
                      _CostLine(
                        label: l10n.appCommissionFixed(
                          context.money(price.appCommission),
                        ),
                        value: context.money(price.appCommission),
                      ),
                      const SizedBox(height: 4),
                      // Small, fully wrapped (never truncated) time note.
                      Text(
                        isRush
                            ? l10n.estimatedDeliveryAfterPickup(
                                '${price.estimatedDeliveryMinutes}',
                              )
                            : l10n.standardTimeNote,
                        style: small,
                        softWrap: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l10n.checkAddressesHint, style: small),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
