import 'package:flutter_blueprint_example/core/usecase/usecase.dart';
import 'package:flutter_blueprint_example/core/utils/typedefs.dart';
import 'package:flutter_blueprint_example/features/auth/domain/entities/user.dart';
import 'package:flutter_blueprint_example/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase extends UseCase<User, NoParams> {
  GetCurrentUserUsecase(this._repository);

  final AuthRepository _repository;

  @override
  FutureEither<User> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
