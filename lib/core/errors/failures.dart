import 'package:equatable/equatable.dart';

import '../localization/tr.dart';

/// Domain-level failure types returned by use cases / repositories.
///
/// Prefer returning [Failure] via `Either<Failure, T>` (dartz) over throwing
/// in the domain and presentation layers.
sealed class Failure extends Equatable {
  const Failure({required String message, this.code}) : rawMessage = message;

  /// Message as produced (usually English or from the API).
  final String rawMessage;

  /// Shown to the user: generic English messages follow the app language.
  String get message => tr(rawMessage);
  final String? code;

  @override
  List<Object?> get props => [rawMessage, code];
}

final class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection',
    super.code,
  });
}

final class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Cache error',
    super.code,
  });
}

final class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Authentication failed',
    super.code,
  });
}

final class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred',
    super.code,
  });
}
