part of 'payments_page.dart';

/// Invite goal set by the admin, followed by the real points history.
class _LoyaltyHistorySection extends ConsumerWidget {
  const _LoyaltyHistorySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pointsHistory,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.grey900,
          ),
        ),
        const SizedBox(height: 10),
        AsyncValueView<LoyaltyHistory?>(
          value: ref.watch(loyaltyHistoryProvider),
          onRetry: () => ref.invalidate(loyaltyHistoryProvider),
          data: (history) => _content(context, history),
        ),
      ],
    );
  }

  Widget _content(BuildContext context, LoyaltyHistory? history) {
    final l10n = context.l10n;
    final transactions = history?.transactions ?? const <LoyaltyTransaction>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (history != null && history.invites.isActive)
          _InviteGoalTile(goal: history.invites),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l10n.noPointsYet,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.grey500),
            ),
          ),
        for (final t in transactions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _PointsHistoryRow(
              dateLabel: t.createdAt == null
                  ? ''
                  : Formatters.date(t.createdAt!, context.languageCode),
              label: _label(l10n, t.type),
              detail: t.orderId == null ? null : '#${t.orderId}',
              pointsLabel: '${t.points > 0 ? '+' : ''}${t.points}',
              positive: t.points > 0,
            ),
          ),
      ],
    );
  }

  static String _label(AppLocalizations l10n, String type) => switch (type) {
        'invite_reward' => l10n.pointsFromInvites,
        'redeemed' => l10n.rewardRedemption,
        'refunded' => l10n.pointsRefunded,
        'opening_balance' => l10n.pointsOpeningBalance,
        _ => l10n.pointsAdjusted,
      };
}

class _InviteGoalTile extends StatelessWidget {
  const _InviteGoalTile({required this.goal});

  final InviteGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = goal.current.clamp(0, goal.target);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RushCard(
        radius: 16,
        child: Row(
          children: [
            const Icon(Icons.group_add_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.inviteGoal(
                      '${goal.target}',
                      '${goal.ordersPerFriend}',
                    ),
                    style: context.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: done / goal.target,
                      minHeight: 6,
                      backgroundColor: AppColors.grey200,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done / ${goal.target} · ${l10n.friendsJoined('${goal.joined}')}',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '+${goal.rewardPoints}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
