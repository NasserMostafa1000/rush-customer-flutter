import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';

/// Backend-backed repository (`/notifications`).
class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  ResultFuture<List<AppNotification>> list() {
    return ResultMapper.guard(() async {
      final res =
          await _dio.get<Map<String, dynamic>>(ApiConstants.notifications);
      return Json.asMapList(res.data?['notifications'])
          .map(
            (j) => AppNotification(
              id: (j['id'] ?? '').toString(),
              title: (j['title'] ?? '').toString(),
              body: (j['body'] ?? '').toString(),
              route: Json.toStringOrNull(j['route']),
              isRead: j['is_read'] == true,
              createdAt: Json.toDate(j['created_at']) ?? DateTime.now(),
            ),
          )
          .toList();
    });
  }

  @override
  ResultVoid markRead(String id) {
    return ResultMapper.guard(() async {
      await _dio.post<Map<String, dynamic>>(ApiConstants.notificationRead(id));
    });
  }

  @override
  ResultVoid markAllRead() {
    return ResultMapper.guard(() async {
      await _dio.post<Map<String, dynamic>>(ApiConstants.notificationsReadAll);
    });
  }
}

/// Offline notifications for `USE_MOCK=true`.
class MockNotificationsRepository implements NotificationsRepository {
  MockNotificationsRepository() {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    _items.addAll([
      AppNotification(
        id: 'n1',
        title: 'Dilan is heading to you',
        body: 'Your rider is assigned. Pickup in 10–15 min.',
        route: '/orders/RSH-10428',
        createdAt: now.subtract(const Duration(minutes: 2)),
      ),
      AppNotification(
        id: 'n2',
        title: 'Your delivery is confirmed',
        body: '#RSH-10428 · We’re finding a nearby rider.',
        route: '/orders/RSH-10428',
        createdAt: now.subtract(const Duration(minutes: 4)),
      ),
      AppNotification(
        id: 'n3',
        title: 'Delivered, safe and sound',
        body: '#RSH-10391 reached the receiver. View receipt.',
        route: '/orders/RSH-10391',
        createdAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 15, 42),
        isRead: true,
      ),
      AppNotification(
        id: 'n4',
        title: 'Welcome to RUSH',
        body: 'Your account is ready. Save an address for faster booking.',
        createdAt: DateTime(yesterday.year, yesterday.month, yesterday.day, 9, 10),
        isRead: true,
      ),
    ]);
  }

  final List<AppNotification> _items = [];

  @override
  ResultFuture<List<AppNotification>> list() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return Right(List.unmodifiable(_items));
  }

  @override
  ResultVoid markRead(String id) async {
    final i = _items.indexWhere((n) => n.id == id);
    if (i >= 0) _items[i] = _items[i].copyWith(isRead: true);
    return const Right(null);
  }

  @override
  ResultVoid markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    return const Right(null);
  }
}
