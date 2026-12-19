import 'package:flutter/material.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/trip_stop.dart';

part 'order_detail_widgets.dart';

/// "pickup 2 of 3" or "drop-off" (an order has one drop-off, maybe many pickups).
String tripStopLabel(AppLocalizations l10n, TripStop s) {
  if (!s.isPickup) {
    return s.total > 1 ? l10n.stopDropoffN(s.index, s.total) : l10n.stopDropoff;
  }
  return s.total > 1 ? l10n.stopPickupN(s.index, s.total) : l10n.stopPickup;
}

/// Live status text: where the driver is heading now instead of "On the way".
String orderProgressLabel(
  AppLocalizations l10n,
  OrderStatus status,
  TripStop? next,
) {
  final active =
      status == OrderStatus.driverAssigned || status == OrderStatus.pickedUp;
  if (active && next != null) return l10n.headingTo(tripStopLabel(l10n, next));
  return status.label(l10n);
}

extension OrderStatusUi on OrderStatus {
  String label(AppLocalizations l10n) => switch (this) {
        OrderStatus.pendingPayment ||
        OrderStatus.awaitingCash =>
          l10n.statusPendingPayment,
        OrderStatus.confirmed => l10n.statusConfirmed,
        OrderStatus.awaitingDriver => l10n.statusAwaitingDriver,
        OrderStatus.driverAssigned => l10n.statusDriverAssigned,
        OrderStatus.pickedUp => l10n.statusPickedUp,
        OrderStatus.delivered => l10n.statusDelivered,
        OrderStatus.cancelled => l10n.statusCancelled,
      };

  Color get color => switch (this) {
        OrderStatus.delivered => AppColors.success,
        OrderStatus.cancelled => AppColors.error,
        OrderStatus.pickedUp => AppColors.primary,
        OrderStatus.driverAssigned => AppColors.info,
        _ => AppColors.secondaryDark,
      };
}

extension ServiceKindUi on ServiceKind {
  IconData get icon => switch (this) {
        ServiceKind.sendPackage => Icons.outbox_rounded,
        ServiceKind.receivePackage => Icons.move_to_inbox_rounded,
        ServiceKind.personalShopping => Icons.shopping_bag_rounded,
        ServiceKind.requestDelivery => Icons.alt_route_rounded,
      };

  String get assetIcon => switch (this) {
        ServiceKind.sendPackage => AssetPaths.iconSendPackage,
        ServiceKind.receivePackage => AssetPaths.iconReceivePackage,
        ServiceKind.personalShopping => AssetPaths.iconPersonalShopping,
        ServiceKind.requestDelivery => AssetPaths.iconRequestDelivery,
      };

  String title(AppLocalizations l10n) => switch (this) {
        ServiceKind.sendPackage => l10n.svcSendTitle,
        ServiceKind.receivePackage => l10n.svcReceiveTitle,
        ServiceKind.personalShopping => l10n.svcShoppingTitle,
        ServiceKind.requestDelivery => l10n.svcMultiTitle,
      };

  String description(AppLocalizations l10n) => switch (this) {
        ServiceKind.sendPackage => l10n.svcSendDesc,
        ServiceKind.receivePackage => l10n.svcReceiveDesc,
        ServiceKind.personalShopping => l10n.svcShoppingDesc,
        ServiceKind.requestDelivery => l10n.svcMultiDesc,
      };
}

/// From → To mini route with connected dots.
class RouteSummary extends StatelessWidget {
  const RouteSummary({
    super.key,
    required this.from,
    required this.to,
    this.maxLines = 1,
  });

  final String from;
  final String to;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyMedium;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            const SizedBox(height: 4),
            const Icon(Icons.circle, size: 10, color: AppColors.primary),
            Container(width: 2, height: 22, color: AppColors.primaryTint),
            const Icon(
              Icons.location_on_rounded,
              size: 14,
              color: AppColors.secondary,
            ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                from,
                style: style,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              Text(
                to,
                style: style,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact order row used on Orders and Home — Figma Active card.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onTrack,
  });

  final DeliveryOrder order;
  final VoidCallback onTap;
  final VoidCallback? onTrack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stop = order.firstStop;
    final active = order.status.isActive;
    final packageBits = <String>[
      if (stop.packageSize?.isNotEmpty ?? false) stop.packageSize!,
      if (stop.insideThePackage?.isNotEmpty ?? false) stop.insideThePackage!,
      if (stop.storeName?.isNotEmpty ?? false) stop.storeName!,
    ];

    return Material(
      color: active ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.grey200,
              width: active ? 1.4 : 1,
            ),
            color: active ? AppColors.primarySoft : AppColors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '#${order.id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.grey900,
                        ),
                      ),
                    ),
                    Text(
                      order.scheduledAt != null &&
                              order.status == OrderStatus.confirmed
                          ? l10n.statusScheduled
                          : orderProgressLabel(
                              l10n,
                              order.status,
                              order.nextStop,
                            ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color:
                            active ? AppColors.primaryDeep : order.status.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _LegLine(
                  label: l10n.pickupCaps,
                  address: stop.pickupAddress,
                  dot: AppColors.primary,
                ),
                const SizedBox(height: 12),
                _LegLine(
                  label: l10n.dropoffCaps,
                  address: order.lastStop.dropoffAddress,
                  dot: AppColors.primaryDeep,
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: AppColors.grey200.withValues(alpha: 0.9),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        packageBits.isEmpty
                            ? order.kind.title(l10n)
                            : packageBits.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.grey600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      context.money(order.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
                if (onTrack != null) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: onTrack,
                    child: Text(
                      '${l10n.trackDelivery} →',
                      style: const TextStyle(
                        color: AppColors.primaryDeep,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
