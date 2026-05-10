// BLOC_FILE
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/login_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/logout_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/signup_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_event.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUsecase loginUsecase,
    required SignupUsecase signupUsecase,
    required ForgotPasswordUsecase forgotPasswordUsecase,
    required LogoutUsecase logoutUsecase,
    required GetCurrentUserUsecase getCurrentUserUsecase,
  })  : _loginUsecase = loginUsecase,
        _signupUsecase = signupUsecase,
        _forgotPasswordUsecase = forgotPasswordUsecase,
        _logoutUsecase = logoutUsecase,
        _getCurrentUserUsecase = getCurrentUserUsecase,
        super(const AuthState.initial()) {
    on<AuthLoginEvent>(_onLogin);
    on<AuthSignupEvent>(_onSignup);
    on<AuthForgotPasswordEvent>(_onForgotPassword);
    on<AuthLogoutEvent>(_onLogout);
    on<AuthCheckStatusEvent>(_onCheckAuthStatus);
  }

  final LoginUsecase _loginUsecase;
  final SignupUsecase _signupUsecase;
  final ForgotPasswordUsecase _forgotPasswordUsecase;
  final LogoutUsecase _logoutUsecase;
  final GetCurrentUserUsecase _getCurrentUserUsecase;

  Future<void> _onLogin(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _loginUsecase(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthState.error(message: failure.toString())),
      (user) => emit(AuthState.authenticated(user: user)),
    );
  }

  Future<void> _onSignup(
    AuthSignupEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _signupUsecase(
      SignupParams(name: event.name, email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthState.error(message: failure.toString())),
      (user) => emit(AuthState.authenticated(user: user)),
    );
  }

  Future<void> _onForgotPassword(
    AuthForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _forgotPasswordUsecase(
      ForgotPasswordParams(email: event.email),
    );
    result.fold(
      (failure) => emit(AuthState.error(message: failure.toString())),
      (_) => emit(const AuthState.forgotPasswordSuccess()),
    );
  }

  Future<void> _onLogout(
    AuthLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _logoutUsecase(const NoParams());
    result.fold(
      (failure) => emit(AuthState.error(message: failure.toString())),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  Future<void> _onCheckAuthStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _getCurrentUserUsecase(const NoParams());
    result.fold(
      (_) => emit(const AuthState.unauthenticated()),
      (user) => emit(AuthState.authenticated(user: user)),
    );
  }
}
