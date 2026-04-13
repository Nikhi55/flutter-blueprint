// RIVERPOD_FILE
import 'package:flutter/foundation.dart';
import 'package:flutter_blueprint/features/auth/presentation/state/riverpod/auth_notifier.dart';
import 'package:flutter_blueprint/features/auth/presentation/state/riverpod/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerNotifierProvider =
    Provider<RouterNotifier>((ref) => RouterNotifier(ref));

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authNotifierProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref _ref;

  bool get isAuthenticated {
    final state = _ref.read(authNotifierProvider);
    return state is AuthAuthenticated;
  }
}
