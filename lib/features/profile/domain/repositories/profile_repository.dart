import '../../../../core/utils/typedefs.dart';
import '../../../authentication/domain/entities/app_user.dart';

abstract interface class ProfileRepository {
  /// `PATCH /auth/profile`. Returns the refreshed user.
  ResultFuture<AppUser> update({
    required AppUser current,
    String? name,
    String? email,
    bool? pushEnabled,
    String? language,
  });
}
