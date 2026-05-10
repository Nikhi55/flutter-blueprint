import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/entities/user.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase extends UseCase<User, NoParams> {
  GetCurrentUserUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<User> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
