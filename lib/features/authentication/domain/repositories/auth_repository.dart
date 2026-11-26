import '../../../../core/utils/typedefs.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// `POST /auth/login`
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
  });

  /// `POST /auth/register`
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    UserType userType,
    String? inviteCode,
    String? preferredLanguage,
  });

  /// `GET /auth/me`
  ResultFuture<AppUser> me();

  /// `POST /auth/logout`
  ResultVoid logout();
}
