// RIVERPOD_FILE
import 'package:{{project_name.snakeCase()}}/core/di/providers.dart';
import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/login_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/logout_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/signup_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  late final LoginUsecase _loginUsecase;
  late final SignupUsecase _signupUsecase;
  late final ForgotPasswordUsecase _forgotPasswordUsecase;
  late final LogoutUsecase _logoutUsecase;
  late final GetCurrentUserUsecase _getCurrentUserUsecase;

  @override
  AuthState build() {
    _loginUsecase = ref.watch(loginUsecaseProvider);
    _signupUsecase = ref.watch(signupUsecaseProvider);
    _forgotPasswordUsecase = ref.watch(forgotPasswordUsecaseProvider);
    _logoutUsecase = ref.watch(logoutUsecaseProvider);
    _getCurrentUserUsecase = ref.watch(getCurrentUserUsecaseProvider);
    return const AuthState.initial();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    final result = await _loginUsecase(
      LoginParams(email: email, password: password),
    );
    result.fold(
      (failure) => state = AuthState.error(message: failure.toString()),
      (user) => state = AuthState.authenticated(user: user),
    );
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    final result = await _signupUsecase(
      SignupParams(name: name, email: email, password: password),
    );
    result.fold(
      (failure) => state = AuthState.error(message: failure.toString()),
      (user) => state = AuthState.authenticated(user: user),
    );
  }

  Future<void> forgotPassword({required String email}) async {
    state = const AuthState.loading();
    final result = await _forgotPasswordUsecase(
      ForgotPasswordParams(email: email),
    );
    result.fold(
      (failure) => state = AuthState.error(message: failure.toString()),
      (_) => state = const AuthState.forgotPasswordSuccess(),
    );
  }

  Future<void> logout() async {
    state = const AuthState.loading();
    final result = await _logoutUsecase(const NoParams());
    result.fold(
      (failure) => state = AuthState.error(message: failure.toString()),
      (_) => state = const AuthState.unauthenticated(),
    );
  }

  Future<void> checkAuthStatus() async {
    state = const AuthState.loading();
    final result = await _getCurrentUserUsecase(const NoParams());
    result.fold(
      (_) => state = const AuthState.unauthenticated(),
      (user) => state = AuthState.authenticated(user: user),
    );
  }
}
