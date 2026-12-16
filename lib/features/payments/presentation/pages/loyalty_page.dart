import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../domain/entities/loyalty_history.dart';
import '../providers/loyalty_providers.dart';
import '../providers/wallet_providers.dart';

part 'loyalty_history_section.dart';
part 'loyalty_invite_card.dart';

/// Loyalty Point (Rush 4 · About RUSH 2): points, tier, rewards, history.
class LoyaltyPage extends ConsumerWidget {
  const LoyaltyPage({super.key});

  static const int _platinum = 2000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final history = ref.watch(loyaltyHistoryProvider).valueOrNull;
    final points = history?.balance ?? user?.loyaltyPoints ?? 0;
    final toPlatinum = (_platinum - points).clamp(0, _platinum);
    final top = MediaQuery.paddingOf(context).top;
    final number = Formatters.number(points);

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(loyaltyHistoryProvider),
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
          children: [
            RushPageChrome(title: l10n.loyaltyPointTitle, unread: unread),
            const SizedBox(height: 18),
            _PointsCard(points: number),
            const SizedBox(height: 14),
            _TierCard(
              points: points,
              target: _platinum,
              toNext: toPlatinum,
            ),
            if ((user?.inviteCode ?? '').isNotEmpty) ...[
              const SizedBox(height: 14),
              _InviteCodeCard(code: user!.inviteCode!),
            ],
            const SizedBox(height: 22),
            _sectionHeader(l10n.redeemYourPoints, null),
            const SizedBox(height: 10),
            _RedeemCard(
              points: points,
              rate: user?.aedPerPoint ?? 0,
            ),
            const SizedBox(height: 22),
            const _LoyaltyHistorySection(),
          ],
        ),
      ),
    );
  }
}

Widget _sectionHeader(String title, String? action) => Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.grey900,
            ),
          ),
        ),
        if (action != null) ...[
          Text(
            action,
            style: const TextStyle(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: AppColors.primaryDeep,
          ),
        ],
      ],
    );

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.points});

  final String points;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Figma: green card image, coin + points on the start, trophy on the end.
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 100,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/branding/loyalty_hero_bg.png',
                fit: BoxFit.cover,
              ),
            ),
            PositionedDirectional(
              end: 8,
              bottom: 0,
              width: 140,
              height: 100,
              child: Image.asset(
                'assets/images/branding/loyalty_trophy.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
              ),
            ),
            PositionedDirectional(
              start: 23,
              top: 0,
              bottom: 0,
              end: 150,
              child: Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Icon(
                      Icons.toll_rounded,
                      color: Color(0xFFF5D76E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourPoints,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '$points ${l10n.pointsWord}',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.points,
    required this.target,
    required this.toNext,
  });

  final int points;
  final int target;
  final int toNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/branding/loyalty_gold_badge.png',
            width: 46,
            height: 46,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.goldMember,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.grey900,
                  ),
                ),
                Text(
                  l10n.keepGoingPoints('$toNext'),
                  style:
                      const TextStyle(color: AppColors.grey500, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (points / target).clamp(0, 1).toDouble(),
                          minHeight: 7,
                          backgroundColor: AppColors.grey200,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: Formatters.number(points),
                            style: const TextStyle(
                              color: AppColors.primaryDeep,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(text: ' / ${Formatters.number(target)}'),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey500),
        ],
      ),
    );
  }
}

class _RedeemCard extends ConsumerStatefulWidget {
  const _RedeemCard({required this.points, required this.rate});

  final int points;
  final double rate;

  @override
  ConsumerState<_RedeemCard> createState() => _RedeemCardState();
}

class _RedeemCardState extends ConsumerState<_RedeemCard> {
  bool _busy = false;

  Future<void> _redeem() async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final res = await ref
          .read(dioProvider)
          .post<Map<String, dynamic>>(ApiConstants.loyaltyRedeem);
      final body = res.data ?? const <String, dynamic>{};
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(authControllerProvider.notifier).updateUser(
              user.copyWith(
                loyaltyPoints: Json.toInt(body['balance']),
                walletBalance: Json.toDouble(
                  Json.asMap(body['wallet'])['balance'],
                ),
              ),
            );
      }
      ref
        ..invalidate(loyaltyHistoryProvider)
        ..invalidate(walletProvider);
      if (mounted) {
        context.showSnackBar(
          l10n.redeemedToBalance(context.money(Json.toDouble(body['amount']))),
        );
      }
    } on Object catch (e) {
      if (mounted) context.showSnackBar(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = context.money(widget.points * widget.rate);
    final canRedeem = widget.points > 0 && widget.rate > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(AssetPaths.iconRewardDiscount, width: 40, height: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.redeemToBalanceTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.grey900,
                      ),
                    ),
                    Text(
                      l10n.redeemToBalanceBody(
                        Formatters.number(widget.points),
                        amount,
                      ),
                      style: const TextStyle(
                        color: AppColors.primaryDeep,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.earnPointsHint,
            style: const TextStyle(fontSize: 11, color: AppColors.grey500),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              onPressed: canRedeem && !_busy ? _redeem : null,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(l10n.redeemAllPoints),
            ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              detail == null
                  ? Icons.card_giftcard_rounded
                  : Icons.inventory_2_outlined,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail == null ? label : '$label $detail',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.grey900,
                  ),
                ),
                Text(
                  dateLabel,
                  style:
                      const TextStyle(color: AppColors.grey500, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            pointsLabel,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: positive ? AppColors.primary : AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
