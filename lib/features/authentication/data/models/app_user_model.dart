import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_user.dart';

/// JSON mapping for [AppUser] (Rush-Backend `user` payload).
abstract final class AppUserModel {
  static AppUser fromJson(Map<String, dynamic> json) {
    final loyalty = Json.asMap(json['loyalty']);
    return AppUser(
      id: (json['id'] ?? json['public_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: Json.toStringOrNull(json['email']),
      userType:
          json['user_type'] == 'store' ? UserType.store : UserType.personal,
      isDriver: json['user_type'] == 'driver',
      language: (json['preferred_language'] ?? 'en').toString(),
      loyaltyPoints: Json.toInt(json['loyalty_points']),
      aedPerPoint: Json.toDouble(loyalty['aed_per_point'], 0.1),
      ordersCount: Json.toInt(json['orders_count']),
      inviteCode: Json.toStringOrNull(json['invite_code']),
      pushEnabled: json['push_notifications_enabled'] as bool? ?? true,
      profileImageUrl: Json.toStringOrNull(json['profile_image_url']),
      hasPassword: json['has_password'] as bool? ?? false,
      walletBalance: Json.toDouble(json['wallet_balance'], 0),
    );
  }

  static Map<String, dynamic> toJson(AppUser user) => {
        'id': user.id,
        'name': user.name,
        'phone': user.phone,
        'email': user.email,
        'user_type': user.isDriver ? 'driver' : user.userType.name,
        'preferred_language': user.language,
        'loyalty_points': user.loyaltyPoints,
        'loyalty': {'aed_per_point': user.aedPerPoint},
        'orders_count': user.ordersCount,
        'invite_code': user.inviteCode,
        'push_notifications_enabled': user.pushEnabled,
        'profile_image_url': user.profileImageUrl,
        'has_password': user.hasPassword,
        'wallet_balance': user.walletBalance,
      };
}
