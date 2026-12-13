import '../../../../core/utils/typedefs.dart';
import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// `POST /auth/login`
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
    String? inviteCode,
  });

  /// `POST /auth/phone/check` — true when this phone already has an account.
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  });

  /// Looks up whether the phone belongs to a customer, store, or driver.
  ResultFuture<PhoneAccountLookup> lookupPhone(String phone);

  /// `POST /auth/register`
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    UserType userType,
    String? inviteCode,
    String? preferredLanguage,
    String? licenseNumber,
    String? licensePhotoPath,
  });

  /// `GET /auth/me`
  ResultFuture<AppUser> me();

  /// `POST /auth/logout`
  ResultVoid logout();
}
