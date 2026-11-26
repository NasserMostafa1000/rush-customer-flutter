import '../../../../core/utils/typedefs.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationsRepository {
  /// `GET /notifications`
  ResultFuture<List<AppNotification>> list();

  /// `POST /notifications/{id}/read`
  ResultVoid markRead(String id);

  /// `POST /notifications/read-all`
  ResultVoid markAllRead();
}
