import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../../shared/widgets/rush_map.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_widgets.dart';

/// Live tracking: real OSM map + adaptive polling (lighter on the server).
class TrackingPage extends ConsumerWidget {
  const TrackingPage({super.key, required this.orderId});

  final String orderId;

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
          final info = tracking.value;
          final status = info?.status ?? o.status;
          final driver = info?.driver ?? o.driver;
          final stop = o.firstStop;
          final dropoff = o.lastStop;

          final pickupPt = LatLng(stop.pickupLat, stop.pickupLng);
          final dropPt = LatLng(dropoff.dropoffLat, dropoff.dropoffLng);
          final riderPt = info?.riderLat == null || info?.riderLng == null
              ? null
              : LatLng(info!.riderLat!, info.riderLng!);

          final markers = <RushMapMarker>[
            RushMapMarker(
              point: pickupPt,
              icon: Icons.storefront_rounded,
            ),
            RushMapMarker(
              point: dropPt,
              icon: Icons.location_on_rounded,
              color: AppColors.primaryDark,
            ),
            if (riderPt != null)
              RushMapMarker(
                point: riderPt,
                icon: Icons.navigation_rounded,
              ),
          ];

          final route = <LatLng>[
            if (riderPt != null) riderPt,
            if (status == OrderStatus.pickedUp ||
                status == OrderStatus.delivered)
              dropPt
            else ...[
              pickupPt,
              dropPt,
            ],
          ];

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              RushMap(
                height: 300,
                center: riderPt ?? pickupPt,
                zoom: 14,
                markers: markers,
                route: route.length >= 2 ? route : [pickupPt, dropPt],
                badge: status == OrderStatus.delivered
                    ? 'Delivered'
                    : 'Live tracking',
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
                            switch (status) {
                              OrderStatus.delivered => l10n.statusDelivered,
                              OrderStatus.pickedUp => l10n.riderOnTheWay,
                              OrderStatus.driverAssigned =>
                                l10n.statusDriverAssigned,
                              _ => l10n.searchingRider,
                            },
                            style: context.textTheme.titleMedium,
                          ),
                          if (info?.etaMinutes != null &&
                              status != OrderStatus.delivered)
                            Text(
                              '${l10n.arrivalEstimate}: ${l10n.minutesShort('${info!.etaMinutes}')}',
                              style: context.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    StatusChip(label: status.label(l10n), color: status.color),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (driver != null)
                DriverCard(
                  driver: driver,
                  onCall: () => context.showSnackBar(l10n.callingNotAvailable),
                )
              else
                const SizedBox.shrink(),
              const SizedBox(height: 16),
              RushCard(
                child: RouteSummary(
                  from: stop.pickupAddress,
                  to: dropoff.dropoffAddress,
                  maxLines: 2,
                ),
              ),
              if (o.stops.length > 1) ...[
                const SizedBox(height: 12),
                RushCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < o.stops.length; i++) ...[
                        Text(
                          'Drop-off ${i + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDeep,
                            fontSize: 12,
                          ),
                        ),
                        Text(o.stops[i].dropoffAddress),
                        if (i < o.stops.length - 1) const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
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
