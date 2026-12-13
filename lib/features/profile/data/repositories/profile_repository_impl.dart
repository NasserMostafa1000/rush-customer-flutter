import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../authentication/data/models/app_user_model.dart';
import '../../../authentication/domain/entities/app_user.dart';
import '../../domain/repositories/profile_repository.dart';

/// Backend-backed profile updates (`PATCH /auth/profile`, `PUT /auth/password`).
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
    File? photo,
  }) {
    return ResultMapper.guard(() async {
      final fields = <String, dynamic>{
        if (name != null) 'name': name,
        if (email != null && email.isNotEmpty) 'email': email,
        if (pushEnabled != null) 'push_notifications_enabled': pushEnabled,
        if (language != null) 'preferred_language': language,
      };
      // A new photo goes up as multipart (POST is accepted on the same route).
      final res = photo == null
          ? await _dio.patch<Map<String, dynamic>>(
              ApiConstants.profile,
              data: fields,
            )
          : await _dio.post<Map<String, dynamic>>(
              ApiConstants.profile,
              data: FormData.fromMap({
                ...fields,
                'profile_image': await MultipartFile.fromFile(
                  photo.path,
                  filename: photo.uri.pathSegments.last,
                ),
              }),
            );
      final data = res.data ?? <String, dynamic>{};
      return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
    });
  }

  @override
  ResultFuture<AppUser> updatePassword({
    required AppUser current,
    required String password,
    required String passwordConfirmation,
    String? currentPassword,
  }) {
    return ResultMapper.guard(() async {
      final res = await _dio.put<Map<String, dynamic>>(
        ApiConstants.password,
        data: {
          'password': password,
          'password_confirmation': passwordConfirmation,
          if (currentPassword != null && currentPassword.isNotEmpty)
            'current_password': currentPassword,
        },
      );
      final data = res.data ?? <String, dynamic>{};
      return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
    });
  }

  @override
  ResultFuture<AppUser> updateLanguage({
    required AppUser current,
    required String language,
  }) {
    return ResultMapper.guard(() async {
      final res = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.language,
        data: {'preferred_language': language},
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
    File? photo,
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

  @override
  ResultFuture<AppUser> updatePassword({
    required AppUser current,
    required String password,
    required String passwordConfirmation,
    String? currentPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (password.length < 8) {
      throw Exception('Password must be at least 8 characters.');
    }
    if (password != passwordConfirmation) {
      throw Exception('Password confirmation does not match.');
    }
    if (current.hasPassword) {
      if (currentPassword == null || currentPassword.isEmpty) {
        throw Exception('Current password is required.');
      }
      if (currentPassword == 'wrong') {
        throw Exception('Current password is incorrect.');
      }
    }
    return Right(current.copyWith(hasPassword: true));
  }

  @override
  ResultFuture<AppUser> updateLanguage({
    required AppUser current,
    required String language,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return Right(current.copyWith(language: language));
  }
}
