import 'package:dio/dio.dart';

import '../../errors/exceptions.dart';

/// Maps Dio errors into typed data-layer exceptions.
class ErrorInterceptor extends Interceptor {
  ErrorInterceptor({this.onUnauthorized});

  /// Called when the API rejects the current session.
  final void Function()? onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized?.call();
    }
    final exception = _mapException(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
        message: exception is ServerException
            ? exception.message
            : err.message,
      ),
    );
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final statusCode = response.statusCode ?? 0;

    if (statusCode == 401) {
      onUnauthorized?.call();
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: UnauthorizedException(
            message: _extractMessage(response.data) ?? 'Unauthorized',
            code: _extractCode(response.data),
          ),
        ),
      );
      return;
    }

    if (statusCode >= 400) {
      final message = _extractMessage(response.data) ??
          'Request failed with status $statusCode';
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: ServerException(
            message: message,
            statusCode: statusCode,
            code: _extractCode(response.data),
          ),
        ),
      );
      return;
    }

    handler.next(response);
  }

  Exception _mapException(DioException err) {
    if (err.error is Exception) {
      return err.error! as Exception;
    }

    return switch (err.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        const NetworkException(message: 'Connection timed out'),
      DioExceptionType.connectionError =>
        const NetworkException(),
      DioExceptionType.badResponse => ServerException(
          message: _extractMessage(err.response?.data) ??
              err.message ??
              'Server error',
          statusCode: err.response?.statusCode,
          code: _extractCode(err.response?.data),
        ),
      DioExceptionType.cancel =>
        const ServerException(message: 'Request cancelled'),
      _ => ServerException(message: err.message ?? 'Unexpected network error'),
    };
  }

  String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      if (message is String) return message;
    }
    if (data is String && data.isNotEmpty) return data;
    return null;
  }

  String? _extractCode(dynamic data) {
    if (data is Map<String, dynamic>) {
      final code = data['code'] ?? data['error_code'];
      if (code is String && code.isNotEmpty) return code;
    }
    return null;
  }
}
