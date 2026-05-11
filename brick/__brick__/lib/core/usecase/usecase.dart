// ╔══════════════════════════════════════════════════════════════════════════╗
// ║  USE CASE CONTRACT                                                        ║
// ║                                                                            ║
// ║  Every use case in the app implements this. Single `call(params)` method  ║
// ║  forces a uniform shape across the codebase: one verb, one params object, ║
// ║  Either<Failure, T> return.                                                ║
// ║                                                                            ║
// ║  Example:                                                                  ║
// ║    class LoginUsecase implements UseCase<User, LoginParams> {              ║
// ║      LoginUsecase(this._repo);                                             ║
// ║      final AuthRepository _repo;                                           ║
// ║      Future<Either<Failure, User>> call(LoginParams params) =>             ║
// ║          _repo.login(email: params.email, password: params.password);      ║
// ║    }                                                                       ║
// ║                                                                            ║
// ║  For use cases that take no input, use NoParams:                           ║
// ║    class GetCurrentUserUsecase implements UseCase<User, NoParams> { ... }  ║
// ╚══════════════════════════════════════════════════════════════════════════╝

import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';

// Single-method abstract is intentional: provides a uniform call(params)
// contract enforced across every use case in the app.
// ignore: one_member_abstracts
abstract class UseCase<T, Params> {
  FutureEither<T> call(Params params);
}

class NoParams {
  const NoParams();
}
