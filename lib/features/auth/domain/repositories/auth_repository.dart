import 'package:flutter_blueprint/core/utils/typedefs.dart';
import 'package:flutter_blueprint/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  FutureEither<User> login({
    required String email,
    required String password,
  });

  FutureEither<User> signup({
    required String name,
    required String email,
    required String password,
  });

  FutureVoid forgotPassword({required String email});

  FutureVoid logout();

  FutureEither<User> getCurrentUser();

  Future<bool> isLoggedIn();
}
