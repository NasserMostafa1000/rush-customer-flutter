/// Data-layer exceptions thrown by datasources / network client.
///
/// Map these to [Failure] types inside repository implementations.
class ServerException implements Exception {
  const ServerException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() =>
      'ServerException(statusCode: $statusCode, code: $code, message: $message)';
}

class NetworkException implements Exception {
  const NetworkException({this.message = 'No internet connection'});

  final String message;

  @override
  String toString() => 'NetworkException($message)';
}

class CacheException implements Exception {
  const CacheException({this.message = 'Cache error'});

  final String message;

  @override
  String toString() => 'CacheException($message)';
}

class UnauthorizedException implements Exception {
  const UnauthorizedException({this.message = 'Unauthorized', this.code});

  final String message;
  final String? code;

  @override
  String toString() => 'UnauthorizedException($message)';
}

class ParsingException implements Exception {
  const ParsingException({this.message = 'Failed to parse response'});

  final String message;

  @override
  String toString() => 'ParsingException($message)';
}
