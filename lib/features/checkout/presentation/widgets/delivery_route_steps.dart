import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/figma_choice.dart';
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

/// Step 1 — Figma Frame 95 (293:2012): Delivery Type (Rush · Standard)
/// then Choose Service (Motorcycle · Car); 116px cards 8 apart.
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
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        FigmaSectionTitle(
          title: l10n.deliveryType,
          subtitle: l10n.deliveryTypeSubtitle,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FigmaChoiceCard(
                selected: draft.speed == DeliverySpeed.rush,
                art: SvgPicture.asset(
                  'assets/figma/bolt.svg',
                  width: 32,
                  height: 32,
                ),
                title: l10n.rushInMinutes,
                body: l10n.rushInMinutesDesc,
                onTap: () => notifier
                    .update((d) => d.copyWith(speed: DeliverySpeed.rush)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FigmaChoiceCard(
                selected: draft.speed == DeliverySpeed.standard,
                art: SvgPicture.asset(
                  'assets/figma/calendar.svg',
                  width: 32,
                  height: 32,
                ),
                title: l10n.standard,
                body: l10n.standardDesc,
                onTap: () => notifier
                    .update((d) => d.copyWith(speed: DeliverySpeed.standard)),
              ),
            ),
          ],
        ),
        if (showVehicle) ...[
          const SizedBox(height: 40),
          FigmaSectionTitle(
            title: l10n.chooseVehicleTitle,
            subtitle: l10n.chooseVehicleSubtitle,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FigmaChoiceCard(
                  selected: draft.vehicle == VehicleType.motorcycle,
                  art: const FigmaVehicleArt(car: false),
                  title: l10n.motorcycle,
                  body: l10n.motorcycleDesc,
                  onTap: () => notifier.update(
                    (d) => d.copyWith(vehicle: VehicleType.motorcycle),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FigmaChoiceCard(
                  selected: draft.vehicle == VehicleType.car,
                  art: const FigmaVehicleArt(car: true),
                  title: l10n.car,
                  body: l10n.carDesc,
                  onTap: () => notifier
                      .update((d) => d.copyWith(vehicle: VehicleType.car)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
