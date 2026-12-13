import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';

/// Opened by tapping the moving vehicle on the tracking map.
Future<void> showDriverCard(BuildContext context, DriverInfo driver) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => _DriverCard(driver: driver),
  );
}

class _DriverCard extends StatelessWidget {
  const _DriverCard({required this.driver});

  final DriverInfo driver;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rating = driver.rating;
    final vehicle = driver.vehicle == VehicleType.car
        ? l10n.car
        : l10n.motorcycle;
    final details = [
      vehicle,
      if ((driver.vehicleModel ?? '').isNotEmpty) driver.vehicleModel!,
      if ((driver.vehicleColor ?? '').isNotEmpty) driver.vehicleColor!,
      if ((driver.plateNumber ?? '').isNotEmpty) driver.plateNumber!,
    ].join(' · ');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.yourDriver,
              style: const TextStyle(color: AppColors.grey500),
            ),
            const SizedBox(height: 12),
            UserAvatar(name: driver.name, url: driver.photoUrl, size: 88),
            const SizedBox(height: 12),
            Text(
              driver.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFB300)),
                const SizedBox(width: 4),
                Text(
                  rating == null
                      ? l10n.noRatingsYet
                      : '${rating.toStringAsFixed(1)} · '
                          '${l10n.ratingsCountLabel(driver.ratingsCount)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              details,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grey500),
            ),
          ],
        ),
      ),
    );
  }
}
