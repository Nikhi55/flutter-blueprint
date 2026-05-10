// BLOC_FILE
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/presentation/state/bloc/auth_state.dart';

class RouterNotifier extends ChangeNotifier {
  RouterNotifier({required AuthBloc authBloc}) : _authBloc = authBloc {
    _subscription = _authBloc.stream.listen((_) => notifyListeners());
  }

  final AuthBloc _authBloc;
  late final StreamSubscription<AuthState> _subscription;

  bool get isAuthenticated => _authBloc.state is AuthAuthenticated;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
