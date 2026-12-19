import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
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
    final reason = await showCancelOrderSheet(context, orderId: orderId);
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

    const grey = Color(0xFF737373);
    const deep = Color(0xFF245501);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: AsyncValueView<DeliveryOrder>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (o) {
          final locale = context.languageCode;
          final meta = [
            Formatters.dateTime(o.createdAt, locale),
            o.kind.title(l10n),
          ].join(' · ');
          final canTrack = o.status.isActive;
          return Stack(
            children: [
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  ColoredBox(
                    color: const Color(0xFFF8FBF6),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 40, 20, 40),
                        child: RushPageChrome(
                          overline: '#${o.id}',
                          title: l10n.orderDetails,
                          subtitle: meta,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoLine(
                          text: orderProgressLabel(l10n, o.status, o.nextStop),
                        ),
                        const SizedBox(height: 12),
                        if (o.driver != null && o.status.isActive) ...[
                          FigmaRiderContact(
                            driver: o.driver!,
                            onCall: o.driver!.phone.isEmpty
                                ? null
                                : () => launchUrl(
                                      Uri(scheme: 'tel', path: o.driver!.phone),
                                    ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        for (var i = 0; i < o.stops.length; i++) ...[
                          if (o.isMultiStop) ...[
                            Text(
                              l10n.stopN('${i + 1}'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF171717),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          OrderLegLine(
                            label: l10n.pickupCaps,
                            address: o.stops[i].pickupAddress,
                            dot: const Color(0xFF65A30D),
                          ),
                          const SizedBox(height: 14),
                          OrderLegLine(
                            label: l10n.dropoffCaps,
                            address: o.stops[i].dropoffAddress,
                            dot: deep,
                          ),
                          const SizedBox(height: 12),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFE5E7E2),
                          ),
                          const SizedBox(height: 12),
                          if ([
                            o.stops[i].packageSize,
                            o.stops[i].insideThePackage,
                            o.stops[i].storeName,
                          ].any((e) => e?.isNotEmpty ?? false)) ...[
                            Text(
                              [
                                o.stops[i].packageSize,
                                o.stops[i].insideThePackage,
                                o.stops[i].storeName,
                              ]
                                  .whereType<String>()
                                  .where((e) => e.isNotEmpty)
                                  .join(' · '),
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF171717),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (o.stops[i].shoppingRequest?.isNotEmpty ?? false) ...[
                            Text(
                              o.stops[i].shoppingRequest!,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: grey,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            '${l10n.receiverDetails}: ${o.stops[i].receiverName} · ${o.stops[i].receiverPhone}',
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: grey,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (o.distanceKm != null) ...[
                          Text(
                            l10n.distanceKm(Formatters.km(o.distanceKm!)),
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: grey,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5FAEE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.totalToPay,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF171717),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      o.paymentMethod == PaymentMethod.card
                                          ? l10n.payWithCard
                                          : l10n.payWithCash,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        height: 1.4,
                                        color: grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                context.money(o.total),
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w600,
                                  color: deep,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (o.canChangeDropoff) ...[
                          const SizedBox(height: 12),
                          ChangeDropoffButton(order: o),
                        ],
                        if (o.canCancel)
                          InkWell(
                            onTap: () => _cancel(context, ref),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: Color(0xFFE5E7E2)),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.cancelOrder,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.4,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF171717),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.cancelFreeBeforeRider,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.4,
                                            color: grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SvgPicture.asset(
                                    'assets/figma/circle_x.svg',
                                    width: 20,
                                    height: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        if (o.status == OrderStatus.delivered) ...[
                          PrimaryButton(
                            label: l10n.viewReceipt,
                            variant: RushButtonVariant.soft,
                            onPressed: () =>
                                context.push(RoutePaths.receiptPath(o.id)),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (o.canRate) ...[
                          PrimaryButton(
                            label: l10n.rateDelivery,
                            onPressed: () => _rate(context, ref),
                          ),
                          const SizedBox(height: 10),
                        ] else if (o.rating != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Center(
                              child: Text(
                                '${l10n.alreadyRated} · ${'★' * o.rating!}',
                                style: const TextStyle(color: deep),
                              ),
                            ),
                          ),
                        if (!o.status.isActive)
                          PrimaryButton(
                            label: l10n.reorder,
                            variant: RushButtonVariant.outlined,
                            onPressed: () => context
                                .push(RoutePaths.createOrderPath(o.serviceId)),
                          ),
                        SizedBox(height: canTrack ? 110 : 32),
                      ],
                    ),
                  ),
                ],
              ),
              if (canTrack)
                PositionedDirectional(
                  start: 20,
                  end: 20,
                  bottom: MediaQuery.paddingOf(context).bottom + 24,
                  child: PrimaryButton(
                    label: l10n.trackDelivery,
                    onPressed: () =>
                        context.push(RoutePaths.trackingPath(o.id)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5FAEE),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset('assets/figma/info_green.svg', width: 18, height: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF245501),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
