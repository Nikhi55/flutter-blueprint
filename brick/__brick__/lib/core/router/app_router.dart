// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  ROUTER                                                                   ║
// ║                                                                            ║
// ║  GoRouter setup with auth-aware redirects.                                ║
// ║                                                                            ║
// ║  To add a route:                                                          ║
// ║    1. Add a name constant to core/router/route_names.dart                 ║
// ║    2. Add a GoRoute below in _routes                                      ║
// ║    3. If the route requires auth, the redirect logic already handles it   ║
// ║       — just don't add the path to the `unauthRoutes` set                 ║
// ║                                                                            ║
// ║  Deep linking:                                                            ║
// ║    Already supported by GoRouter. Add android intent-filters and iOS      ║
// ║    associated domains in the platform manifests to handle external URLs.  ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:flutter/material.dart';
{{#use_bloc}}
import 'package:{{project_name.snakeCase()}}/core/router/router_notifier.dart';
{{/use_bloc}}
{{#use_riverpod}}
import 'package:{{project_name.snakeCase()}}/core/router/router_notifier.dart';
{{/use_riverpod}}
import 'package:{{project_name.snakeCase()}}/core/router/route_names.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/pages/login_page.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/pages/signup_page.dart';
import 'package:{{project_name.snakeCase()}}/features/home/presentation/pages/home_page.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter({required RouterNotifier notifier}) : _notifier = notifier;

  final RouterNotifier _notifier;

  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: _notifier,
    initialLocation: RoutePaths.home,
    redirect: _redirect,
    routes: _routes,
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final isAuthenticated = _notifier.isAuthenticated;
    final isOnAuthPage = state.matchedLocation == RoutePaths.login ||
        state.matchedLocation == RoutePaths.signup ||
        state.matchedLocation == RoutePaths.forgotPassword;

    if (!isAuthenticated && !isOnAuthPage) {
      return RoutePaths.login;
    }

    if (isAuthenticated && isOnAuthPage) {
      return RoutePaths.home;
    }

    return null;
  }

  List<RouteBase> get _routes => [
        GoRoute(
          path: RoutePaths.home,
          name: RouteNames.home,
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: RoutePaths.login,
          name: RouteNames.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: RoutePaths.signup,
          name: RouteNames.signup,
          builder: (context, state) => const SignupPage(),
        ),
        GoRoute(
          path: RoutePaths.forgotPassword,
          name: RouteNames.forgotPassword,
          builder: (context, state) => const ForgotPasswordPage(),
        ),
      ];
}
