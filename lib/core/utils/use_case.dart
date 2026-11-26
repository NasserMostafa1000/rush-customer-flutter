import 'typedefs.dart';

/// Base contract for application use cases (domain layer).
///
/// Keep use cases focused on a single responsibility.
abstract interface class UseCase<Type, Params> {
  ResultFuture<Type> call(Params params);
}

/// Marker for use cases that take no parameters.
final class NoParams {
  const NoParams();
}
