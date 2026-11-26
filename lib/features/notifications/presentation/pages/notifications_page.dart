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

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    return Scaffold(
      backgroundColor: RushPageChrome.bg,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 20, 0),
            child: RushPageChrome(
              title: l10n.notificationsTitle,
              subtitle: unread > 0
                  ? '${l10n.unreadCountLabel('$unread')} · ${l10n.markAllRead}'
                  : l10n.notificationsSubtitle,
              unread: unread,
              showNotifications: false,
              trailing: unread > 0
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

                final today = <AppNotification>[];
                final yday = <AppNotification>[];
                final older = <AppNotification>[];
                for (final n in list) {
                  final t = n.createdAt.toLocal();
                  if (_isSameDay(t, now)) {
                    today.add(n);
                  } else if (_isSameDay(t, yesterday)) {
                    yday.add(n);
                  } else {
                    older.add(n);
                  }
                }

                final sections = <(String, List<AppNotification>)>[
                  if (today.isNotEmpty) (l10n.notificationsToday, today),
                  if (yday.isNotEmpty) (l10n.notificationsYesterday, yday),
                  if (older.isNotEmpty) (l10n.seeAll, older),
                ];

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  itemCount: sections.fold<int>(
                    0,
                    (sum, s) => sum + 1 + s.$2.length,
                  ),
                  itemBuilder: (context, index) {
                    var cursor = 0;
                    for (final section in sections) {
                      if (index == cursor) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 10),
                          child: Text(
                            section.$1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.grey500,
                              fontSize: 12,
                              letterSpacing: 0.6,
                            ),
                          ),
                        );
                      }
                      cursor++;
                      final local = index - cursor;
                      if (local >= 0 && local < section.$2.length) {
                        final n = section.$2[local];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _NotificationTile(
                            notification: n,
                            onTap: () {
                              ref.read(notificationsProvider.notifier).markRead(n.id);
                              final target = _target(n.route);
                              if (target != null) context.push(target);
                            },
                          ),
                        );
                      }
                      cursor += section.$2.length;
                    }
                    return const SizedBox.shrink();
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

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final unread = !n.isRead;
    return Material(
      color: unread ? AppColors.white : const Color(0xFFF3F3F1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unread ? AppColors.primary.withValues(alpha: 0.25) : AppColors.grey200,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: TextStyle(
                        color: AppColors.grey900,
                        fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      style: const TextStyle(
                        color: AppColors.grey600,
                        height: 1.35,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Formatters.relative(n.createdAt, context.languageCode),
                      style: const TextStyle(color: AppColors.grey400, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (unread)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(Icons.circle, size: 9, color: AppColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
