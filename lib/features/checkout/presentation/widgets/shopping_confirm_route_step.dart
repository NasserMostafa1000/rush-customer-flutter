part of 'shopping_flow_steps.dart';

/// Figma screen 6 — confirm route + shopping cost breakdown.
class ShoppingConfirmRouteStep extends ConsumerWidget {
  const ShoppingConfirmRouteStep({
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
    final dropoff = draft.stops.first.dropoff;
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Expanded(
          flex: 34,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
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
                        const Spacer(),
                        _StepPill(text: '3 of 7 · ${l10n.stepRoute}'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          flex: 66,
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              children: [
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.personalShoppingTitle} · ${l10n.confirmRouteSubtitle}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      _AddressEditRow(
                        label: l10n.pickupLocation.toUpperCase(),
                        value: pickup?.fullAddress ?? '—',
                        onEdit: onEditPickup,
                        dotAsset: 'assets/figma/marker_pickup.svg',
                      ),
                      const Divider(height: 22),
                      _AddressEditRow(
                        label: l10n.dropoffLocation.toUpperCase(),
                        value: dropoff?.fullAddress ?? '—',
                        onEdit: onEditDropoff,
                        dotAsset: 'assets/figma/marker_dropoff.svg',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l10n.distanceKm(Formatters.km(price.distanceKm)),
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.routeDistance,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: AppColors.primaryTint,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l10n.minutesShort(
                                '${price.estimatedDeliveryMinutes}',
                              ),
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.estimatedTime,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      if (price.orderValue > 0)
                        _CostLine(
                          label: l10n.orderValueEstimated,
                          value: context.money(price.orderValue),
                        ),
                      _CostLine(
                        label: l10n.personalShoppingServices,
                        value: context.money(price.deliveryFee),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(
                              l10n.totalToPay,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              context.money(price.total),
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ],
                        ),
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
                      Image.asset(
                        AssetPaths.iconInfoCircle,
                        width: 18,
                        height: 18,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.checkAddressesHint,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.grey700,
                            height: 1.35,
                          ),
                        ),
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
