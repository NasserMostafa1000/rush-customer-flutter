import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.route,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  /// Deep link supplied by the backend, e.g. `/orders/RSH-123456`.
  final String? route;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        createdAt: createdAt,
        route: route,
        isRead: isRead ?? this.isRead,
      );

  @override
  List<Object?> get props => [id, title, body, createdAt, route, isRead];
}
