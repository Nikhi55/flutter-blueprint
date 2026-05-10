import 'package:flutter_blueprint_example/core/usecase/usecase.dart';
import 'package:flutter_blueprint_example/core/utils/typedefs.dart';
import 'package:flutter_blueprint_example/features/auth/domain/entities/user.dart';
import 'package:flutter_blueprint_example/features/auth/domain/repositories/auth_repository.dart';

class LoginUsecase extends UseCase<User, LoginParams> {
  LoginUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<User> call(LoginParams params) {
    return _repository.login(
      email: params.email,
      password: params.password,
    );
  }
}

class LoginParams {
  const LoginParams({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}
