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

extension OrderStatusUi on OrderStatus {
  String label(AppLocalizations l10n) => switch (this) {
        OrderStatus.pendingPayment || OrderStatus.awaitingCash =>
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
            const Icon(Icons.location_on_rounded, size: 14, color: AppColors.secondary),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(from, style: style, maxLines: maxLines, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 14),
              Text(to, style: style, maxLines: maxLines, overflow: TextOverflow.ellipsis),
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
                          : order.status.label(l10n),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: active
                            ? AppColors.primaryDeep
                            : order.status.color,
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
                Divider(height: 1, color: AppColors.grey200.withValues(alpha: 0.9)),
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

class _LegLine extends StatelessWidget {
  const _LegLine({
    required this.label,
    required this.address,
    required this.dot,
  });

  final String label;
  final String address;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, size: 9, color: dot),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.grey500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey900,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Vertical delivery timeline: placed → rider assigned → on the way → delivered.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.order});

  final DeliveryOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (OrderStatus.awaitingDriver, l10n.orderConfirmed),
      (OrderStatus.driverAssigned, l10n.statusDriverAssigned),
      (OrderStatus.pickedUp, l10n.statusPickedUp),
      (OrderStatus.delivered, l10n.statusDelivered),
    ];
    final current = order.status.timelineStep;
    final cancelled = order.status == OrderStatus.cancelled;

    DateTime? timeFor(OrderStatus s) {
      for (final e in order.timeline) {
        if (e.status == s) return e.occurredAt;
      }
      return null;
    }

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            label: steps[i].$2,
            time: timeFor(steps[i].$1),
            done: !cancelled && i <= current,
            isCurrent: !cancelled && i == current,
            isLast: i == steps.length - 1,
          ),
        if (cancelled)
          _TimelineRow(
            label: l10n.statusCancelled,
            time: timeFor(OrderStatus.cancelled),
            done: true,
            isCurrent: true,
            isLast: true,
            color: AppColors.error,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.time,
    required this.done,
    required this.isCurrent,
    required this.isLast,
    this.color = AppColors.primary,
  });

  final String label;
  final DateTime? time;
  final bool done;
  final bool isCurrent;
  final bool isLast;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? color : AppColors.white,
                  border: Border.all(
                    color: done ? color : AppColors.grey300,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check_rounded, size: 14, color: AppColors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? color : AppColors.grey200,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: context.textTheme.titleSmall?.copyWith(
                        color: done ? null : AppColors.grey400,
                        fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (time != null)
                    Text(
                      Formatters.time(time!, context.languageCode),
                      style: context.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rider card with call action.
class DriverCard extends StatelessWidget {
  const DriverCard({super.key, required this.driver, this.onCall});

  final DriverInfo driver;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vehicle = [
      if (driver.vehicleModel != null) driver.vehicleModel,
      if (driver.vehicleColor != null) driver.vehicleColor,
    ].join(' · ');

    return RushCard(
      child: Row(
        children: [
          UserAvatar(name: driver.name, url: driver.photoUrl),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.yourRider, style: context.textTheme.bodySmall),
                Text(driver.name, style: context.textTheme.titleMedium),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.secondary),
                    const SizedBox(width: 2),
                    Text(
                      driver.rating.toStringAsFixed(1),
                      style: context.textTheme.labelMedium,
                    ),
                    if (vehicle.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          vehicle,
                          style: context.textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if (driver.plateNumber != null)
                  Text(
                    '${l10n.plateLabel}: ${driver.plateNumber}',
                    style: context.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (onCall != null)
            IconButton.filled(
              onPressed: onCall,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              icon: const Icon(Icons.call_rounded),
              tooltip: l10n.callRider,
            ),
        ],
      ),
    );
  }
}
