import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../domain/entities/support_ticket.dart';
import '../providers/support_providers.dart';
import '../widgets/support_widgets.dart';

/// My tickets with status tabs — Rush (4) dashboard list.
class TicketsPage extends ConsumerWidget {
  const TicketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;
    final tabs = <(String, TicketStatus?)>[
      (l10n.allTab, null),
      for (final s in TicketStatus.values) (s.label(l10n), s),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        backgroundColor: RushPageChrome.bg,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
              child: RushPageChrome(
                title: l10n.myTickets,
                subtitle: l10n.supportTicketsSubtitle,
                unread: unread,
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.primaryDeep,
              unselectedLabelColor: AppColors.grey500,
              indicatorColor: AppColors.primary,
              tabs: [for (final t in tabs) Tab(text: t.$1)],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final t in tabs)
                    Consumer(
                      builder: (context, ref, _) {
                        final value = ref.watch(ticketsProvider(t.$2));
                        return AsyncValueView<List<SupportTicket>>(
                          value: value,
                          onRetry: () => ref.invalidate(ticketsProvider(t.$2)),
                          data: (list) {
                            if (list.isEmpty) {
                              return EmptyState(
                                icon: Icons.inbox_outlined,
                                title: l10n.noTickets,
                                body: l10n.noTicketsBody,
                                action: PrimaryButton(
                                  label: l10n.createNewTicket,
                                  onPressed: () =>
                                      context.push(RoutePaths.createTicket),
                                ),
                              );
                            }
                            return ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                              itemCount: list.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, i) => TicketCard(
                                ticket: list[i],
                                onTap: () => context.push(
                                  RoutePaths.ticketDetailPath(list[i].id),
                                ),
                              ),
                            );
                          },
                        );
                      },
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
