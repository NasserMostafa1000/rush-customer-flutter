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
    const hint = TextStyle(color: Color(0xFF898989), fontSize: 12);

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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            clipBehavior: Clip.antiAlias,
            // Figma 0:408 Content sheet.
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 13, 20, 12),
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA4A4A4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 17),
                Text(
                  l10n.confirmYourRoute,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    height: 27 / 22,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.sendPackageTitle} · ${l10n.confirmRouteSubtitle}',
                  style: const TextStyle(
                    color: Color(0xFF737373),
                    fontSize: 13,
                    height: 20 / 13,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7E2)),
                  ),
                  child: Column(
                    children: [
                      _AddressEditRow(
                        label: l10n.pickupLocation.toUpperCase(),
                        value: pickup?.fullAddress ?? '—',
                        onEdit: onEditPickup,
                        dotAsset: 'assets/figma/marker_pickup.svg',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE5E7E2),
                        ),
                      ),
                      _AddressEditRow(
                        label: l10n.dropoffLocation.toUpperCase(),
                        value: dropoff?.fullAddress ?? '—',
                        onEdit: onEditDropoff,
                        dotAsset: 'assets/figma/marker_dropoff.svg',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5FAEE),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7E2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.distanceKm(
                                  Formatters.km(price.distanceKm),
                                ),
                                style: const TextStyle(
                                  color: AppColors.black,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(l10n.routeDistance, style: hint),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                context.money(price.deliveryFee),
                                style: const TextStyle(
                                  color: Color(0xFF245501),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(l10n.deliveryFee, style: hint),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isRush
                            ? l10n.estimatedDeliveryAfterPickup(
                                '${price.estimatedDeliveryMinutes}',
                              )
                            : l10n.standardTimeNote,
                        style: const TextStyle(
                          color: Color(0xFF737373),
                          fontSize: 12,
                          height: 16 / 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5FAEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(
                        'assets/figma/info_grey.svg',
                        width: 16,
                        height: 16,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.checkAddressesHint,
                          style: const TextStyle(
                            color: Color(0xFF737373),
                            fontSize: 12,
                            height: 16 / 12,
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
