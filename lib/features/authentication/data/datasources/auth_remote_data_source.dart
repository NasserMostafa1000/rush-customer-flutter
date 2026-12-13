import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

/// Talks to Rush-Backend `/auth/*`.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
    String? inviteCode,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {
        'login_provider_name': provider.name,
        if (phone != null) 'phone': phone,
        if (socialToken != null) 'token': socialToken,
        if (otpToken != null) 'otp_token': otpToken,
        if (userType != null) 'user_type': userType,
        if (inviteCode != null && inviteCode.isNotEmpty)
          'invite_code': inviteCode,
      },
    );
    return _session(res.data);
  }

  Future<bool> phoneExists({
    required String phone,
    String? userType,
  }) async {
    final lookup = await lookupPhone(phone, userType: userType);
    return lookup.exists;
  }

  Future<PhoneAccountLookup> lookupPhone(
    String phone, {
    String? userType,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.phoneCheck,
      data: {
        'phone': phone,
        if (userType != null) 'user_type': userType,
      },
    );
    final data = res.data ?? <String, dynamic>{};
    final exists = data['exists'] == true;
    final reported = Json.toStringOrNull(data['user_type']);
    if (!exists || reported != null || userType != null) {
      return PhoneAccountLookup(
        exists: exists,
        userType: reported ?? (exists ? userType : null),
      );
    }

    // Live API may only return `exists`. Probe the role so login can tell
    // a driver number apart from a missing customer account.
    for (final role in const ['driver', 'store', 'personal']) {
      final roleRes = await _dio.post<Map<String, dynamic>>(
        ApiConstants.phoneCheck,
        data: {'phone': phone, 'user_type': role},
      );
      if (roleRes.data?['exists'] == true) {
        return PhoneAccountLookup(exists: true, userType: role);
      }
    }
    return const PhoneAccountLookup(exists: true);
  }

  Future<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    UserType userType = UserType.personal,
    String? inviteCode,
    String? preferredLanguage,
    String? licenseNumber,
    String? licensePhotoPath,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiConstants.register,
      data: FormData.fromMap({
        'login_provider_name': provider.name,
        'name': name,
        'user_type': userType.name,
        if (phone != null) 'phone': phone,
        if (socialToken != null) 'token': socialToken,
        if (otpToken != null) 'otp_token': otpToken,
        if (inviteCode != null && inviteCode.isNotEmpty)
          'invite_code': inviteCode,
        if (preferredLanguage != null) 'preferred_language': preferredLanguage,
        if (licenseNumber != null && licenseNumber.isNotEmpty)
          'license_number': licenseNumber,
        if (licensePhotoPath != null)
          'license_image': await MultipartFile.fromFile(licensePhotoPath),
      }),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    return _session(res.data);
  }

  Future<AppUser> me() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
    final data = res.data ?? <String, dynamic>{};
    return AppUserModel.fromJson(Json.asMap(data['user'] ?? data));
  }

  Future<void> logout() async {
    await _dio.post<Map<String, dynamic>>(ApiConstants.logout);
  }

  AuthSession _session(Map<String, dynamic>? data) {
    final body = data ?? <String, dynamic>{};
    return AuthSession(
      token: (body['token'] ?? '').toString(),
      user: AppUserModel.fromJson(Json.asMap(body['user'])),
    );
  }
}
