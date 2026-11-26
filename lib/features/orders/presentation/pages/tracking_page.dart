import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/orders_providers.dart';
import '../widgets/order_widgets.dart';

/// Live tracking: map with rider, ETA, rider card (polls every 4 seconds).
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
          final rider = info?.riderLat == null || info?.riderLng == null
              ? null
              : MapPoint(info!.riderLat!, info.riderLng!);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              MapCanvas(
                height: 300,
                pickup: MapPoint(stop.pickupLat, stop.pickupLng),
                dropoff: MapPoint(dropoff.dropoffLat, dropoff.dropoffLng),
                rider: rider,
                routeProgress: info?.progress,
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
