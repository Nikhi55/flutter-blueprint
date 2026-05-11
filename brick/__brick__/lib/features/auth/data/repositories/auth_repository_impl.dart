// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  REPOSITORY IMPLEMENTATION (reference)                                    ║
// ║                                                                            ║
// ║  This is the pattern to copy when adding a feature. Three responsibilities:║
// ║    1. Map DTOs (UserModel) → entities (User) via toEntity()               ║
// ║    2. Catch exceptions from data sources, convert to typed Failures       ║
// ║    3. Decide between remote and local based on connectivity                ║
// ║                                                                            ║
// ║  The pattern: try → call data source → map to entity → wrap in Right.     ║
// ║                Catch typed exceptions → wrap in Left(Failure.xxx).         ║
// ║                                                                            ║
// ║  See docs/ADDING_A_FEATURE.md for a walkthrough of copying this pattern.  ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:dartz/dartz.dart';
import 'package:{{project_name.snakeCase()}}/core/error/exceptions.dart';
import 'package:{{project_name.snakeCase()}}/core/error/failures.dart';
import 'package:{{project_name.snakeCase()}}/core/network/network_info.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/models/login_request_model.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/models/signup_request_model.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/models/user_model.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/entities/user.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  FutureEither<User> login({
    required String email,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(Failure.network(message: 'No internet connection'));
    }

    try {
      final response = await _remoteDataSource.login(
        LoginRequestModel(email: email, password: password),
      );

      await _localDataSource.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _localDataSource.saveUser(response.user);

      return Right(response.user.toEntity());
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      return Left(Failure.auth(message: e.message));
    } on Object catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }

  @override
  FutureEither<User> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!await _networkInfo.isConnected) {
      return const Left(Failure.network(message: 'No internet connection'));
    }

    try {
      final response = await _remoteDataSource.signup(
        SignupRequestModel(name: name, email: email, password: password),
      );

      await _localDataSource.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _localDataSource.saveUser(response.user);

      return Right(response.user.toEntity());
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message, statusCode: e.statusCode));
    } on Object catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }

  @override
  FutureVoid forgotPassword({required String email}) async {
    if (!await _networkInfo.isConnected) {
      return const Left(Failure.network(message: 'No internet connection'));
    }

    try {
      await _remoteDataSource.forgotPassword({'email': email});
      return const Right(null);
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message, statusCode: e.statusCode));
    } on Object catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }

  @override
  FutureVoid logout() async {
    try {
      await _remoteDataSource.logout();
    } on Object catch (_) {
      // Ignore network errors during logout
    }

    await _localDataSource.clearTokens();
    await _localDataSource.clearUser();
    return const Right(null);
  }

  @override
  FutureEither<User> getCurrentUser() async {
    if (!await _networkInfo.isConnected) {
      // Try cached user when offline
      final cachedUser = await _localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }
      return const Left(Failure.network(message: 'No internet connection'));
    }

    try {
      final user = await _remoteDataSource.getCurrentUser();
      await _localDataSource.saveUser(user);
      return Right(user.toEntity());
    } on ServerException catch (e) {
      return Left(Failure.server(message: e.message, statusCode: e.statusCode));
    } on AuthException catch (e) {
      return Left(Failure.auth(message: e.message));
    } on Object catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }

  @override
  Future<bool> isLoggedIn() {
    return _localDataSource.hasToken();
  }
}
