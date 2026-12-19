import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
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

    final topics = <(String, String)>[
      ('assets/figma/sup_box.svg', l10n.topicOrders),
      ('assets/figma/sup_card.svg', l10n.topicPayments),
      ('assets/figma/sup_user.svg', l10n.topicAccount),
      ('assets/figma/sup_help.svg', l10n.topicApp),
    ];
    const ink = Color(0xFF101A15);
    const muted = Color(0xFF60677D);

    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFA),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SvgPicture.asset(
              'assets/figma/sup_wave.svg',
              height: 100,
              fit: BoxFit.fill,
            ),
          ),
          ListView(
            padding: EdgeInsets.fromLTRB(17, top + 8, 15, 120),
            children: [
              SupportTitleBar(
                title: l10n.helpSupport,
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go(RoutePaths.profile),
                actions: FigmaHeaderActions(unread: unread),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.supportTicketsTitle,
                            style: const TextStyle(
                              fontSize: 22,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            l10n.supportTicketsSubtitle,
                            style: const TextStyle(
                              color: muted,
                              height: 1.35,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 106,
                      height: 106,
                      child: ClipRect(
                        child: OverflowBox(
                          maxWidth: 175,
                          maxHeight: 141,
                          alignment: const Alignment(-0.02, 0.06),
                          child: Image.asset(
                            AssetPaths.supportHeadset,
                            width: 175,
                            height: 141,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => authed
                      ? context.push(RoutePaths.createTicket)
                      : context.push(RoutePaths.login),
                  child: SizedBox(
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 13, 0),
                      child: Row(
                        children: [
                          Container(
                            width: 27,
                            height: 27,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SvgPicture.asset(
                              'assets/figma/sup_add.svg',
                              width: 15,
                              height: 15,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.createNewTicket,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                height: 1.35,
                              ),
                            ),
                          ),
                          Transform.flip(
                            flipX: Directionality.of(context) ==
                                TextDirection.rtl,
                            child: SvgPicture.asset(
                              'assets/figma/sup_chev_white.svg',
                              width: 17,
                              height: 17,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (authed) ...[
                const SizedBox(height: 21),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.myTickets,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(RoutePaths.tickets),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.seeAll,
                            style: const TextStyle(
                              color: Color(0xFF24730C),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Transform.flip(
                            flipX: Directionality.of(context) ==
                                TextDirection.rtl,
                            child: SvgPicture.asset(
                              'assets/figma/sup_view_all.svg',
                              width: 13,
                              height: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (tickets.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE4EBE6),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      l10n.noTickets,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  )
                else
                  for (final t in tickets.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TicketCard(
                        ticket: t,
                        onTap: () =>
                            context.push(RoutePaths.ticketDetailPath(t.id)),
                      ),
                    ),
              ],
              const SizedBox(height: 18),
              Text(
                l10n.commonTopics,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = 0; i < topics.length; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Expanded(
                      child: Container(
                        height: 87,
                        padding: const EdgeInsets.fromLTRB(3, 14, 3, 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F8ED),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            SvgPicture.asset(topics[i].$1, width: 23, height: 23),
                            const SizedBox(height: 7),
                            Text(
                              topics[i].$2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10.7,
                                fontWeight: FontWeight.w500,
                                color: ink,
                                height: 1.35,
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
                padding: const EdgeInsetsDirectional.fromSTEB(16, 11, 14, 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF7E9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: SvgPicture.asset(
                        'assets/figma/sup_info.svg',
                        width: 22,
                        height: 22,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.howItWorks,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              height: 1.35,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            l10n.howItWorksBody,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10.6,
                              height: 1.35,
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
        ],
      ),
    );
  }
}
