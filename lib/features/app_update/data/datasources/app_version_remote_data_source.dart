import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/app_version_rules.dart';

final appVersionRemoteProvider = Provider<AppVersionRemoteDataSource>(
  (ref) => AppVersionRemoteDataSource(ref.watch(dioProvider)),
);

class AppVersionRemoteDataSource {
  const AppVersionRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AppVersionRules> fetch() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiConstants.appVersion);
    final body = res.data ?? const <String, dynamic>{};
    final raw = body['app_version'];
    if ((res.statusCode ?? 500) >= 400 || raw is! Map) {
      return const AppVersionRules();
    }
    return AppVersionRules.fromJson(Map<String, dynamic>.from(raw));
  }
}
