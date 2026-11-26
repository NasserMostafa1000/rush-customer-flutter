import 'package:dartz/dartz.dart';

import '../errors/failures.dart';

/// Common type aliases used across layers.
typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = Future<Either<Failure, void>>;
typedef DataMap = Map<String, dynamic>;
