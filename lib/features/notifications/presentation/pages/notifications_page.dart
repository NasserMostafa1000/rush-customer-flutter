import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_page_chrome.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notifications_providers.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  var _markedRead = false;

  String? _target(String? route) {
    if (route == null || route.isEmpty) return null;
    final order = RegExp(r'^/?orders?/([^/]+)$').firstMatch(route);
    if (order != null) return RoutePaths.orderDetailPath(order.group(1)!);
    final ticket =
        RegExp(r'^/?(?:support/)?tickets?/([^/]+)$').firstMatch(route);
    if (ticket != null) return RoutePaths.ticketDetailPath(ticket.group(1)!);
    return null;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _autoMarkRead(List<AppNotification> list) async {
    if (_markedRead || list.every((n) => n.isRead)) return;
    _markedRead = true;
    await ref.read(notificationsProvider.notifier).markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final top = MediaQuery.paddingOf(context).top;
    final headerTop = top + 8 < 40 ? 40.0 : top + 8;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    ref.listen(notificationsProvider, (prev, next) {
      next.whenData(_autoMarkRead);
    });

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: const Color(0xFFF8FBF6),
            padding: EdgeInsets.fromLTRB(20, headerTop, 20, 24),
            child: RushPageChrome(
              title: l10n.notificationsTitle,
              subtitle: unread > 0
                  ? l10n.unreadCountLabel('$unread')
                  : l10n.notificationsSubtitle,
            ),
          ),
          Expanded(
            child: AsyncValueView<List<AppNotification>>(
              value: items,
              onRetry: () => ref.invalidate(notificationsProvider),
              data: (list) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _autoMarkRead(list);
                });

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
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                  itemCount: sections.fold<int>(
                    0,
                    (sum, s) => sum + 1 + s.$2.length,
                  ),
                  itemBuilder: (context, index) {
                    var cursor = 0;
                    for (final section in sections) {
                      if (index == cursor) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Text(
                            section.$1.toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF737373),
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        );
                      }
                      cursor++;
                      final local = index - cursor;
                      if (local >= 0 && local < section.$2.length) {
                        final n = section.$2[local];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _NotificationTile(
                            notification: n,
                            today: identical(section.$2, today),
                            onTap: () {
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

/// Figma notification (15:300): radius 12, padding 13, 34px white icon
/// circle, 14 title, 12 body, 10 time, 7px unread dot. Today = #F5FAEE.
class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    this.today = false,
  });

  final AppNotification notification;
  final bool today;
  final VoidCallback onTap;

  static String _icon(AppNotification n) {
    final s = '${n.title} ${n.body}'.toLowerCase();
    if (RegExp('deliver(ed)? safe|delivered|تم التسليم|تم توصيل').hasMatch(s)) {
      return 'assets/figma/n_check.svg';
    }
    if (RegExp('welcome|account|مرحب|حسابك').hasMatch(s)) {
      return 'assets/figma/n_user.svg';
    }
    if (RegExp('rider|driver|heading|on the way|سائق|في الطريق|متجه')
        .hasMatch(s)) {
      return 'assets/figma/n_bike.svg';
    }
    return 'assets/figma/n_package.svg';
  }

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final unread = !n.isRead;
    return Material(
      color: today ? const Color(0xFFF5FAEE) : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: today
            ? BorderSide.none
            : const BorderSide(color: Color(0xFFE5E7E2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(_icon(n), width: 20, height: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: TextStyle(
                        color: const Color(0xFF171717),
                        fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      n.body,
                      style: const TextStyle(
                        color: Color(0xFF737373),
                        height: 1.4,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      Formatters.relative(n.createdAt, context.languageCode),
                      style: const TextStyle(
                        color: Color(0xFF737373),
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 12),
                SvgPicture.asset('assets/figma/n_dot.svg', width: 7, height: 7),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
