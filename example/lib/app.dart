// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ROOT WIDGET                                                              ║
// ║                                                                            ║
// ║  Wires the three things every app needs:                                  ║
// ║    • Theme       (core/theme/app_theme.dart — edit colors there)          ║
// ║    • Router      (core/router/app_router.dart — add routes there)         ║
// ║    • State root  (Riverpod ProviderScope is in main.dart)
// ║                                                                            ║
// ║  Common changes:                                                           ║
// ║    • Change app name:    edit AppConstants.appName                         ║
// ║    • Disable banner:     debugShowCheckedModeBanner is already false       ║
// ║    • Add localization:   add localizationsDelegates + supportedLocales     ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blueprint_example/core/router/router_notifier.dart';
import 'package:flutter_blueprint_example/core/theme/theme_provider.dart';
import 'package:flutter_blueprint_example/features/auth/presentation/state/riverpod/auth_notifier.dart';

import 'package:flutter_blueprint_example/core/constants/app_constants.dart';

import 'package:flutter_blueprint_example/core/debug/debug_overlay.dart';

import 'package:flutter_blueprint_example/core/router/app_router.dart';
import 'package:flutter_blueprint_example/core/theme/app_theme.dart';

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

      builder: (context, child) => DebugOverlay(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
