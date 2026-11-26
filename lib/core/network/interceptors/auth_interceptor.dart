import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';

/// Attaches a Bearer token to outgoing requests when available.
///
/// Token retrieval is deferred via [tokenProvider] so the network layer
/// stays decoupled from storage / auth feature details.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({this.tokenProvider});

  final String? Function()? tokenProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenProvider?.call();
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.headerAuthorization] = 'Bearer $token';
    }
    handler.next(options);
  }
}
