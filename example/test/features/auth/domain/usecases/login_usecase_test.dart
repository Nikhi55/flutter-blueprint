import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_blueprint_example/core/error/failures.dart';
import 'package:flutter_blueprint_example/features/auth/domain/entities/user.dart';
import 'package:flutter_blueprint_example/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_blueprint_example/features/auth/domain/usecases/login_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUsecase usecase;
  late _MockAuthRepository repository;

  const tUser = User(id: '1', email: 'a@b.com', name: 'Ada');
  const tParams = LoginParams(email: 'a@b.com', password: 'hunter22');

  setUp(() {
    repository = _MockAuthRepository();
    usecase = LoginUsecase(repository);
  });

  test(
    'forwards to AuthRepository.login and returns User on success',
    () async {
      when(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Right(tUser));

      final result = await usecase(tParams);

      expect(result, const Right<Failure, User>(tUser));
      verify(
        () => repository.login(
          email: tParams.email,
          password: tParams.password,
        ),
      ).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test('forwards Failure from repository on error', () async {
    const failure = Failure.auth(message: 'Invalid credentials');
    when(
      () => repository.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Left(failure));

    final result = await usecase(tParams);

    expect(result, const Left<Failure, User>(failure));
  });
}
