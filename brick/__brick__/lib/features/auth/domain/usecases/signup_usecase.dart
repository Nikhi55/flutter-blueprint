import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/entities/user.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';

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
