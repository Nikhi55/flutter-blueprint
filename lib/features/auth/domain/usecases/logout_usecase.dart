import 'package:flutter_blueprint/core/usecase/usecase.dart';
import 'package:flutter_blueprint/core/utils/typedefs.dart';
import 'package:flutter_blueprint/features/auth/domain/repositories/auth_repository.dart';

class LogoutUsecase extends UseCase<void, NoParams> {
  LogoutUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureVoid call(NoParams params) {
    return _repository.logout();
  }
}
