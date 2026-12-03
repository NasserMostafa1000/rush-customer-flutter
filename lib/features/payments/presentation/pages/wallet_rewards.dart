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
      const _LoyaltyHistorySection(),
    ];
  }
}

extension _WalletInvite on PaymentsPage {
  Widget _inviteCard(BuildContext context, AppUser user, String? link) {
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
                ClipboardData(text: link ?? user.inviteCode!),
              );
              if (context.mounted) {
                context.showSnackBar(
                  link == null ? l10n.codeCopied : l10n.inviteLinkCopied,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
