// BLOC_FILE
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
// CACHE_START
import 'package:{{project_name.snakeCase()}}/core/cache/cache_interceptor.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/cache_manager.dart';
import 'package:{{project_name.snakeCase()}}/core/cache/sync_queue.dart';
// CACHE_END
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
// CACHE_START
import 'package:shared_preferences/shared_preferences.dart';
// CACHE_END

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<Connectivity>(Connectivity.new);

  // CACHE_START
  // SharedPreferences (async singleton)
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // Cache
  sl.registerLazySingleton<CacheManager>(
    () => SharedPrefsCacheManager(prefs: sl()),
  );
  // CACHE_END

  // Core
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );
  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(secureStorage: sl()),
  );

  // CACHE_START
  sl.registerLazySingleton<CacheInterceptor>(
    () => CacheInterceptor(cacheManager: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<SyncQueue>(
    () => SyncQueue(prefs: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton<SyncQueueInterceptor>(
    () => SyncQueueInterceptor(syncQueue: sl()),
  );
  // CACHE_END

  sl.registerLazySingleton<Dio>(
    () => DioClient.createDio(
      authInterceptor: sl(),
      // CACHE_START
      cacheInterceptor: sl(),
      syncQueueInterceptor: sl(),
      // CACHE_END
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
