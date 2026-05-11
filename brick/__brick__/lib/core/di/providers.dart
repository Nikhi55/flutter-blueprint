// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  DEPENDENCY INJECTION (Riverpod)                                          ║
// ║                                                                            ║
// ║  All providers live here, top-down by layer:                              ║
// ║    1. External (Dio, SharedPreferences, etc.)                              ║
// ║    2. Core services (network, cache, etc.)                                 ║
// ║    3. Data sources                                                         ║
// ║    4. Repositories                                                         ║
// ║    5. Use cases                                                            ║
// ║                                                                            ║
// ║  Notifiers DO NOT live here — they live next to their state file in       ║
// ║  features/<feature>/presentation/state/.                                   ║
// ║                                                                            ║
// ║  To add a new feature's providers: append below in the order above.       ║
// ║  See docs/ADDING_A_FEATURE.md for a worked example.                       ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
{{#include_cache}}
import 'package:{{project_name.snakeCase()}}/core/cache/cache_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/cache_manager.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/sync_queue.dart';
{{/include_cache}}
import 'package:{{project_name.snakeCase()}}/core/network/auth_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/network/dio_client.dart';
import 'package:{{project_name.snakeCase()}}/core/network/network_info.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/login_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/logout_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/signup_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
{{#include_cache}}
import 'package:shared_preferences/shared_preferences.dart';
{{/include_cache}}

// External
final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final connectivityProvider = Provider<Connectivity>(
  (ref) => Connectivity(),
);

{{#include_cache}}
/// Must be overridden in main.dart with the resolved SharedPreferences instance.
/// Example: ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)])
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main.dart'),
);

final cacheManagerProvider = Provider<CacheManager>(
  (ref) => SharedPrefsCacheManager(prefs: ref.watch(sharedPreferencesProvider)),
);

final cacheInterceptorProvider = Provider<CacheInterceptor>(
  (ref) => CacheInterceptor(
    cacheManager: ref.watch(cacheManagerProvider),
    networkInfo: ref.watch(networkInfoProvider),
  ),
);

final syncQueueProvider = Provider<SyncQueue>(
  (ref) => SyncQueue(
    prefs: ref.watch(sharedPreferencesProvider),
    networkInfo: ref.watch(networkInfoProvider),
  ),
);

final syncQueueInterceptorProvider = Provider<SyncQueueInterceptor>(
  (ref) => SyncQueueInterceptor(syncQueue: ref.watch(syncQueueProvider)),
);
{{/include_cache}}

// Core - Network
final authInterceptorProvider = Provider<AuthInterceptor>(
  (ref) => AuthInterceptor(secureStorage: ref.watch(secureStorageProvider)),
);

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfoImpl(connectivity: ref.watch(connectivityProvider)),
);

final dioProvider = Provider<Dio>(
  (ref) => DioClient.createDio(
    authInterceptor: ref.watch(authInterceptorProvider),
{{#include_cache}}
    cacheInterceptor: ref.watch(cacheInterceptorProvider),
    syncQueueInterceptor: ref.watch(syncQueueInterceptorProvider),
{{/include_cache}}
  ),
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
