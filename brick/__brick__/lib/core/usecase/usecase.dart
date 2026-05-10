import 'package:{{project_name.snakeCase()}}/core/utils/typedefs.dart';

// Single-method abstract is intentional: provides a uniform `call(params)`
// contract enforced across all use cases.
// ignore: one_member_abstracts
abstract class UseCase<T, Params> {
  FutureEither<T> call(Params params);
}

class NoParams {
  const NoParams();
}
