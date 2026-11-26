import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/payment_card.dart';
import '../providers/payments_providers.dart';

/// Payments & wallet: Rush points, invite code, saved cards, recent payments.
class PaymentsPage extends ConsumerWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final cards = ref.watch(cardsProvider);
    final history = ref.watch(
      ordersListProvider((scope: OrderScope.history, search: '')),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentsWallet)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded, color: AppColors.white, size: 44),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.rushPoints,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      Text(
                        l10n.pointsCount('${user?.loyaltyPoints ?? 0}'),
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      Text(
                        l10n.pointsWorth(context.money(user?.loyaltyValue ?? 0)),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (user?.inviteCode != null) ...[
            const SizedBox(height: 16),
            RushCard(
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard_rounded, color: AppColors.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.inviteFriends, style: context.textTheme.titleSmall),
                        Text(l10n.inviteBody, style: context.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          '${l10n.yourCode}: ${user!.inviteCode}',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.copy,
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: user.inviteCode!));
                      if (context.mounted) context.showSnackBar(l10n.codeCopied);
                    },
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          SectionHeader(
            title: l10n.savedCards,
            actionLabel: l10n.addCard,
            onAction: () => context.push(RoutePaths.addCard),
          ),
          const SizedBox(height: 12),
          AsyncValueView<List<PaymentCard>>(
            value: cards,
            onRetry: () => ref.invalidate(cardsProvider),
            data: (list) => Column(
              children: [
                for (final c in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CardTile(card: c),
                  ),
                RushCard(
                  radius: 16,
                  child: Row(
                    children: [
                      const Icon(Icons.payments_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.cashLabel,
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: l10n.transactions),
          const SizedBox(height: 12),
          history.when(
            data: (orders) {
              final paid = orders
                  .where((o) => o.status == OrderStatus.delivered)
                  .take(6)
                  .toList();
              if (paid.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(l10n.noTransactions)),
                );
              }
              return Column(
                children: [
                  for (final o in paid)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RushCard(
                        onTap: () => context.push(RoutePaths.receiptPath(o.id)),
                        radius: 16,
                        child: Row(
                          children: [
                            Icon(o.kind.icon, color: AppColors.primary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    o.kind.title(l10n),
                                    style: context.textTheme.titleSmall,
                                  ),
                                  Text(
                                    Formatters.dateTime(
                                      o.deliveredAt ?? o.createdAt,
                                      context.languageCode,
                                    ),
                                    style: context.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              context.money(o.total),
                              style: context.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => Text(l10n.errorGeneric),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.card});

  final PaymentCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return RushCard(
      radius: 16,
      color: card.isDefault ? AppColors.primarySoft : null,
      borderColor: card.isDefault ? AppColors.primary : null,
      child: Row(
        children: [
          const Icon(Icons.credit_card_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${card.brand} •••• ${card.last4}',
                  style: context.textTheme.titleSmall,
                ),
                Text(card.expiry, style: context.textTheme.bodySmall),
              ],
            ),
          ),
          if (card.isDefault)
            StatusChip(label: l10n.defaultMethod, color: AppColors.primary)
          else
            PopupMenuButton<String>(
              onSelected: (v) {
                final notifier = ref.read(cardsProvider.notifier);
                if (v == 'default') {
                  notifier.makeDefault(card.id);
                } else {
                  notifier.remove(card.id);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'default', child: Text(l10n.makeDefault)),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
            ),
        ],
      ),
    );
  }
}
