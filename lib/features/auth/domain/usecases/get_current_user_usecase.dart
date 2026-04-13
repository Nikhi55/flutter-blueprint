import 'package:flutter_blueprint/core/usecase/usecase.dart';
import 'package:flutter_blueprint/core/utils/typedefs.dart';
import 'package:flutter_blueprint/features/auth/domain/entities/user.dart';
import 'package:flutter_blueprint/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase extends UseCase<User, NoParams> {
  GetCurrentUserUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<User> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
