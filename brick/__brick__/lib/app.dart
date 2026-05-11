// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ROOT WIDGET                                                              ║
// ║                                                                            ║
// ║  Wires the three things every app needs:                                  ║
// ║    • Theme       (core/theme/app_theme.dart — edit colors there)          ║
// ║    • Router      (core/router/app_router.dart — add routes there)         ║
// ║    • State root  ({{#use_riverpod}}Riverpod ProviderScope is in main.dart{{/use_riverpod}}{{#use_bloc}}MultiBlocProvider here{{/use_bloc}})
// ║                                                                            ║
// ║  Common changes:                                                           ║
// ║    • Change app name:    edit AppConstants.appName                         ║
// ║    • Disable banner:     debugShowCheckedModeBanner is already false       ║
// ║    • Add localization:   add localizationsDelegates + supportedLocales     ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter/material.dart';
{{#use_bloc}}
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/core/di/injection.dart';
import 'package:{{project_name.snakeCase()}}/core/router/router_notifier.dart';
import 'package:{{project_name.snakeCase()}}/core/theme/theme_cubit.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_event.dart';
{{/use_bloc}}
{{#use_riverpod}}
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/core/router/router_notifier.dart';
import 'package:{{project_name.snakeCase()}}/core/theme/theme_provider.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_notifier.dart';
{{/use_riverpod}}
import 'package:{{project_name.snakeCase()}}/core/constants/app_constants.dart';
{{#include_debug}}
import 'package:{{project_name.snakeCase()}}/core/debug/debug_overlay.dart';
{{/include_debug}}
import 'package:{{project_name.snakeCase()}}/core/router/app_router.dart';
import 'package:{{project_name.snakeCase()}}/core/theme/app_theme.dart';

{{#use_riverpod}}
class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    final notifier = ref.read(routerNotifierProvider);
    _appRouter = AppRouter(notifier: notifier);

    // Check auth status on app start
    Future.microtask(
      () => ref.read(authNotifierProvider.notifier).checkAuthStatus(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: _appRouter.router,
{{#include_debug}}
      builder: (context, child) => DebugOverlay(
        child: child ?? const SizedBox.shrink(),
      ),
{{/include_debug}}
    );
  }
}
{{/use_riverpod}}
{{#use_bloc}}
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthBloc _authBloc;
  late final ThemeCubit _themeCubit;
  late final RouterNotifier _routerNotifier;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();
    _themeCubit = sl<ThemeCubit>();
    _routerNotifier = RouterNotifier(authBloc: _authBloc);
    _appRouter = AppRouter(notifier: _routerNotifier);

    // Check auth status on app start
    _authBloc.add(const AuthEvent.checkAuthStatus());
  }

  @override
  void dispose() {
    _routerNotifier.dispose();
    _authBloc.close();
    _themeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _themeCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        bloc: _themeCubit,
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            routerConfig: _appRouter.router,
{{#include_debug}}
            builder: (context, child) => DebugOverlay(
              child: child ?? const SizedBox.shrink(),
            ),
{{/include_debug}}
          );
        },
      ),
    );
  }
}
{{/use_bloc}}
