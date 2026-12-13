import 'dart:io';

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
    File? photo,
  });

  /// `PUT /auth/password` — set password (no current) or change (with current).
  ResultFuture<AppUser> updatePassword({
    required AppUser current,
    required String password,
    required String passwordConfirmation,
    String? currentPassword,
  });

  /// `PATCH /auth/language` — persist preferred language (`en` / `ar`).
  ResultFuture<AppUser> updateLanguage({
    required AppUser current,
    required String language,
  });
}
