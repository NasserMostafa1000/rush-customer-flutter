import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/order_flow_policy.dart';
import '../providers/checkout_providers.dart';
import 'checkout_shared_widgets.dart';

/// Figma screens 1–3 — store Create Delivery Request (Single / Multiple).
class StoreDeliveryRequestStep extends ConsumerWidget {
  const StoreDeliveryRequestStep({
    super.key,
    required this.serviceId,
    required this.onBack,
  });

  final int serviceId;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final isMulti = draft.fulfillmentMode == OrderFulfillmentMode.multiple;
    final orderCount = draft.stops.length.clamp(
      OrderFlowPolicy.minMultiOrders,
      OrderFlowPolicy.maxMultiOrders,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            CheckoutRoundIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: onBack,
            ),
            const Spacer(),
            CheckoutRoundIconButton(
              icon: Icons.headset_mic_outlined,
              onTap: () => context.push(RoutePaths.support),
            ),
            const SizedBox(width: 8),
            CheckoutRoundIconButton(
              icon: Icons.notifications_none_rounded,
              onTap: () => context.push(RoutePaths.notifications),
              badge: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.createDeliveryRequest,
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.grey900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.createDeliveryRequestBody,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              AssetPaths.storeMultiHero,
              width: 88,
              height: 88,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.storefront_rounded,
                size: 72,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _BenefitsStrip(
          items: [
            (Icons.bolt_rounded, l10n.fastDelivery),
            (Icons.verified_user_outlined, l10n.safeAndReliable),
            (Icons.inventory_2_outlined, l10n.flexibleOption),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          l10n.deliveryType,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.deliveryTypeHint,
          style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _TypeCard(
                title: l10n.singleOrderTitle,
                body: l10n.singleOrderBody,
                assetIcon: AssetPaths.iconSingleOrder,
                fallbackIcon: Icons.inventory_2_outlined,
                selected: !isMulti,
                onTap: () => notifier.setFulfillmentMode(
                  OrderFulfillmentMode.single,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TypeCard(
                title: l10n.multipleOrdersTitle,
                body: l10n.multipleOrdersBody,
                assetIcon: AssetPaths.iconMultipleOrders,
                fallbackIcon: Icons.layers_outlined,
                selected: isMulti,
                onTap: () => notifier.setFulfillmentMode(
                  OrderFulfillmentMode.multiple,
                  orderCount: orderCount < 2 ? 2 : orderCount,
                ),
              ),
            ),
          ],
        ),
        if (!isMulti) ...[
          const SizedBox(height: 22),
          Text(
            l10n.chooseVehicleTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.chooseVehicleSubtitle,
            style:
                context.textTheme.bodySmall?.copyWith(color: AppColors.grey500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TypeCard(
                  title: l10n.motorcycle,
                  body: l10n.motorcycleDesc,
                  assetIcon: AssetPaths.iconMotorcycle,
                  fallbackIcon: Icons.two_wheeler_rounded,
                  selected: draft.vehicle == VehicleType.motorcycle,
                  onTap: () => notifier.update(
                    (d) => d.copyWith(vehicle: VehicleType.motorcycle),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TypeCard(
                  title: l10n.car,
                  body: l10n.carDesc,
                  assetIcon: AssetPaths.iconCar,
                  fallbackIcon: Icons.directions_car_filled_rounded,
                  selected: draft.vehicle == VehicleType.car,
                  onTap: () => notifier.update(
                    (d) => d.copyWith(vehicle: VehicleType.car),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (isMulti) ...[
          const SizedBox(height: 22),
          Text(
            l10n.orderCount,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.orderCountHint,
            style:
                context.textTheme.bodySmall?.copyWith(color: AppColors.grey500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _OrderCounter(
                value: orderCount,
                onChanged: notifier.setMultiOrderCount,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.upToOrdersPerRequest(OrderFlowPolicy.maxMultiOrders),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryDeep,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.multiOrdersCarOnlyNote,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BenefitsStrip extends StatelessWidget {
  const _BenefitsStrip({required this.items});

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Column(
                children: [
                  Icon(items[i].$1, color: AppColors.primary, size: 20),
                  const SizedBox(height: 6),
                  Text(
                    items[i].$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
    this.icon,
    this.assetIcon,
    this.fallbackIcon,
  });

  final String title;
  final String body;
  final IconData? icon;
  final String? assetIcon;
  final IconData? fallbackIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.grey200,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (assetIcon != null) ...[
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? AppColors.primary : AppColors.grey300,
                    size: 22,
                  ),
                ),
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    height: 96,
                    child: Image.asset(
                      assetIcon!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => Icon(
                        fallbackIcon ?? Icons.image_outlined,
                        color: AppColors.primary,
                        size: 56,
                      ),
                    ),
                  ),
                ),
              ] else
                Row(
                  children: [
                    Icon(icon ?? Icons.circle, color: AppColors.primary, size: 26),
                    const Spacer(),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.primary : AppColors.grey300,
                      size: 22,
                    ),
                  ],
                ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: AppColors.grey500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCounter extends StatelessWidget {
  const _OrderCounter({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > OrderFlowPolicy.minMultiOrders
                ? () => onChanged(value - 1)
                : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          IconButton(
            onPressed: value < OrderFlowPolicy.maxMultiOrders
                ? () => onChanged(value + 1)
                : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
