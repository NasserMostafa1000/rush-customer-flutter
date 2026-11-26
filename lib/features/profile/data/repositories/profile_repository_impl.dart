import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../authentication/data/models/app_user_model.dart';
import '../../../authentication/domain/entities/app_user.dart';
import '../../domain/repositories/profile_repository.dart';

/// Backend-backed profile updates (`PATCH /auth/profile`).
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  ResultFuture<AppUser> update({
    required AppUser current,
    String? name,
    String? email,
    bool? pushEnabled,
    String? language,
  }) {
    return ResultMapper.guard(() async {
      final res = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.profile,
        data: {
          if (name != null) 'name': name,
          if (email != null && email.isNotEmpty) 'email': email,
          if (pushEnabled != null) 'push_notifications_enabled': pushEnabled,
          if (language != null) 'preferred_language': language,
        },
      );
      final data = res.data ?? <String, dynamic>{};
      return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
    });
  }
}

/// Applies the change locally (`USE_MOCK=true`).
class MockProfileRepository implements ProfileRepository {
  const MockProfileRepository();

  @override
  ResultFuture<AppUser> update({
    required AppUser current,
    String? name,
    String? email,
    bool? pushEnabled,
    String? language,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return Right(
      current.copyWith(
        name: name,
        email: email,
        pushEnabled: pushEnabled,
        language: language,
      ),
    );
  }
}
