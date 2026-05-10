// RIVERPOD_FILE
import 'package:flutter/foundation.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_notifier.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/riverpod/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerNotifierProvider =
    Provider<RouterNotifier>(RouterNotifier.new);

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authNotifierProvider, (_, _) => notifyListeners());
  }

  final Ref _ref;

  bool get isAuthenticated {
    final state = _ref.read(authNotifierProvider);
    return state is AuthAuthenticated;
  }
}
