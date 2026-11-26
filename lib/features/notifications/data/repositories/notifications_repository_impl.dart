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
    _items.addAll([
      AppNotification(
        id: 'n1',
        title: 'Your rider is on the way',
        body: 'Ahmed picked up order RSH-482913 and is heading to the drop-off.',
        route: '/tracking/RSH-482913',
        createdAt: now.subtract(const Duration(minutes: 6)),
      ),
      AppNotification(
        id: 'n2',
        title: 'Order delivered',
        body: 'Your personal shopping order RSH-317204 was delivered. Rate your rider!',
        route: '/order/RSH-317204',
        createdAt: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
      AppNotification(
        id: 'n3',
        title: 'You earned 36 points',
        body: 'Redeem Rush points for a discount on your next delivery.',
        route: '/payments',
        createdAt: now.subtract(const Duration(days: 2, hours: 1)),
      ),
      AppNotification(
        id: 'n4',
        title: 'Welcome to Rush',
        body: 'Send, receive and shop — all delivered in minutes.',
        createdAt: now.subtract(const Duration(days: 12)),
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
