import 'package:dartz/dartz.dart';
import 'package:flutter_blueprint/core/error/failures.dart';

typedef EitherFailure<T> = Either<Failure, T>;
typedef FutureEither<T> = Future<EitherFailure<T>>;
typedef FutureVoid = Future<Either<Failure, void>>;
