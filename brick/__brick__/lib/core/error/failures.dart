// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  FAILURE TYPES                                                            ║
// ║                                                                            ║
// ║  The semantic errors your app cares about. Use cases return               ║
// ║  Either<Failure, T>; presentation only ever sees a Failure, never raw      ║
// ║  DioException / FormatException.                                          ║
// ║                                                                            ║
// ║  To add a new failure type:                                               ║
// ║    1. Add a factory below: `const factory Failure.myNew(...) = MyNew;`    ║
// ║    2. Update the conversion in repository impls (see auth_repository_impl) ║
// ║    3. Handle it in UI via pattern matching                                 ║
// ║                                                                            ║
// ║  Pattern match like:                                                       ║
// ║    switch (failure) {                                                     ║
// ║      ServerFailure(:final message) => ...,                                 ║
// ║      NetworkFailure() => ...,                                              ║
// ║      AuthFailure(:final message) => ...,                                   ║
// ║    }                                                                       ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class Failure with _$Failure {
  const factory Failure.server({
    required String message,
    int? statusCode,
  }) = ServerFailure;

  const factory Failure.network({
    String? message,
  }) = NetworkFailure;

  const factory Failure.cache({
    String? message,
  }) = CacheFailure;

  const factory Failure.auth({
    required String message,
  }) = AuthFailure;

  const factory Failure.validation({
    required Map<String, List<String>> errors,
  }) = ValidationFailure;

  const factory Failure.unknown({
    String? message,
  }) = UnknownFailure;
}
