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
import '../../domain/entities/order_draft.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';

part 'route_price_summary.dart';
part 'route_step.dart';
part 'route_tiles.dart';

/// Step 1 — delivery type + vehicle side-by-side (Standard / Motorcycle first).
class DeliveryStep extends ConsumerWidget {
  const DeliveryStep({
    super.key,
    required this.serviceId,
    this.showVehicle = true,
  });

  final int serviceId;

  /// False when an earlier step (store request) already chose the vehicle.
  final bool showVehicle;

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
          style:
              context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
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
        if (showVehicle) ...[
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
            style: context.textTheme.bodyMedium
                ?.copyWith(color: AppColors.grey500),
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
