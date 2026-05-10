import 'package:flutter_blueprint_example/core/usecase/usecase.dart';
import 'package:flutter_blueprint_example/core/utils/typedefs.dart';
import 'package:flutter_blueprint_example/features/auth/domain/repositories/auth_repository.dart';

class LogoutUsecase extends UseCase<void, NoParams> {
  LogoutUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureVoid call(NoParams params) {
    return _repository.logout();
  }
}
