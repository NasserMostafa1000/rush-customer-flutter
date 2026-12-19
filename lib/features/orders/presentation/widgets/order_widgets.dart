import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

    const fill = Color(0xFFF5FAEE);
    const deep = Color(0xFF245501);
    return Material(
      color: active ? fill : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? const Color(0xFF65A30D) : const Color(0xFFE5E7E2),
            ),
            color: active ? fill : AppColors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '#${order.id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black,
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
                        fontWeight: FontWeight.w400,
                        fontSize: 11,
                        color: active ? deep : order.status.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OrderLegLine(
                  label: l10n.pickupCaps,
                  address: stop.pickupAddress,
                  dot: const Color(0xFF65A30D),
                ),
                const SizedBox(height: 14),
                OrderLegLine(
                  label: l10n.dropoffCaps,
                  address: order.lastStop.dropoffAddress,
                  dot: deep,
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
                const SizedBox(height: 12),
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
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      context.money(order.total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: deep,
                      ),
                    ),
                  ],
                ),
                if (onTrack != null) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: onTrack,
                    child: Text(
                      '${l10n.trackDelivery} →',
                      style: const TextStyle(
                        color: deep,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        height: 1.4,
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
