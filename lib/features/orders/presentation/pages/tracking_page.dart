import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/services/road_route.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../../shared/widgets/rush_map.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/trip_stop.dart';
import '../providers/orders_providers.dart';
import '../widgets/change_dropoff_flow.dart';
import '../widgets/driver_card_sheet.dart';
import '../widgets/order_sheets.dart';
import '../widgets/order_widgets.dart';

part 'tracking_stops.dart';

/// Live tracking: real OSM map + adaptive polling (lighter on the server).
class TrackingPage extends ConsumerWidget {
  const TrackingPage({super.key, required this.orderId});

  final String orderId;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final reason = await showCancelOrderSheet(context);
    if (reason == null || !context.mounted) return;
    try {
      await ref.read(orderActionsProvider).cancel(orderId, reason);
      if (context.mounted) context.showSnackBar(l10n.orderCancelled);
    } on Object catch (e) {
      if (context.mounted) context.showSnackBar(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(orderProvider(orderId));
    final tracking = ref.watch(trackingProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.trackingTitle)),
      body: AsyncValueView<DeliveryOrder>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (o) {
          final info = tracking.valueOrNull;
          final status = info?.status ?? o.status;
          final driver = info?.driver ?? o.driver;
          // Standard orders share the driver with other orders, so the
          // customer sees the order status only — no live map or queue.
          if (o.firstStop.speed == DeliverySpeed.standard) {
            return _StatusOnlyView(
              order: o,
              status: status,
              driver: driver,
              onCancel: o.canCancel ? () => _cancel(context, ref) : null,
            );
          }
          // Waiting behind the driver's other orders: no live map yet.
          if (info?.queue case final queue?) {
            return _QueueView(
              queue: queue,
              driverName: driver?.name,
              onCancel: o.canCancel ? () => _cancel(context, ref) : null,
            );
          }
          final stop = o.firstStop;
          final dropoff = o.lastStop;
          final stops = info?.stops ?? const <TripStop>[];
          final next = info?.nextStop;

          final pickupPt = LatLng(stop.pickupLat, stop.pickupLng);
          final dropPt = LatLng(dropoff.dropoffLat, dropoff.dropoffLng);
          final riderPt = info?.riderLat == null || info?.riderLng == null
              ? null
              : LatLng(info!.riderLat!, info.riderLng!);

          final markers = <RushMapMarker>[
            if (stops.isEmpty) ...[
              RushMapMarker(
                point: pickupPt,
                icon: Icons.storefront_rounded,
                kind: MapMarkerKind.store,
              ),
              RushMapMarker(
                point: dropPt,
                icon: Icons.location_on_rounded,
                color: AppColors.primaryDark,
                kind: MapMarkerKind.person,
              ),
            ],
            for (final s in stops)
              RushMapMarker(
                point: LatLng(s.lat, s.lng),
                icon: s.isPickup
                    ? Icons.storefront_rounded
                    : Icons.location_on_rounded,
                color:
                    s == next ? AppColors.primaryDark : AppColors.primaryLight,
                kind: s.isPickup ? MapMarkerKind.store : MapMarkerKind.person,
              ),
            if (riderPt != null)
              RushMapMarker(
                point: riderPt,
                icon: Icons.navigation_rounded,
                kind: driver?.vehicle == VehicleType.car
                    ? MapMarkerKind.car
                    : MapMarkerKind.motorcycle,
                onTap: driver == null
                    ? null
                    : () => showDriverCard(context, driver),
              ),
          ];

          // Rider → every stop still to visit.
          final route = <LatLng>[
            if (riderPt != null) riderPt,
            for (final s in stops)
              if (!s.done) LatLng(s.lat, s.lng),
          ];

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              RushMap(
                height: 300,
                center: riderPt ?? pickupPt,
                zoom: 14,
                markers: markers,
                route: route.length >= 2
                    ? roadLine(ref, route)
                    : (status.isActive
                        ? roadLine(ref, [pickupPt, dropPt])
                        : const []),
                badge:
                    status.isActive ? l10n.trackingTitle : status.label(l10n),
              ),
              const SizedBox(height: 16),
              RushCard(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        status == OrderStatus.delivered
                            ? Icons.check_rounded
                            : Icons.two_wheeler_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _headline(l10n, status, next),
                            style: context.textTheme.titleMedium,
                          ),
                          if (next != null)
                            Text(
                              next.address,
                              style: context.textTheme.bodySmall,
                            ),
                          if (next != null && !next.isPickup)
                            Text(
                              l10n.deliveryCodeHint,
                              style: context.textTheme.bodySmall
                                  ?.copyWith(color: AppColors.primaryDeep),
                            ),
                          if (info?.etaMinutes != null &&
                              next != null &&
                              !next.isPickup)
                            Text(
                              '${l10n.arrivalEstimate}: ${l10n.minutesShort('${info!.etaMinutes}')}',
                              style: context.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    StatusChip(
                      label:
                          orderProgressLabel(l10n, status, next ?? o.nextStop),
                      color: status.color,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (driver != null)
                DriverCard(
                  driver: driver,
                  onCall: driver.phone.isEmpty
                      ? null
                      : () => launchUrl(Uri(scheme: 'tel', path: driver.phone)),
                )
              else
                const SizedBox.shrink(),
              const SizedBox(height: 16),
              if (stops.isEmpty)
                RushCard(
                  child: RouteSummary(
                    from: stop.pickupAddress,
                    to: dropoff.dropoffAddress,
                    maxLines: 2,
                  ),
                )
              else
                _StopsCard(stops: stops, next: next),
              if (o.canChangeDropoff) ...[
                const SizedBox(height: 16),
                ChangeDropoffButton(order: o),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: l10n.orderDetails,
                variant: RushButtonVariant.outlined,
                onPressed: () => context.push(RoutePaths.orderDetailPath(o.id)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Rush Standard: order status and timeline only (no live tracking).
class _StatusOnlyView extends StatelessWidget {
  const _StatusOnlyView({
    required this.order,
    required this.status,
    this.driver,
    this.onCancel,
  });

  final DeliveryOrder order;
  final OrderStatus status;
  final DriverInfo? driver;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = driver;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        RushCard(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  status.label(l10n),
                  style: context.textTheme.titleMedium,
                ),
              ),
              StatusChip(
                label: orderProgressLabel(l10n, status, order.nextStop),
                color: status.color,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        RushCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.orderTimeline, style: context.textTheme.titleMedium),
              const SizedBox(height: 14),
              OrderTimeline(order: order),
            ],
          ),
        ),
        if (d != null) ...[
          const SizedBox(height: 16),
          DriverCard(
            driver: d,
            onCall: d.phone.isEmpty
                ? null
                : () => launchUrl(Uri(scheme: 'tel', path: d.phone)),
          ),
        ],
        const SizedBox(height: 16),
        RushCard(
          child: RouteSummary(
            from: order.firstStop.pickupAddress,
            to: order.lastStop.dropoffAddress,
            maxLines: 2,
          ),
        ),
        if (order.canChangeDropoff) ...[
          const SizedBox(height: 16),
          ChangeDropoffButton(order: order),
        ],
        const SizedBox(height: 20),
        PrimaryButton(
          label: l10n.orderDetails,
          variant: RushButtonVariant.outlined,
          onPressed: () => context.push(RoutePaths.orderDetailPath(order.id)),
        ),
        if (onCancel != null) ...[
          const SizedBox(height: 12),
          PrimaryButton(
            label: l10n.cancelOrder,
            variant: RushButtonVariant.outlined,
            color: AppColors.error,
            onPressed: onCancel,
          ),
        ],
      ],
    );
  }
}

/// Shown while the order waits in the driver's queue.
class _QueueView extends StatelessWidget {
  const _QueueView({required this.queue, this.driverName, this.onCancel});

  /// Cancelling is allowed only while the order waits in the queue.
  final VoidCallback? onCancel;

  final QueueInfo queue;
  final String? driverName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
      children: [
        Center(
          child: Container(
            width: 132,
            height: 132,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.primary, width: 3),
            ),
            child: Text(
              l10n.queuePosition(queue.position),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.queueTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        if (driverName != null && driverName!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            driverName!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          l10n.queueAhead(queue.ahead),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.schedule_rounded, color: AppColors.primaryDark),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.queueStartsIn(queue.startsInMinutes),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.queueLiveSoon,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        if (onCancel != null) ...[
          const SizedBox(height: 24),
          PrimaryButton(
            label: l10n.cancelOrder,
            variant: RushButtonVariant.outlined,
            color: AppColors.error,
            onPressed: onCancel,
          ),
        ],
      ],
    );
  }
}
