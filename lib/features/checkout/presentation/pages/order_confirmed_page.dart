import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';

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
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: AsyncValueView<DeliveryOrder>(
            value: order,
            onRetry: () => ref.invalidate(orderProvider(orderId)),
            data: (o) {
              final receiver = o.stops.isNotEmpty
                  ? o.stops.first.receiverName
                  : '';
              final when = o.createdAt;
              final dateLabel = DateFormat('d MMM yyyy').format(when);
              final dateTimeLabel =
                  DateFormat('d MMM yyyy - HH:mm').format(when);
              final txn = 'TXN${o.id.replaceAll(RegExp(r'[^0-9A-Za-z]'), '').toUpperCase()}';

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        _RoundIcon(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => context.go(RoutePaths.home),
                        ),
                        const Spacer(),
                        _RoundIcon(
                          icon: Icons.headset_mic_outlined,
                          onTap: () => context.push(RoutePaths.support),
                        ),
                        const SizedBox(width: 8),
                        _RoundIcon(
                          icon: Icons.notifications_none_rounded,
                          onTap: () => context.push(RoutePaths.notifications),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      children: [
                        const SizedBox(height: 12),
                        Center(
                          child: Image.asset(
                            AssetPaths.paymentSuccess,
                            width: 180,
                            height: 140,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.check_circle_rounded,
                              size: 72,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.paymentSuccessful,
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.grey900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.paymentSuccessfulBody,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.grey500,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.grey200),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '#${o.id}',
                                          style: context.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (receiver.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            l10n.receivedBy(receiver),
                                            style: context.textTheme.bodySmall
                                                ?.copyWith(
                                              color: AppColors.grey600,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 2),
                                        Text(
                                          dateLabel,
                                          style: context.textTheme.bodySmall
                                              ?.copyWith(
                                            color: AppColors.grey500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Image.asset(
                                    AssetPaths.iconOrderBox,
                                    width: 48,
                                    height: 48,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 48,
                                      height: 48,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primarySoft,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.inventory_2_outlined,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      l10n.paidAmount,
                                      style:
                                          context.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDeep,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      context.money(o.total),
                                      style:
                                          context.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryDeep,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.grey200),
                          ),
                          child: Column(
                            children: [
                              _TxnRow(
                                asset: AssetPaths.iconPaymentCard,
                                fallbackIcon: Icons.credit_card_rounded,
                                label: l10n.paymentMethodLabel,
                                value: o.paymentMethod == PaymentMethod.cash
                                    ? l10n.cashLabel
                                    : l10n.payWithCard,
                              ),
                              const Divider(height: 1),
                              _TxnRow(
                                asset: AssetPaths.iconPaymentCalendar,
                                fallbackIcon: Icons.calendar_today_outlined,
                                label: l10n.paymentDateLabel,
                                value: dateTimeLabel,
                              ),
                              const Divider(height: 1),
                              _TxnRow(
                                asset: AssetPaths.iconPaymentReceipt,
                                fallbackIcon: Icons.description_outlined,
                                label: l10n.transactionIdLabel,
                                value: txn,
                                trailing: IconButton(
                                  tooltip: l10n.copy,
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: txn),
                                    );
                                    if (context.mounted) {
                                      context.showSnackBar(l10n.codeCopied);
                                    }
                                  },
                                  icon: Image.asset(
                                    AssetPaths.iconCopy,
                                    width: 18,
                                    height: 18,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                      color: AppColors.grey500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        PrimaryButton(
                          label: l10n.trackOrder,
                          onPressed: () => context
                              .pushReplacement(RoutePaths.trackingPath(o.id)),
                        ),
                        const SizedBox(height: 10),
                        PrimaryButton(
                          label: l10n.downloadReceipt,
                          icon: Icons.download_rounded,
                          variant: RushButtonVariant.outlined,
                          onPressed: () =>
                              context.showSnackBar(l10n.comingSoon),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: AppColors.grey800),
        ),
      ),
    );
  }
}

class _TxnRow extends StatelessWidget {
  const _TxnRow({
    required this.label,
    required this.value,
    this.icon,
    this.asset,
    this.fallbackIcon,
    this.trailing,
  });

  final IconData? icon;
  final String? asset;
  final IconData? fallbackIcon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          if (asset != null)
            Image.asset(
              asset!,
              width: 22,
              height: 22,
              errorBuilder: (_, __, ___) => Icon(
                fallbackIcon ?? Icons.circle,
                size: 20,
                color: AppColors.primary,
              ),
            )
          else
            Icon(icon ?? Icons.circle, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
