import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../addresses/presentation/pages/location_picker_page.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';

/// Step 1 — delivery type + vehicle side-by-side (Standard / Motorcycle first).
class DeliveryStep extends ConsumerWidget {
  const DeliveryStep({super.key, required this.serviceId});

  final int serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          l10n.deliveryType,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.deliveryTypeSubtitle,
          style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _OptionCard(
                  selected: draft.speed == DeliverySpeed.standard,
                  assetIcon: AssetPaths.iconStandardSpeed,
                  fallbackIcon: Icons.calendar_today_rounded,
                  iconSize: 32,
                  title: l10n.standard,
                  body: l10n.standardDesc,
                  onTap: () => notifier
                      .update((d) => d.copyWith(speed: DeliverySpeed.standard)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OptionCard(
                  selected: draft.speed == DeliverySpeed.rush,
                  assetIcon: AssetPaths.iconRushSpeed,
                  fallbackIcon: Icons.bolt_rounded,
                  iconSize: 32,
                  title: l10n.rushInMinutes,
                  body: l10n.rushInMinutesDesc,
                  onTap: () => notifier
                      .update((d) => d.copyWith(speed: DeliverySpeed.rush)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.chooseVehicleTitle,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.chooseVehicleSubtitle,
          style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _OptionCard(
                  selected: draft.vehicle == VehicleType.motorcycle,
                  assetIcon: AssetPaths.iconMotorcycle,
                  fallbackIcon: Icons.two_wheeler_rounded,
                  iconSize: 112,
                  title: l10n.motorcycle,
                  body: l10n.motorcycleDesc,
                  onTap: () => notifier.update(
                    (d) => d.copyWith(vehicle: VehicleType.motorcycle),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OptionCard(
                  selected: draft.vehicle == VehicleType.car,
                  assetIcon: AssetPaths.iconCar,
                  fallbackIcon: Icons.directions_car_rounded,
                  iconSize: 112,
                  title: l10n.car,
                  body: l10n.carDesc,
                  onTap: () => notifier
                      .update((d) => d.copyWith(vehicle: VehicleType.car)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Side-by-side option card: icon · title · body · radio top-right.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.selected,
    required this.assetIcon,
    required this.fallbackIcon,
    required this.title,
    required this.body,
    required this.onTap,
    this.iconSize = 48,
  });

  final bool selected;
  final String assetIcon;
  final IconData fallbackIcon;
  final String title;
  final String body;
  final VoidCallback onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey200,
              width: selected ? 1.6 : 1,
            ),
            color: selected
                ? AppColors.primarySoft.withValues(alpha: 0.45)
                : AppColors.white,
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: iconSize,
                      child: Image.asset(
                        assetIcon,
                        fit: BoxFit.contain,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) => Icon(
                          fallbackIcon,
                          size: iconSize * 0.7,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                        fontSize: 11,
                        height: 1.3,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.grey300,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
              const Icon(Icons.route_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                '${l10n.distanceLabel}: ${l10n.distanceKm(Formatters.km(price.distanceKm))}',
                style: context.textTheme.labelLarge?.copyWith(fontSize: 13),
              ),
              const Spacer(),
              const Icon(Icons.timer_outlined, size: 18, color: AppColors.primary),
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
          const SizedBox(height: 20),
          Text(
            l10n.receiverDetails,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.fullName,
            required: true,
            initialValue: draft.receiverName,
            onChanged: (v) =>
                notifier.update((d) => d.copyWith(receiverName: v)),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.mobileNumber,
            required: true,
            hint: '+971 5X XXX XXXX',
            initialValue: draft.receiverPhone,
            keyboardType: TextInputType.phone,
            onChanged: (v) =>
                notifier.update((d) => d.copyWith(receiverPhone: v)),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.deliveryNotes,
            hint: l10n.notesHint,
            initialValue: draft.notes,
            maxLines: 3,
            maxLength: 200,
            onChanged: (v) => notifier.update((d) => d.copyWith(notes: v)),
          ),
        ],
        if (routeReady) ...[
          const SizedBox(height: 20),
          RushCard(
            color: AppColors.primarySoft,
            borderColor: AppColors.primary.withValues(alpha: 0.25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  draft.isShopping
                      ? '${l10n.svcShoppingTitle} · ${l10n.confirmRouteSubtitle}'
                      : l10n.confirmRouteSubtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.distanceKm(Formatters.km(price.distanceKm)),
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            l10n.routeDistance,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l10n.minutesShort(
                              '${price.estimatedDeliveryMinutes}',
                            ),
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            l10n.estimatedTime,
                            style: context.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (draft.isShopping) ...[
                  const SizedBox(height: 14),
                  if (price.orderValue > 0)
                    _PriceLine(
                      label: l10n.orderValueEstimated,
                      value: context.money(price.orderValue),
                    ),
                  _PriceLine(
                    label: l10n.personalShoppingServices,
                    value: context.money(price.deliveryFee),
                  ),
                  const Divider(height: 20),
                  _PriceLine(
                    label: l10n.totalToPay,
                    value: context.money(price.total),
                    bold: true,
                    emphasize: true,
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.routePricingHint(
                      l10n.pricePerKmRate(context.money(price.perKmRate)),
                      context.money(PricingRules.appCommission),
                    ),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PriceLine(
                    label: l10n.distanceCharge(
                      context.money(price.perKmRate),
                      Formatters.km(price.distanceKm),
                    ),
                    value: context.money(price.distanceFee),
                  ),
                  if (price.vehicleFee > 0)
                    _PriceLine(
                      label: l10n.vehicleSurcharge,
                      value: context.money(price.vehicleFee),
                    ),
                  _PriceLine(
                    label: l10n.appCommissionFixed(
                      context.money(price.appCommission),
                    ),
                    value: context.money(price.appCommission),
                    emphasize: true,
                  ),
                  const Divider(height: 20),
                  _PriceLine(
                    label: l10n.totalToPay,
                    value: context.money(price.deliveryFee),
                    bold: true,
                  ),
                ],
              ],
            ),
          ),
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
    final style = (bold
            ? context.textTheme.titleSmall
            : context.textTheme.bodyMedium)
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

/// Tap-to-select location row.
class LocationTile extends StatelessWidget {
  const LocationTile({
    super.key,
    required this.label,
    required this.place,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Place? place;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 16,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textTheme.labelLarge),
                const SizedBox(height: 2),
                Text(
                  place?.fullAddress ?? l10n.selectLocation,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: place == null ? AppColors.grey500 : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
        ],
      ),
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({
    required this.index,
    required this.isLast,
    required this.title,
    required this.removeTooltip,
    required this.child,
    this.onRemove,
  });

  final int index;
  final bool isLast;
  final String title;
  final String removeTooltip;
  final Widget child;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: RushCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(title, style: context.textTheme.titleSmall),
                const Spacer(),
                if (onRemove != null)
                  IconButton(
                    tooltip: removeTooltip,
                    onPressed: onRemove,
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _AddStopButton extends StatelessWidget {
  const _AddStopButton({
    required this.label,
    required this.counter,
    required this.onTap,
  });

  final String label;
  final String counter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add_rounded),
        label: Text('$label ($counter)'),
      ),
    );
  }
}
