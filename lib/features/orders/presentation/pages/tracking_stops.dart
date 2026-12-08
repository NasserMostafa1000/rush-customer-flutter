part of 'tracking_page.dart';

String _stopLabel(AppLocalizations l10n, TripStop s) => s.isPickup
    ? (s.total > 1 ? l10n.stopPickupN(s.index, s.total) : l10n.stopPickup)
    : (s.total > 1 ? l10n.stopDropoffN(s.index, s.total) : l10n.stopDropoff);

/// "On the way to pickup", "On the way to drop-off 1 of 2 · Sara"…
String _headline(AppLocalizations l10n, OrderStatus status, TripStop? next) {
  if (next != null) {
    return '${l10n.headingTo(_stopLabel(l10n, next))} · ${next.name}';
  }
  return switch (status) {
    OrderStatus.delivered => l10n.statusDelivered,
    OrderStatus.cancelled => l10n.statusCancelled,
    OrderStatus.pickedUp => l10n.riderOnTheWay,
    OrderStatus.driverAssigned => l10n.statusDriverAssigned,
    OrderStatus.pendingPayment => l10n.statusPendingPayment,
    _ => l10n.searchingRider,
  };
}

/// Every pickup and drop-off: done, current or still to come.
class _StopsCard extends StatelessWidget {
  const _StopsCard({required this.stops, required this.next});

  final List<TripStop> stops;
  final TripStop? next;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      child: Column(
        children: [
          for (final s in stops)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    s.done
                        ? Icons.check_circle_rounded
                        : (s == next
                            ? Icons.navigation_rounded
                            : Icons.radio_button_unchecked_rounded),
                    size: 20,
                    color: s.done || s == next
                        ? AppColors.primary
                        : AppColors.grey400,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_stopLabel(l10n, s)} · ${s.name}',
                          style: TextStyle(
                            fontWeight:
                                s == next ? FontWeight.w800 : FontWeight.w600,
                            color: AppColors.grey900,
                          ),
                        ),
                        Text(s.address, style: context.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (s.doneAt != null)
                    Text(
                      Formatters.time(s.doneAt!, context.languageCode),
                      style: context.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
