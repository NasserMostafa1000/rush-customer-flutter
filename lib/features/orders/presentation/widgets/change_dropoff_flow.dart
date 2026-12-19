import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../addresses/presentation/pages/location_picker_page.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../providers/orders_providers.dart';

/// Location picker + confirm sheet + `PATCH /orders/{id}/dropoff`.
class ChangeDropoffButton extends ConsumerWidget {
  const ChangeDropoffButton({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!order.canChangeDropoff) return const SizedBox.shrink();

    final l10n = context.l10n;
    return PrimaryButton(
      label: l10n.changeDropoff,
      icon: Icons.edit_location_alt_rounded,
      variant: RushButtonVariant.soft,
      onPressed: () => runChangeDropoffFlow(context, ref, order),
    );
  }
}

Future<void> runChangeDropoffFlow(
  BuildContext context,
  WidgetRef ref,
  DeliveryOrder order,
) async {
  final l10n = context.l10n;
  final stop = order.lastStop;
  final initial = Place(
    name: stop.receiverName,
    address: stop.dropoffAddress,
    latitude: stop.dropoffLat,
    longitude: stop.dropoffLng,
    buildingName: stop.dropoffBuildingName ?? '',
    apartmentNumber: stop.dropoffApartmentNumber ?? '',
  );

  final picked = await context.push<Place>(
    RoutePaths.locationPicker,
    extra: LocationPickerArgs(title: l10n.dropoffLocation, initial: initial),
  );
  if (picked == null || !context.mounted) return;

  final estimate = _estimatePricing(order);
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ChangeDropoffConfirmSheet(
      place: picked,
      estimate: estimate,
      currentTotal: order.total,
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    final result = await ref.read(orderActionsProvider).changeDropoff(
          order.id,
          ChangeDropoffRequest(
            detailId: stop.id,
            dropoffLatitude: picked.latitude,
            dropoffLongitude: picked.longitude,
            dropoffAddress: picked.fullAddress,
            dropoffBuildingName: picked.buildingName.trim().isEmpty
                ? null
                : picked.buildingName.trim(),
            dropoffApartmentNumber: picked.apartmentNumber.trim().isEmpty
                ? null
                : picked.apartmentNumber.trim(),
            dropoffNotes: stop.dropoffNotes,
          ),
        );
    if (!context.mounted) return;
    final fee = result.locationChange.locationChangeFee;
    final total = result.locationChange.newTotal ?? result.order.total;
    final msg = fee != null
        ? l10n.dropoffUpdatedWithFee(context.money(fee), context.money(total))
        : l10n.dropoffUpdated;
    context.showSnackBar(msg);
  } on Object catch (e) {
    if (context.mounted) {
      context.showSnackBar(e.toString(), isError: true);
    }
  }
}

LocationChangePricing? _estimatePricing(DeliveryOrder order) {
  if (order.pricingBreakdown != null && order.pricingBreakdown!.hasEstimate) {
    return order.pricingBreakdown;
  }
  if (order.locationChangeFee != null) {
    return LocationChangePricing(
      locationChangeFee: order.locationChangeFee,
      extraKm: order.locationChangeKm,
      newTotal: order.total + order.locationChangeFee!,
    );
  }
  return null;
}

class _ChangeDropoffConfirmSheet extends StatelessWidget {
  const _ChangeDropoffConfirmSheet({
    required this.place,
    required this.estimate,
    required this.currentTotal,
  });

  final Place place;
  final LocationChangePricing? estimate;
  final double currentTotal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey200,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.changeDropoffConfirmTitle,
            style: context.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(l10n.changeDropoffHint, style: context.textTheme.bodySmall),
          const SizedBox(height: 16),
          Text(place.fullAddress, style: context.textTheme.bodyMedium),
          if (estimate != null && estimate!.hasEstimate) ...[
            const SizedBox(height: 16),
            if (estimate!.extraKm != null)
              Text(
                l10n.locationChangeExtraKm(
                    estimate!.extraKm!.toStringAsFixed(1)),
                style: context.textTheme.bodyMedium,
              ),
            if (estimate!.locationChangeFee != null)
              Text(
                l10n.locationChangeFeeEstimate(
                  context.money(estimate!.locationChangeFee!),
                ),
                style: context.textTheme.titleSmall?.copyWith(
                  color: AppColors.primaryDeep,
                ),
              ),
            if (estimate!.newTotal != null)
              Text(
                '${l10n.newOrderTotal}: ${context.money(estimate!.newTotal!)}',
                style: context.textTheme.bodyMedium,
              ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              '${l10n.totalToPay}: ${context.money(currentTotal)}',
              style: context.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            label: l10n.confirmChangeDropoff,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }
}
