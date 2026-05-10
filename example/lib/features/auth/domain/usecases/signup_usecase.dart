import 'package:flutter_blueprint_example/core/usecase/usecase.dart';
import 'package:flutter_blueprint_example/core/utils/typedefs.dart';
import 'package:flutter_blueprint_example/features/auth/domain/entities/user.dart';
import 'package:flutter_blueprint_example/features/auth/domain/repositories/auth_repository.dart';

class SignupUsecase extends UseCase<User, SignupParams> {
  SignupUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<User> call(SignupParams params) {
    return _repository.signup(
      name: params.name,
      email: params.email,
      password: params.password,
    );
  }
}

class SignupParams {
  const SignupParams({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}
