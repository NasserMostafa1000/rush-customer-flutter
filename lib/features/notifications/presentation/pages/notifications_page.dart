import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notifications_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  String? _target(String? route) {
    if (route == null || route.isEmpty) return null;
    final order = RegExp(r'^/?orders?/([^/]+)$').firstMatch(route);
    if (order != null) return RoutePaths.orderDetailPath(order.group(1)!);
    final ticket = RegExp(r'^/?(?:support/)?tickets?/([^/]+)$').firstMatch(route);
    if (ticket != null) return RoutePaths.ticketDetailPath(ticket.group(1)!);
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = ref.watch(notificationsProvider);
    final hasUnread = ref.watch(unreadNotificationsCountProvider) > 0;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
            child: RushPageChrome(
              title: l10n.notificationsTitle,
              subtitle: l10n.notificationsSubtitle,
              unread: unread,
              showNotifications: false,
              trailing: hasUnread
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: TextButton(
                        onPressed: () =>
                            ref.read(notificationsProvider.notifier).markAllRead(),
                        child: Text(l10n.markAllRead),
                      ),
                    )
                  : null,
            ),
          ),
          Expanded(
            child: AsyncValueView<List<AppNotification>>(
              value: items,
              onRetry: () => ref.invalidate(notificationsProvider),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: l10n.noNotifications,
                    body: l10n.noNotificationsBody,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final n = list[i];
                    return Material(
                      color: n.isRead ? AppColors.white : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          ref.read(notificationsProvider.notifier).markRead(n.id);
                          final target = _target(n.route);
                          if (target != null) context.push(target);
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: n.isRead ? AppColors.grey200 : AppColors.grey700,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.body.isNotEmpty ? n.body : n.title,
                                style: TextStyle(
                                  color: n.isRead ? AppColors.grey800 : AppColors.grey200,
                                  fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w600,
                                  height: 1.35,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                Formatters.relative(n.createdAt, context.languageCode),
                                style: TextStyle(
                                  color: n.isRead ? AppColors.grey400 : AppColors.grey500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
