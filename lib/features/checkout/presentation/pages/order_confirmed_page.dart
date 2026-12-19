import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../payments/data/open_receipt.dart';

part 'order_confirmed_rows.dart';

/// Figma screen 9 — payment / order success receipt.
class OrderConfirmedPage extends ConsumerWidget {
  const OrderConfirmedPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(orderProvider(orderId));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(RoutePaths.home);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FBF7),
        body: SafeArea(
          child: AsyncValueView<DeliveryOrder>(
            value: order,
            onRetry: () => ref.invalidate(orderProvider(orderId)),
            data: (o) {
              final receiver =
                  o.stops.isNotEmpty ? o.stops.first.receiverName : '';
              final when = o.createdAt;
              final dateLabel = DateFormat('d MMM yyyy').format(when);
              final dateTimeLabel =
                  DateFormat('d MMM yyyy - HH:mm').format(when);
              final txn =
                  'TXN${o.id.replaceAll(RegExp(r'[^0-9A-Za-z]'), '').toUpperCase()}';

              const card = BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.all(Radius.circular(20)),
                border: Border.fromBorderSide(
                  BorderSide(color: Color(0xFFE9EEE4), width: 0.8),
                ),
              );
              const rowDivider = Padding(
                padding: EdgeInsetsDirectional.only(start: 28),
                child: Divider(
                  height: 1,
                  thickness: 0.6,
                  color: Color(0xFFE9EEE4),
                ),
              );
              const value = TextStyle(
                color: Color(0xFF222222),
                fontSize: 12.3,
                fontWeight: FontWeight.w600,
                height: 1.35,
              );

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(21, 8, 21, 0),
                    child: Row(
                      children: [
                        FigmaRoundIcon(
                          asset: FigmaIcons.arrowLeft,
                          size: 35,
                          flipInRtl: true,
                          onTap: () => context.go(RoutePaths.home),
                        ),
                        const Spacer(),
                        const FigmaHeaderActions(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        const Center(child: _SuccessArt()),
                        const SizedBox(height: 10),
                        Text(
                          l10n.paymentSuccessful,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF062509),
                            fontSize: 25.3,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Center(
                          child: SizedBox(
                            width: 300,
                            child: Text(
                              l10n.paymentSuccessfulBody,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF646464),
                                fontSize: 14.5,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.fromLTRB(15, 14, 13, 13),
                          decoration: card,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 65,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF3F9EB),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: SizedBox(
                                      width: 35,
                                      height: 35,
                                      child: Stack(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/figma/pay_package.svg',
                                            width: 35,
                                            height: 35,
                                          ),
                                          Positioned(
                                            left: 21.35,
                                            top: 22.05,
                                            child: SvgPicture.asset(
                                              'assets/figma/pay_check.svg',
                                              width: 13.65,
                                              height: 12.95,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '#${o.id}',
                                          style: const TextStyle(
                                            color: Color(0xFF171717),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            height: 1.35,
                                          ),
                                        ),
                                        if (receiver.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            l10n.receivedBy(receiver),
                                            style: const TextStyle(
                                              color: Color(0xFF3F6237),
                                              fontSize: 12.4,
                                              fontWeight: FontWeight.w500,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 4),
                                        Text(
                                          dateLabel,
                                          style: const TextStyle(
                                            color: Color(0xFF777777),
                                            fontSize: 11.5,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                height: 42,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF2F8E9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      l10n.paidAmount,
                                      style: const TextStyle(
                                        color: Color(0xFF171717),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      context.money(o.total),
                                      style: const TextStyle(
                                        color: Color(0xFF2A5B17),
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.fromLTRB(18, 4, 12, 4),
                          decoration: card,
                          child: Column(
                            children: [
                              _TxnRow(
                                icon: 'assets/figma/card_row.svg',
                                label: l10n.paymentMethodLabel,
                                value: Container(
                                  height: 27,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5EE),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SvgPicture.asset(
                                        'assets/figma/card_small.svg',
                                        width: 15,
                                        height: 15,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        o.paymentMethod == PaymentMethod.cash
                                            ? l10n.cashLabel
                                            : l10n.payWithCard,
                                        style: const TextStyle(
                                          color: Color(0xFF222222),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              rowDivider,
                              _TxnRow(
                                icon: 'assets/figma/pay_calendar.svg',
                                label: l10n.paymentDateLabel,
                                value: Text(dateTimeLabel, style: value),
                              ),
                              rowDivider,
                              _TxnRow(
                                icon: 'assets/figma/receipt_text.svg',
                                label: l10n.transactionIdLabel,
                                value: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(txn, style: value),
                                    const SizedBox(width: 10),
                                    InkWell(
                                      onTap: () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: txn),
                                        );
                                        if (context.mounted) {
                                          context.showSnackBar(l10n.codeCopied);
                                        }
                                      },
                                      child: SvgPicture.asset(
                                        'assets/figma/copy.svg',
                                        width: 18,
                                        height: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 56,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: const StadiumBorder(),
                              textStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['Tajawal'],
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            onPressed: () => context
                                .pushReplacement(RoutePaths.trackingPath(o.id)),
                            child: Text(l10n.trackOrder),
                          ),
                        ),
                        const SizedBox(height: 11),
                        SizedBox(
                          height: 43,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF36572C),
                              shape: const StadiumBorder(),
                              side: const BorderSide(
                                color: Color(0xFF3B5637),
                                width: 1.1,
                              ),
                              textStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: ['Tajawal'],
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () =>
                                openOrderReceipt(context, ref, o.id),
                            icon: SvgPicture.asset(
                              'assets/figma/download.svg',
                              width: 19,
                              height: 19,
                            ),
                            label: Text(l10n.downloadReceipt),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _BottomPill(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Figma illustration (161:2586): 233.5×179.7 crop of the shared artwork.
class _SuccessArt extends StatelessWidget {
  const _SuccessArt();

  @override
  Widget build(BuildContext context) {
    const w = 233.5;
    const h = 179.7;
    return ClipRect(
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -0.3333 * w,
              top: -0.4427 * h,
              width: 1.6706 * w,
              height: 4.6972 * h,
              child: Image.asset(
                'assets/figma/pay_success.png',
                fit: BoxFit.fill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
