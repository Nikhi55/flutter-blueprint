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
