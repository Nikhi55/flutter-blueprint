// RIVERPOD_FILE
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_blueprint/core/network/auth_interceptor.dart';
import 'package:flutter_blueprint/core/network/dio_client.dart';
import 'package:flutter_blueprint/core/network/network_info.dart';
import 'package:flutter_blueprint/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:flutter_blueprint/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_blueprint/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_blueprint/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_blueprint/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:flutter_blueprint/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_blueprint/features/auth/domain/usecases/login_usecase.dart';
import 'package:flutter_blueprint/features/auth/domain/usecases/logout_usecase.dart';
import 'package:flutter_blueprint/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// External
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final connectivityProvider = Provider<Connectivity>(
  (ref) => Connectivity(),
);

// Core - Network
final authInterceptorProvider = Provider<AuthInterceptor>(
  (ref) => AuthInterceptor(secureStorage: ref.watch(secureStorageProvider)),
);

final dioProvider = Provider<Dio>(
  (ref) => DioClient.createDio(authInterceptor: ref.watch(authInterceptorProvider)),
);

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfoImpl(connectivity: ref.watch(connectivityProvider)),
);

// Auth - Data sources
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(dioProvider)),
);

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSourceImpl(secureStorage: ref.watch(secureStorageProvider)),
);

// Auth - Repository
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  ),
);

// Auth - Use cases
final loginUsecaseProvider = Provider<LoginUsecase>(
  (ref) => LoginUsecase(ref.watch(authRepositoryProvider)),
);

final signupUsecaseProvider = Provider<SignupUsecase>(
  (ref) => SignupUsecase(ref.watch(authRepositoryProvider)),
);

final forgotPasswordUsecaseProvider = Provider<ForgotPasswordUsecase>(
  (ref) => ForgotPasswordUsecase(ref.watch(authRepositoryProvider)),
);

final logoutUsecaseProvider = Provider<LogoutUsecase>(
  (ref) => LogoutUsecase(ref.watch(authRepositoryProvider)),
);

final getCurrentUserUsecaseProvider = Provider<GetCurrentUserUsecase>(
  (ref) => GetCurrentUserUsecase(ref.watch(authRepositoryProvider)),
);
