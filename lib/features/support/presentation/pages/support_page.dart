import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/support_providers.dart';
import '../widgets/support_widgets.dart';

/// Help & Support dashboard — Rush (4) Support Tickets Dashboard.
class SupportPage extends ConsumerWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authed = ref.watch(authControllerProvider).isAuthenticated;
    final tickets = ref.watch(ticketsProvider(null)).valueOrNull ?? const [];
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    final topics = <(IconData, String)>[
      (Icons.inventory_2_outlined, l10n.topicOrders),
      (Icons.payments_outlined, l10n.topicPayments),
      (Icons.person_outline_rounded, l10n.topicAccount),
      (Icons.help_outline_rounded, l10n.topicApp),
    ];

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 40),
        children: [
          RushPageChrome(
            title: l10n.helpSupport,
            unread: unread,
            showSupport: false,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.supportTicketsTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.grey900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.supportTicketsSubtitle,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        height: 1.35,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Image.asset(AssetPaths.supportHeadset, width: 92, height: 92),
            ],
          ),
          const SizedBox(height: 18),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => authed
                  ? context.push(RoutePaths.createTicket)
                  : context.push(RoutePaths.login),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          const Icon(Icons.add_rounded, color: AppColors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.createNewTicket,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (authed) ...[
            const SizedBox(height: 26),
            Row(
              children: [
                Text(
                  l10n.myTickets,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.grey900,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.push(RoutePaths.tickets),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.seeAll,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (tickets.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Text(
                  l10n.noTickets,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey500),
                ),
              )
            else
              for (final t in tickets.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TicketCard(
                    ticket: t,
                    onTap: () =>
                        context.push(RoutePaths.ticketDetailPath(t.id)),
                  ),
                ),
          ],
          const SizedBox(height: 22),
          Text(
            l10n.commonTopics,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.grey900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < topics.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 82,
                    padding: const EdgeInsets.fromLTRB(6, 12, 6, 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.grey200),
                    ),
                    child: Column(
                      children: [
                        Icon(topics[i].$1, color: AppColors.primary, size: 22),
                        const SizedBox(height: 8),
                        Text(
                          topics[i].$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.grey800,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.howItWorks,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.grey900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.howItWorksBody,
                        style: const TextStyle(
                          color: AppColors.grey700,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Soft green hills at the bottom, as in the design.
          ClipPath(
            clipper: _HillsClipper(),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                color: AppColors.primarySoft.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HillsClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, size.height * 0.45)
    ..quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.05,
      size.width * 0.5,
      size.height * 0.4,
    )
    ..quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.75,
      size.width,
      size.height * 0.3,
    )
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
