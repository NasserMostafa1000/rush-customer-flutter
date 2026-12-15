part of 'payments_page.dart';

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
                style: const TextStyle(
                  color: AppColors.grey500,
                  fontSize: 11,
                  height: 1.3,
                ),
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

  Future<void> _act(BuildContext context, WidgetRef ref, String action) async {
    final l10n = context.l10n;
    final notifier = ref.read(cardsProvider.notifier);
    if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.deleteCardTitle),
          content: Text(l10n.deleteCardBody(card.label)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    try {
      action == 'delete'
          ? await notifier.remove(card.id)
          : await notifier.makeDefault(card.id);
    } on Object catch (e) {
      if (context.mounted) context.showSnackBar(e.toString(), isError: true);
    }
  }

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
                Text(card.label, style: context.textTheme.titleSmall),
                Text(
                  card.expired
                      ? '${card.expiry} · ${l10n.cardExpiredLabel}'
                      : card.expiry,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: card.expired ? AppColors.error : null,
                  ),
                ),
              ],
            ),
          ),
          if (card.isDefault)
            StatusChip(label: l10n.defaultMethod, color: AppColors.primary),
          PopupMenuButton<String>(
            onSelected: (v) => _act(context, ref, v),
            itemBuilder: (_) => [
              if (!card.isDefault)
                PopupMenuItem(value: 'default', child: Text(l10n.makeDefault)),
              PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
    );
  }
}

extension _WalletSummary on PaymentsPage {
  List<Widget> _walletSummary(
    BuildContext context,
    AppUser? user,
    int points,
    int toPlatinum,
  ) {
    final l10n = context.l10n;
    return [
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
              context.money(points * (user?.aedPerPoint ?? 0)),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
    ];
  }
}
