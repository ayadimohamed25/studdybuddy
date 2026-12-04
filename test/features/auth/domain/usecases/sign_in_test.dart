import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/sign_in.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late SignIn signIn;

  setUp(() {
    repository = MockAuthRepository();
    signIn = SignIn(repository);
  });

  test('signs in with a trimmed, lowercased email', () async {
    when(
      () => repository.signIn(email: 'ana@mail.com', password: 'secret12'),
    ).thenAnswer((_) async => tUser);

    final user = await signIn(email: ' Ana@Mail.com ', password: 'secret12');

    expect(user, tUser);
  });

  test('rethrows the AuthFailure from the repository', () {
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const AuthFailure('Wrong email or password'));

    expect(
      () => signIn(email: 'ana@mail.com', password: 'bad-pass'),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('throws ValidationFailure and never calls the repository', () {
    expect(
      () => signIn(email: 'not-an-email', password: ''),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });
}
