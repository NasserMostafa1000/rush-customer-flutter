part of 'order_widgets.dart';

class OrderLegLine extends StatelessWidget {
  const OrderLegLine({
    super.key,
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
          padding: const EdgeInsets.only(top: 2),
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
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
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF737373),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  height: 19 / 14,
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
      // While the rider heads to a pickup, say which one (1 of 2…), not a
      // generic "assigned"; the drop-off row only becomes current after.
      (
        OrderStatus.driverAssigned,
        order.status == OrderStatus.driverAssigned &&
                (order.nextStop?.isPickup ?? false)
            ? l10n.headingTo(tripStopLabel(l10n, order.nextStop!))
            : l10n.statusDriverAssigned,
      ),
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
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppColors.white,
                      )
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
                        fontWeight:
                            isCurrent ? FontWeight.w800 : FontWeight.w600,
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
                    if (driver.rating != null) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${driver.rating!.toStringAsFixed(1)} (${driver.ratingsCount})',
                        style: context.textTheme.labelMedium,
                      ),
                      const SizedBox(width: 8),
                    ] else ...[
                      Text(l10n.newDriver,
                          style: context.textTheme.labelMedium),
                      const SizedBox(width: 8),
                    ],
                    if (vehicle.isNotEmpty) ...[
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

/// Figma 17:699 — rider initials, name, rating · vehicle · plate, call.
class FigmaRiderContact extends StatelessWidget {
  const FigmaRiderContact({super.key, required this.driver, this.onCall});

  final DriverInfo driver;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parts = driver.name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final meta = [
      if (driver.rating != null) '★ ${driver.rating!.toStringAsFixed(1)}',
      driver.vehicle == VehicleType.car ? l10n.car : l10n.motorcycle,
      if (driver.plateNumber?.isNotEmpty ?? false) driver.plateNumber!,
    ].join(' · ');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5FAEE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              initials,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driver.name,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171717),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Color(0xFF737373),
                  ),
                ),
              ],
            ),
          ),
          if (onCall != null)
            GestureDetector(
              onTap: onCall,
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/figma/phone_call.svg',
                  width: 22,
                  height: 22,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma 17:708 — four milestones with 10px dots.
class FigmaMilestones extends StatelessWidget {
  const FigmaMilestones({super.key, required this.order, this.status});

  final DeliveryOrder order;
  final OrderStatus? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final st = status ?? order.status;
    final steps = [
      (OrderStatus.awaitingDriver, l10n.orderConfirmed),
      (OrderStatus.driverAssigned, l10n.statusDriverAssigned),
      (OrderStatus.pickedUp, l10n.statusPickedUp),
      (OrderStatus.delivered, l10n.statusDelivered),
    ];
    final cancelled = st == OrderStatus.cancelled;
    final current = cancelled ? -1 : st.timelineStep;
    DateTime? timeFor(OrderStatus s) {
      for (final e in order.timeline) {
        if (e.status == s) return e.occurredAt;
      }
      return null;
    }

    Widget row(String text, {required bool done, bool bold = false, Color? dot}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dot ??
                    (done ? const Color(0xFF65A30D) : const Color(0xFFE5E7E2)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                  color: done ? const Color(0xFF245501) : const Color(0xFF737373),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final locale = context.languageCode;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          () {
            final done = i <= current;
            final t = timeFor(steps[i].$1);
            final tail = done
                ? (t == null ? '' : ' · ${Formatters.time(t, locale)}')
                : ' · ${l10n.milestonePending}';
            return row(
              '${done ? '✓ ' : ''}${steps[i].$2}$tail',
              done: done,
              bold: i == current,
            );
          }(),
        if (cancelled)
          row(l10n.statusCancelled, done: true, bold: true, dot: AppColors.error),
      ],
    );
  }
}
