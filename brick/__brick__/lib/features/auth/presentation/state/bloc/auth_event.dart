// BLOC_FILE
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

@Freezed(fromJson: false, toJson: false)
abstract class AuthEvent with _$AuthEvent {
  const factory AuthEvent.login({
    required String email,
    required String password,
  }) = AuthLoginEvent;

  const factory AuthEvent.signup({
    required String name,
    required String email,
    required String password,
  }) = AuthSignupEvent;

  const factory AuthEvent.forgotPassword({
    required String email,
  }) = AuthForgotPasswordEvent;

  const factory AuthEvent.logout() = AuthLogoutEvent;

  const factory AuthEvent.checkAuthStatus() = AuthCheckStatusEvent;
}
