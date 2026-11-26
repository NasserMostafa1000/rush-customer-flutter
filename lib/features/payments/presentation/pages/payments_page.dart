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
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../domain/entities/payment_card.dart';
import '../providers/payments_providers.dart';

/// My Wallet + Loyalty (Rush 4 About-1 / About-2) and cards.
class PaymentsPage extends ConsumerWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final cards = ref.watch(cardsProvider);
    final history = ref.watch(
      ordersListProvider((scope: OrderScope.history, search: '')),
    );
    final top = MediaQuery.paddingOf(context).top;
    final points = user?.loyaltyPoints ?? 0;
    final toPlatinum = (2000 - points).clamp(0, 2000);

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.myWalletTitle,
            subtitle: l10n.paymentsWallet,
            unread: unread,
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.availableBalance,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.money(user?.loyaltyValue ?? 0),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.grey200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.loyaltyPointTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.grey900,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '$points',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.yourPoints.toLowerCase(),
                      style: const TextStyle(color: AppColors.grey500),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.goldMember,
                        style: const TextStyle(
                          color: AppColors.primaryDeep,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.keepGoingPoints('$toPlatinum'),
                  style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (points / 2000).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppColors.grey200,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$points / 2,000',
                  style: const TextStyle(color: AppColors.grey400, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Text(
                l10n.redeemYourPoints,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.grey900,
                ),
              ),
              const Spacer(),
              Text(
                l10n.seeAllRewards,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _RewardCard(
                  title: l10n.aed10Off,
                  body: l10n.forOrdersAbove50,
                  action: l10n.redeemPts('500'),
                  onTap: () => context.showSnackBar(l10n.comingSoon),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RewardCard(
                  title: l10n.freeDeliveryReward,
                  body: l10n.onYourNextOrder,
                  action: l10n.redeemPts('800'),
                  onTap: () => context.showSnackBar(l10n.comingSoon),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                l10n.pointsHistory,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.grey900,
                ),
              ),
              const Spacer(),
              Text(
                l10n.seeAll,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _PointsHistoryRow(
            dateLabel: 'Nov 8, 2026',
            label: l10n.rewardRedemption,
            detail: 'Order #R45821',
            pointsLabel: '- 500 Pts',
            positive: false,
          ),
          const SizedBox(height: 8),
          const _PointsHistoryRow(
            dateLabel: 'Nov 7, 2026',
            label: 'Order #R45790',
            pointsLabel: '+ 100 Pts',
            positive: true,
          ),
          const SizedBox(height: 8),
          const _PointsHistoryRow(
            dateLabel: 'Nov 5, 2026',
            label: 'Order #R45710',
            pointsLabel: '+ 80 Pts',
            positive: true,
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
          const SizedBox(height: 22),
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
          const SizedBox(height: 22),
          Text(
            l10n.historyOrders,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.grey900,
            ),
          ),
          const SizedBox(height: 12),
          history.when(
            data: (orders) {
              final paid = orders
                  .where((o) => o.status == OrderStatus.delivered)
                  .take(8)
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.grey200),
                        ),
                        child: InkWell(
                          onTap: () => context.push(RoutePaths.receiptPath(o.id)),
                          child: Row(
                            children: [
                              const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Delivery- #${o.id}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      Formatters.dateTime(
                                        o.deliveredAt ?? o.createdAt,
                                        context.languageCode,
                                      ),
                                      style: const TextStyle(
                                        color: AppColors.grey500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '-${context.money(o.total)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.grey700,
                                ),
                              ),
                            ],
                          ),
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

class _PointsHistoryRow extends StatelessWidget {
  const _PointsHistoryRow({
    required this.dateLabel,
    required this.label,
    required this.pointsLabel,
    required this.positive,
    this.detail,
  });

  final String dateLabel;
  final String label;
  final String? detail;
  final String pointsLabel;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.grey900,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail!,
                    style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                  ),
              ],
            ),
          ),
          Text(
            pointsLabel,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: positive ? AppColors.primary : AppColors.grey700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({
    required this.title,
    required this.body,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String body;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(color: AppColors.grey500, fontSize: 11, height: 1.3),
              ),
              const SizedBox(height: 10),
              Text(
                action,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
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
