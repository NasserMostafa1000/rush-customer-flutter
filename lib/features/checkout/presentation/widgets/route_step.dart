part of 'delivery_route_steps.dart';

/// Step 2 — pickup / drop-off selection with Figma map preview.
class RouteStep extends ConsumerWidget {
  const RouteStep({super.key, required this.serviceId});

  final int serviceId;

  Future<Place?> _pick(BuildContext context, String title, Place? initial) {
    return context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(title: title, initial: initial),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final price = ref.watch(draftPriceProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);

    final first = draft.stops.first;
    final last = draft.stops.last;
    final routeReady = first.pickup != null && last.dropoff != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              final p = await _pick(
                context,
                l10n.pickupLocation,
                first.pickup,
              );
              if (p != null) notifier.setPickup(0, p);
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MapCanvas(
                      height: 190,
                      radius: 0,
                      pickup: first.pickup == null
                          ? null
                          : MapPoint(
                              first.pickup!.latitude,
                              first.pickup!.longitude,
                            ),
                      dropoff: last.dropoff == null
                          ? null
                          : MapPoint(
                              last.dropoff!.latitude,
                              last.dropoff!.longitude,
                            ),
                    ),
                    if (!routeReady)
                      const Align(
                        alignment: Alignment(0, -0.15),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 40,
                          color: AppColors.primary,
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        color: const Color(0xCC1A1A1A),
                        child: Text(
                          l10n.searchOrPickOnMap,
                          textAlign: TextAlign.center,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (price.distanceKm > 0) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.route_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                '${l10n.distanceLabel}: ${l10n.distanceKm(Formatters.km(price.distanceKm))}',
                style: context.textTheme.labelLarge?.copyWith(fontSize: 13),
              ),
              const Spacer(),
              const Icon(
                Icons.timer_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.minutesShort('${price.estimatedDeliveryMinutes}'),
                style: context.textTheme.labelLarge?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        if (draft.isMultiStop) ...[
          for (var i = 0; i < draft.stops.length; i++) ...[
            _StopCard(
              index: i,
              isLast: i == draft.stops.length - 1,
              title: l10n.stopN('${i + 1}'),
              removeTooltip: l10n.removeStop,
              onRemove:
                  draft.stops.length > 1 ? () => notifier.removeStop(i) : null,
              child: LocationTile(
                label: l10n.pickupLocation,
                place: draft.stops[i].pickup,
                icon: Icons.storefront_rounded,
                color: AppColors.primary,
                onTap: () async {
                  final p = await _pick(
                    context,
                    l10n.pickupLocation,
                    draft.stops[i].pickup,
                  );
                  if (p != null) notifier.setPickup(i, p);
                },
              ),
            ),
          ],
          if (draft.stops.length < 3)
            _AddStopButton(
              label: l10n.addStop,
              counter: '${draft.stops.length}/3',
              onTap: notifier.addStop,
            ),
          const SizedBox(height: 16),
        ] else
          LocationTile(
            label: l10n.pickupLocation,
            place: first.pickup,
            icon: Icons.circle,
            color: AppColors.primary,
            onTap: () async {
              final p = await _pick(context, l10n.pickupLocation, first.pickup);
              if (p != null) notifier.setPickup(0, p);
            },
          ),
        if (!draft.isMultiStop) const SizedBox(height: 14),
        LocationTile(
          label: l10n.dropoffLocation,
          place: last.dropoff,
          icon: Icons.location_on_rounded,
          color: AppColors.secondary,
          onTap: () async {
            final dropIndex = draft.stops.length - 1;
            final p = await _pick(context, l10n.dropoffLocation, last.dropoff);
            if (p != null) notifier.setDropoff(dropIndex, p);
          },
        ),
        // Personal shopping (Figma Frame 52-2): receiver lives with drop-off, not store page.
        if (draft.isShopping) ...[
          ..._receiverFields(context, draft, notifier),
        ],
        if (routeReady) ...[
          ..._priceSummary(context, draft, price),
        ],
      ],
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.value,
    this.bold = false,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style =
        (bold ? context.textTheme.titleSmall : context.textTheme.bodyMedium)
            ?.copyWith(
      fontWeight: bold || emphasize ? FontWeight.w800 : FontWeight.w500,
      color: emphasize ? AppColors.primaryDark : null,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
