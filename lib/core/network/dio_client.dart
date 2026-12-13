import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env_config.dart';
import '../constants/api_constants.dart';
import '../localization/locale_provider.dart';
import 'access_token_provider.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'session_expiry.dart';

/// Central Dio HTTP client factory.
///
/// Do not create raw [Dio] instances in features — inject via [dioProvider].
class DioClient {
  DioClient({
    required this.dio,
  });

  final Dio dio;

  factory DioClient.create({
    String? Function()? tokenProvider,
    void Function()? onUnauthorized,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.apiBaseUrl,
        connectTimeout: EnvConfig.connectTimeout,
        receiveTimeout: EnvConfig.receiveTimeout,
        sendTimeout: EnvConfig.sendTimeout,
        headers: {
          ApiConstants.headerContentType: ApiConstants.contentTypeJson,
          ApiConstants.headerAccept: ApiConstants.contentTypeJson,
        },
        responseType: ResponseType.json,
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenProvider: tokenProvider),
      ErrorInterceptor(onUnauthorized: onUnauthorized),
      if (EnvConfig.enableLogging) LoggingInterceptor(),
    ]);

    return DioClient(dio: dio);
  }
}

/// Provides a configured [Dio] instance for the app.
///
/// Reads the live Bearer token from [accessTokenProvider] on every request.
final authTokenProvider = Provider<String? Function()>((ref) {
  return () => ref.read(accessTokenProvider);
});

final dioProvider = Provider<Dio>((ref) {
  ref.watch(localeProvider);
  final client = DioClient.create(
    tokenProvider: ref.watch(authTokenProvider),
    onUnauthorized: () => ref.read(sessionExpiryProvider).notify(),
  );
  client.dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers[ApiConstants.headerAcceptLanguage] =
            ref.read(localeProvider).languageCode;
        handler.next(options);
      },
    ),
  );
  return client.dio;
});
