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
import '../../../../shared/widgets/figma_icons.dart';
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
    final reason = await showCancelOrderSheet(context, orderId: orderId);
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
      backgroundColor: Colors.white,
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
            return _BackFrame(child: _StatusOnlyView(
              order: o,
              status: status,
              driver: driver,
              onCancel: o.canCancel ? () => _cancel(context, ref) : null,
            ));
          }
          // Waiting behind the driver's other orders: no live map yet.
          if (info?.queue case final queue?) {
            return _BackFrame(
              child: _QueueView(
                queue: queue,
                driverName: driver?.name,
                onCancel: o.canCancel ? () => _cancel(context, ref) : null,
              ),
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

          final pickedUp = status == OrderStatus.pickedUp ||
              status == OrderStatus.delivered;
          final sub = status == OrderStatus.delivered
              ? status.label(l10n)
              : pickedUp
                  ? (info?.etaMinutes != null
                      ? '${l10n.arrivalEstimate}: ${l10n.minutesShort('${info!.etaMinutes}')}'
                      : orderProgressLabel(l10n, status, next ?? o.nextStop))
                  : '${l10n.pickupInMinutes} · ${l10n.parcelReadyHint}';

          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  Stack(
                    children: [
                      RushMap(
                        height: 222,
                        center: riderPt ?? pickupPt,
                        zoom: 14,
                        markers: markers,
                        route: route.length >= 2
                            ? roadLine(ref, route)
                            : (status.isActive
                                ? roadLine(ref, [pickupPt, dropPt])
                                : const []),
                      ),
                      PositionedDirectional(
                        top: MediaQuery.paddingOf(context).top + 26,
                        start: 20,
                        child: FigmaRoundIcon(
                          asset: 'assets/figma/arrow_left.svg',
                          size: 42,
                          flipInRtl: true,
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go(RoutePaths.orders),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _headline(l10n, status, next),
                          style: const TextStyle(
                            fontSize: 24,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF171717),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sub,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF737373),
                          ),
                        ),
                        if (next != null && !next.isPickup) ...[
                          const SizedBox(height: 4),
                          Text(
                            l10n.deliveryCodeHint,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: Color(0xFF245501),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        if (driver != null) ...[
                          FigmaRiderContact(
                            driver: driver,
                            onCall: driver.phone.isEmpty
                                ? null
                                : () => launchUrl(
                                      Uri(scheme: 'tel', path: driver.phone),
                                    ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        FigmaMilestones(order: o, status: status),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE5E7E2),
                        ),
                        const SizedBox(height: 10),
                        if (stops.isEmpty) ...[
                          OrderLegLine(
                            label: l10n.pickupCaps,
                            address: stop.pickupAddress,
                            dot: const Color(0xFF65A30D),
                          ),
                          const SizedBox(height: 14),
                          OrderLegLine(
                            label: l10n.dropoffCaps,
                            address: dropoff.dropoffAddress,
                            dot: const Color(0xFF245501),
                          ),
                        ] else
                          _StopsCard(stops: stops, next: next),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${o.id}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF737373),
                                ),
                              ),
                            ),
                            Text(
                              context.money(o.total),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF245501),
                              ),
                            ),
                          ],
                        ),
                        if (o.canChangeDropoff) ...[
                          const SizedBox(height: 16),
                          ChangeDropoffButton(order: o),
                        ],
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ],
              ),
              PositionedDirectional(
                start: 20,
                end: 20,
                bottom: MediaQuery.paddingOf(context).bottom + 24,
                child: PrimaryButton(
                  label: l10n.viewOrderDetails,
                  onPressed: () =>
                      context.push(RoutePaths.orderDetailPath(o.id)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Back button above the views that have no map header.
class _BackFrame extends StatelessWidget {
  const _BackFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FigmaRoundIcon(
                asset: 'assets/figma/arrow_left.svg',
                size: 42,
                flipInRtl: true,
                onTap: () => context.canPop()
                    ? context.pop()
                    : context.go(RoutePaths.orders),
              ),
            ),
          ),
          Expanded(child: child),
        ],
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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          status.label(l10n),
          style: const TextStyle(
            fontSize: 24,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          orderProgressLabel(l10n, status, order.nextStop),
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Color(0xFF737373),
          ),
        ),
        const SizedBox(height: 22),
        if (d != null) ...[
          FigmaRiderContact(
            driver: d,
            onCall: d.phone.isEmpty
                ? null
                : () => launchUrl(Uri(scheme: 'tel', path: d.phone)),
          ),
          const SizedBox(height: 10),
        ],
        FigmaMilestones(order: order, status: status),
        const Divider(height: 1, thickness: 1, color: Color(0xFFE5E7E2)),
        const SizedBox(height: 10),
        OrderLegLine(
          label: l10n.pickupCaps,
          address: order.firstStop.pickupAddress,
          dot: const Color(0xFF65A30D),
        ),
        const SizedBox(height: 14),
        OrderLegLine(
          label: l10n.dropoffCaps,
          address: order.lastStop.dropoffAddress,
          dot: const Color(0xFF245501),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                '#${order.id}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF737373)),
              ),
            ),
            Text(
              context.money(order.total),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF245501),
              ),
            ),
          ],
        ),
        if (order.canChangeDropoff) ...[
          const SizedBox(height: 16),
          ChangeDropoffButton(order: order),
        ],
        const SizedBox(height: 28),
        PrimaryButton(
          label: l10n.viewOrderDetails,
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
