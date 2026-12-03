part of 'payments_page.dart';

extension _WalletRewards on PaymentsPage {
  List<Widget> _rewardsAndHistory(BuildContext context) {
    final l10n = context.l10n;
    return [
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
    ];
  }
}

extension _WalletInvite on PaymentsPage {
  Widget _inviteCard(BuildContext context, AppUser user) {
    final l10n = context.l10n;
    return RushCard(
      child: Row(
        children: [
          const Icon(
            Icons.card_giftcard_rounded,
            color: AppColors.secondary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.inviteFriends,
                  style: context.textTheme.titleSmall,
                ),
                Text(
                  l10n.inviteBody,
                  style: context.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.yourCode}: ${user.inviteCode}',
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
              await Clipboard.setData(
                ClipboardData(text: user.inviteCode!),
              );
              if (context.mounted) {
                context.showSnackBar(l10n.codeCopied);
              }
            },
          ),
        ],
      ),
    );
  }
}
