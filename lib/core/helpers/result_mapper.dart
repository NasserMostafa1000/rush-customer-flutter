import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../utils/typedefs.dart';

/// Maps data-layer exceptions / Dio errors into domain [Failure]s.
abstract final class ResultMapper {
  static Failure mapException(Object error) {
    if (error is DioException) {
      final inner = error.error;
      if (inner is Exception) {
        return mapException(inner);
      }
      return NetworkFailure(message: error.message ?? 'Network error');
    }

    if (error is ServerException) {
      return ServerFailure(message: error.message, code: error.code);
    }
    if (error is NetworkException) {
      return NetworkFailure(message: error.message);
    }
    if (error is UnauthorizedException) {
      return AuthFailure(message: error.message, code: error.code);
    }
    if (error is CacheException) {
      return CacheFailure(message: error.message);
    }
    if (error is ParsingException) {
      return UnexpectedFailure(message: error.message);
    }

    return UnexpectedFailure(message: error.toString());
  }

  /// Runs an async call and wraps the outcome in [Either].
  static ResultFuture<T> guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } catch (error) {
      return Left(mapException(error));
    }
  }
}

/// Unwraps an [Either], throwing a readable [Exception] for [Left].
///
/// Useful in `FutureProvider`s so `AsyncValue.error` carries the message.
extension EitherUnwrap<T> on Either<Failure, T> {
  T getOrThrow() => fold(
        (failure) => throw Exception(failure.message),
        (value) => value,
      );
}
