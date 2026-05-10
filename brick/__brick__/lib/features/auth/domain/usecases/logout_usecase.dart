import 'package:{{project_name.snakeCase()}}/core/usecase/usecase.dart';
import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';
import 'package:{{project_name.snakeCase()}}/features/auth/domain/repositories/auth_repository.dart';

class LogoutUsecase extends UseCase<void, NoParams> {
  LogoutUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureVoid call(NoParams params) {
    return _repository.logout();
  }
}
