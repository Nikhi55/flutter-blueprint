import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';

class ForgotPasswordUsecase extends UseCase<void, ForgotPasswordParams> {
  ForgotPasswordUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureVoid call(ForgotPasswordParams params) {
    return _repository.forgotPassword(email: params.email);
  }
}

class ForgotPasswordParams {
  const ForgotPasswordParams({required this.email});

  final String email;
}
