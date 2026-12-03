import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/domain/entities/app_user.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../domain/entities/loyalty_history.dart';
import '../../domain/entities/payment_card.dart';
import '../providers/loyalty_providers.dart';
import '../providers/payments_providers.dart';

part 'loyalty_history_section.dart';
part 'wallet_rewards.dart';
part 'wallet_summary.dart';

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
    final loyalty = ref.watch(loyaltyHistoryProvider).asData?.value;
    final points = loyalty?.balance ?? user?.loyaltyPoints ?? 0;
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
          ..._walletSummary(context, user, points, toPlatinum),
          const SizedBox(height: 18),
          ..._rewardsAndHistory(context),
          if (user?.inviteCode != null) ...[
            const SizedBox(height: 16),
            _inviteCard(context, user!, loyalty?.invites.link),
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
                      const Icon(
                        Icons.payments_rounded,
                        color: AppColors.primary,
                      ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.grey200),
                        ),
                        child: InkWell(
                          onTap: () =>
                              context.push(RoutePaths.receiptPath(o.id)),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                color: AppColors.primary,
                              ),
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
                  style:
                      const TextStyle(color: AppColors.grey500, fontSize: 12),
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
                    style:
                        const TextStyle(color: AppColors.grey500, fontSize: 12),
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
