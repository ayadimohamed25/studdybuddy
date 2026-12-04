import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/register.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late Register register;

  setUp(() {
    repository = MockAuthRepository();
    register = Register(repository);
  });

  test('registers with a trimmed name and normalized email', () async {
    when(
      () => repository.register(
        name: 'Ana',
        email: 'ana@mail.com',
        password: 'secret12',
      ),
    ).thenAnswer((_) async => tUser);

    final user = await register(
      name: ' Ana ',
      email: 'ANA@mail.com ',
      password: 'secret12',
      confirmPassword: 'secret12',
    );

    expect(user, tUser);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('This email is already used'));

    expect(
      () => register(
        name: 'Ana',
        email: 'ana@mail.com',
        password: 'secret12',
        confirmPassword: 'secret12',
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure on mismatched confirmation, no call', () {
    expect(
      () => register(
        name: 'Ana',
        email: 'ana@mail.com',
        password: 'secret12',
        confirmPassword: 'other123',
      ),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
