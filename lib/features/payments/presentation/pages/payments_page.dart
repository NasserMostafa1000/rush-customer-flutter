import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../providers/wallet_providers.dart';

/// My Wallet (Rush 4 · About RUSH 1): balance + money history.
class PaymentsPage extends ConsumerWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final wallet = ref.watch(walletProvider).valueOrNull;
    final orders = ref
            .watch(ordersListProvider((scope: OrderScope.history, search: '')))
            .valueOrNull ??
        const <DeliveryOrder>[];
    final top = MediaQuery.paddingOf(context).top;
    final balance = wallet?.available ?? user?.walletBalance ?? 0;

    // Paid deliveries (money out) and balance movements (money in / out).
    final rows = <_MoneyRow>[
      for (final o in orders.where((o) => o.status == OrderStatus.delivered))
        _MoneyRow(
          orderId: o.id,
          at: o.deliveredAt ?? o.createdAt,
          amount: -o.total,
        ),
      for (final e in wallet?.entries ?? const <WalletEntry>[])
        _MoneyRow(orderId: e.orderId, at: e.createdAt, amount: e.amount),
    ]..sort(
        (a, b) => (b.at ?? DateTime(2000)).compareTo(a.at ?? DateTime(2000)),
      );

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: RefreshIndicator(
        onRefresh: () async {
          ref
            ..invalidate(walletProvider)
            ..invalidate(
              ordersListProvider((scope: OrderScope.history, search: '')),
            );
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
          children: [
            RushPageChrome(title: l10n.myWalletTitle, unread: unread),
            const SizedBox(height: 18),
            _BalanceCard(amount: context.money(balance)),
            const SizedBox(height: 24),
            Text(
              l10n.historyOrders,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: AppColors.grey900,
              ),
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    l10n.noTransactions,
                    style: const TextStyle(color: AppColors.grey500),
                  ),
                ),
              ),
            for (final r in rows.take(30))
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryTile(row: r),
              ),
          ],
        ),
      ),
    );
  }
}

class _MoneyRow {
  const _MoneyRow({
    required this.orderId,
    required this.at,
    required this.amount,
  });

  final String? orderId;
  final DateTime? at;
  final double amount;
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 112,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 12, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E5A3A), Color(0xFF1F8A52)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.availableBalance,
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    amount,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 84,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFF8BC34A),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.white,
              size: 44,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.row});

  final _MoneyRow row;

  @override
  Widget build(BuildContext context) {
    final positive = row.amount > 0;
    final money = context.money(row.amount.abs());
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: row.orderId == null
            ? null
            : () => context.push(RoutePaths.receiptPath(row.orderId!)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery- #${row.orderId ?? '—'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.grey900,
                      ),
                    ),
                    if (row.at != null)
                      Text(
                        Formatters.dateTime(row.at!, context.languageCode),
                        style: const TextStyle(
                          color: AppColors.grey500,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                positive ? '+$money' : '-$money',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: positive ? AppColors.primary : AppColors.grey900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
