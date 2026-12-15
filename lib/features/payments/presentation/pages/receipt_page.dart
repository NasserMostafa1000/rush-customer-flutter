import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';

/// Payment successful / receipt for an order.
class ReceiptPage extends ConsumerWidget {
  const ReceiptPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final order = ref.watch(orderProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.receiptTitle)),
      body: AsyncValueView<DeliveryOrder>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(orderId)),
        data: (o) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 54,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                o.paidAt != null ? l10n.paymentSuccessful : l10n.receiptTitle,
                style: context.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                context.money(o.total),
                style: context.textTheme.headlineMedium?.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 24),
            RushCard(
              child: Column(
                children: [
                  SummaryRow(
                    label: l10n.transactionNumber,
                    value: o.transactionId ?? 'TX-${o.id}',
                  ),
                  SummaryRow(label: l10n.orderIdLabel, value: o.id),
                  SummaryRow(
                    label: l10n.paidAt,
                    value: Formatters.dateTime(
                      o.paidAt ?? o.deliveredAt ?? o.createdAt,
                      context.languageCode,
                    ),
                  ),
                  SummaryRow(
                    label: l10n.paymentMethod,
                    value: o.paymentMethod == PaymentMethod.card
                        ? l10n.payWithCard
                        : l10n.payWithCash,
                  ),
                  SummaryRow(
                    label: l10n.stepDelivery,
                    value: o.kind.title(l10n),
                  ),
                  const Divider(height: 20),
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
                  const Divider(height: 20),
                  SummaryRow(
                    label: l10n.totalToPay,
                    value: context.money(o.total),
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l10n.downloadReceipt,
              icon: Icons.download_rounded,
              onPressed: () => _openReceipt(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the printable receipt (logo, payer, payment status) in the
  /// browser, where it can be saved as PDF or shared.
  Future<void> _openReceipt(BuildContext context, WidgetRef ref) async {
    try {
      final res = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(ApiConstants.orderReceipt(orderId));
      final data = res.data ?? const {};
      final receipt =
          (data['receipt'] ?? (data['data'] as Map?)?['receipt']) as Map?;
      final url = (receipt?['download'] as Map?)?['url'] as String?;
      if (url == null) throw StateError('no url');
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) context.showSnackBar(context.l10n.errorGeneric);
    }
  }
}
