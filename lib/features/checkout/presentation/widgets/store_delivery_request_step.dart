import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_choice.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/order_flow_policy.dart';
import '../providers/checkout_providers.dart';

part 'store_delivery_request_cards.dart';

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

    Widget crop(String asset, double w, double h, double l, double t, double iw,
            double ih) =>
        SizedBox(
          width: w,
          height: h,
          child: ClipRect(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: w * l,
                  top: h * t,
                  width: w * iw,
                  height: h * ih,
                  child: Image.asset(asset, fit: BoxFit.fill),
                ),
              ],
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      children: [
        Row(
          children: [
            FigmaRoundIcon(
              asset: FigmaIcons.arrowLeft,
              flipInRtl: true,
              onTap: onBack,
            ),
            const Spacer(),
            const FigmaHeaderActions(),
          ],
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 90),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                end: -29,
                top: 0,
                width: 164,
                height: 90,
                child: Image.asset(
                  'assets/figma/store_header.png',
                  fit: BoxFit.fill,
                ),
              ),
              SizedBox(
                width: 248,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.createDeliveryRequest,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      l10n.createDeliveryRequestBody,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF898989),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        _BenefitsStrip(
          items: [
            ('assets/figma/feat_fast.svg', l10n.fastDelivery),
            ('assets/figma/feat_safe.svg', l10n.safeAndReliable),
            ('assets/figma/feat_layers.svg', l10n.flexibleOption),
          ],
        ),
        const SizedBox(height: 40),
        FigmaSectionTitle(
          title: l10n.deliveryType,
          subtitle: l10n.deliveryTypeHint,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FigmaChoiceCard(
                selectedFill: AppColors.white,
                selectedBorder: const Color(0xFF6B9608),
                title: l10n.singleOrderTitle,
                body: l10n.singleOrderBody,
                art: crop(
                  'assets/figma/single_order.png',
                  74,
                  45,
                  0.0034,
                  -0.0907,
                  0.9932,
                  1.0884,
                ),
                selected: !isMulti,
                onTap: () => notifier.setFulfillmentMode(
                  OrderFulfillmentMode.single,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FigmaChoiceCard(
                selectedFill: AppColors.white,
                selectedBorder: const Color(0xFF6B9608),
                title: l10n.multipleOrdersTitle,
                body: l10n.multipleOrdersBody,
                art: crop(
                  'assets/figma/multi_orders.png',
                  73,
                  45,
                  -0.0034,
                  -0.0019,
                  1.0068,
                  1.1132,
                ),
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
          const SizedBox(height: 24),
          FigmaSectionTitle(
            title: l10n.chooseVehicleTitle,
            subtitle: l10n.chooseVehicleSubtitle,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FigmaChoiceCard(
                  selectedFill: AppColors.white,
                  selectedBorder: const Color(0xFF6B9608),
                  title: l10n.motorcycle,
                  body: l10n.motorcycleDesc,
                  art: const FigmaVehicleArt(car: false),
                  selected: draft.vehicle == VehicleType.motorcycle,
                  onTap: () => notifier.update(
                    (d) => d.copyWith(vehicle: VehicleType.motorcycle),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FigmaChoiceCard(
                  selectedFill: AppColors.white,
                  selectedBorder: const Color(0xFF6B9608),
                  title: l10n.car,
                  body: l10n.carDesc,
                  art: Image.asset(
                    'assets/figma/car_small.png',
                    width: 73,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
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
