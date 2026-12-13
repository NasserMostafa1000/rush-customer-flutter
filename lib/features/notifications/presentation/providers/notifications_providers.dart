import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  if (EnvConfig.useMock) return MockNotificationsRepository();
  return NotificationsRepositoryImpl(ref.watch(dioProvider));
});

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  NotificationsRepository get _repo => ref.read(notificationsRepositoryProvider);

  @override
  Future<List<AppNotification>> build() async {
    if (!ref.watch(authControllerProvider).isAuthenticated) return [];
    return (await _repo.list()).getOrThrow();
  }

  Future<void> markRead(String id) async {
    final current = state.valueOrNull ?? [];
    state = AsyncData([
      for (final n in current) n.id == id ? n.copyWith(isRead: true) : n,
    ]);
    await _repo.markRead(id);
  }

  Future<void> markAllRead() async {
    final current = state.valueOrNull ?? [];
    state = AsyncData([for (final n in current) n.copyWith(isRead: true)]);
    await _repo.markAllRead();
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
  NotificationsNotifier.new,
);

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsProvider).valueOrNull ?? const [];
  return items.where((n) => !n.isRead).length;
});
