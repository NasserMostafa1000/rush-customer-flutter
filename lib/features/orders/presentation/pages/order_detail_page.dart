import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../domain/entities/delivery_order.dart';
import '../providers/orders_providers.dart';
import '../widgets/change_dropoff_flow.dart';
import '../widgets/order_sheets.dart';
import '../widgets/order_widgets.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});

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

  Future<void> _rate(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await showRateOrderSheet(context);
    if (result == null || !context.mounted) return;
    try {
      await ref
          .read(orderActionsProvider)
          .rate(orderId, result.rating, result.comment);
      if (context.mounted) context.showSnackBar(l10n.thanksForRating);
    } on Object catch (e) {
      if (context.mounted) context.showSnackBar(e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(orderProvider(orderId));
    // Live while active: the poll reloads this order when the trip moves.
    if (order.valueOrNull?.status.isActive ?? false) {
      ref.watch(trackingProvider(orderId));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.orderDetails)),
      body: AsyncValueView<DeliveryOrder>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (o) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.kind.title(l10n),
                        style: context.textTheme.titleLarge,
                      ),
                      Text(
                        '${l10n.orderIdLabel} ${o.id}',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusChip(
                  label: orderProgressLabel(l10n, o.status, o.nextStop),
                  color: o.status.color,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (o.status.isActive && o.driver != null) ...[
              PrimaryButton(
                label: l10n.trackOrder,
                icon: Icons.navigation_rounded,
                onPressed: () => context.push(RoutePaths.trackingPath(o.id)),
              ),
              const SizedBox(height: 16),
              DriverCard(
                driver: o.driver!,
                onCall: o.driver!.phone.isEmpty
                    ? null
                    : () =>
                        launchUrl(Uri(scheme: 'tel', path: o.driver!.phone)),
              ),
              const SizedBox(height: 16),
            ],
            if (o.canChangeDropoff) ...[
              ChangeDropoffButton(order: o),
              const SizedBox(height: 16),
            ],
            RushCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.orderTimeline,
                    style: context.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  OrderTimeline(order: o),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RushCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < o.stops.length; i++) ...[
                    if (o.isMultiStop) ...[
                      Text(
                        l10n.stopN('${i + 1}'),
                        style: context.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                    RouteSummary(
                      from: o.stops[i].pickupAddress,
                      to: o.stops[i].dropoffAddress,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    if (o.stops[i].storeName?.isNotEmpty ?? false)
                      SummaryRow(
                        label: l10n.storeName,
                        value: o.stops[i].storeName!,
                      ),
                    if (o.stops[i].shoppingRequest?.isNotEmpty ?? false)
                      SummaryRow(
                        label: l10n.shoppingRequest,
                        value: o.stops[i].shoppingRequest!,
                      ),
                    if (o.stops[i].insideThePackage?.isNotEmpty ?? false)
                      SummaryRow(
                        label: l10n.whatsInside,
                        value: o.stops[i].insideThePackage!,
                      ),
                    SummaryRow(
                      label: l10n.receiverDetails,
                      value:
                          '${o.stops[i].receiverName} · ${o.stops[i].receiverPhone}',
                    ),
                    if (i != o.stops.length - 1) const Divider(height: 24),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            RushCard(
              color: AppColors.primarySoft,
              borderColor: AppColors.primaryTint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.costSummary, style: context.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (o.distanceKm != null)
                    SummaryRow(
                      label: l10n.distanceLabel,
                      value: l10n.distanceKm(Formatters.km(o.distanceKm!)),
                    ),
                  SummaryRow(
                    label: l10n.stepDelivery,
                    value: context.money(o.subtotal),
                  ),
                  if (o.discount > 0)
                    SummaryRow(
                      label: l10n.discountLabel,
                      value: '- ${context.money(o.discount)}',
                      valueColor: AppColors.success,
                    ),
                  if (o.tip > 0)
                    SummaryRow(
                      label: l10n.tipLabel,
                      value: context.money(o.tip),
                    ),
                  SummaryRow(
                    label: l10n.paymentMethod,
                    value: o.paymentMethod == PaymentMethod.card
                        ? l10n.payWithCard
                        : l10n.payWithCash,
                  ),
                  const Divider(height: 20),
                  SummaryRow(
                    label: l10n.totalToPay,
                    value: context.money(o.total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (o.status == OrderStatus.delivered) ...[
              PrimaryButton(
                label: l10n.viewReceipt,
                icon: Icons.receipt_long_rounded,
                variant: RushButtonVariant.soft,
                onPressed: () => context.push(RoutePaths.receiptPath(o.id)),
              ),
              const SizedBox(height: 10),
            ],
            if (o.canRate) ...[
              PrimaryButton(
                label: l10n.rateDelivery,
                icon: Icons.star_rounded,
                onPressed: () => _rate(context, ref),
              ),
              const SizedBox(height: 10),
            ] else if (o.rating != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Center(
                  child: Text(
                    '${l10n.alreadyRated} · ${'★' * o.rating!}',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: AppColors.secondaryDark,
                    ),
                  ),
                ),
              ),
            if (o.canCancel) ...[
              PrimaryButton(
                label: l10n.cancelOrder,
                variant: RushButtonVariant.outlined,
                color: AppColors.error,
                onPressed: () => _cancel(context, ref),
              ),
              const SizedBox(height: 10),
            ],
            if (!o.status.isActive)
              PrimaryButton(
                label: l10n.reorder,
                icon: Icons.replay_rounded,
                variant: RushButtonVariant.outlined,
                onPressed: () =>
                    context.push(RoutePaths.createOrderPath(o.serviceId)),
              ),
            TextButton.icon(
              onPressed: () => context.push(RoutePaths.createTicket),
              icon: const Icon(Icons.support_agent_rounded),
              label: Text(l10n.needHelp),
            ),
          ],
        ),
      ),
    );
  }
}
