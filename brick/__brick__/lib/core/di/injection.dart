// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  DEPENDENCY INJECTION (GetIt)                                             ║
// ║                                                                            ║
// ║  All registrations live in configureDependencies() below, top-down:       ║
// ║    1. External (Dio, FlutterSecureStorage, etc.)                           ║
// ║    2. Core services (network, cache, etc.)                                 ║
// ║    3. Data sources                                                         ║
// ║    4. Repositories                                                         ║
// ║    5. Use cases                                                            ║
// ║    6. Blocs (registerFactory — new instance per request)                   ║
// ║                                                                            ║
// ║  Use registerLazySingleton for shared services, registerFactory for       ║
// ║  things that should be recreated each time (blocs, page-scoped state).    ║
// ║                                                                            ║
// ║  To add a new feature: append below following the same layer order.       ║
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
import 'package:{{project_name.snakeCase()}}/core/theme/theme_cubit.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/forgot_password_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/login_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/logout_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/usecases/signup_usecase.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
{{#include_cache}}
import 'package:shared_preferences/shared_preferences.dart';
{{/include_cache}}

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<Connectivity>(Connectivity.new);

{{#include_cache}}
  // SharedPreferences (async singleton)
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Cache
  sl.registerLazySingleton<CacheManager>(
    () => SharedPrefsCacheManager(prefs: sl()),
  );
{{/include_cache}}

  // Core
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(secureStorage: sl()),
  );

{{#include_cache}}
  sl.registerLazySingleton<CacheInterceptor>(
    () => CacheInterceptor(cacheManager: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<SyncQueue>(
    () => SyncQueue(prefs: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<SyncQueueInterceptor>(
    () => SyncQueueInterceptor(syncQueue: sl()),
  );
{{/include_cache}}

  sl.registerLazySingleton<Dio>(
    () => DioClient.createDio(
      authInterceptor: sl(),
{{#include_cache}}
      cacheInterceptor: sl(),
      syncQueueInterceptor: sl(),
{{/include_cache}}
    ),
  );

  // Theme
  sl.registerFactory(ThemeCubit.new);

  // Auth - Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(secureStorage: sl()),
  );

  // Auth - Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Auth - Use cases
  sl.registerLazySingleton(() => LoginUsecase(sl()));
  sl.registerLazySingleton(() => SignupUsecase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUsecase(sl()));
  sl.registerLazySingleton(() => LogoutUsecase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUsecase(sl()));

  // Auth - Bloc
  sl.registerFactory(
    () => AuthBloc(
      loginUsecase: sl(),
      signupUsecase: sl(),
      forgotPasswordUsecase: sl(),
      logoutUsecase: sl(),
      getCurrentUserUsecase: sl(),
    ),
  );
}
