import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/send_password_reset.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late SendPasswordReset sendPasswordReset;

  setUp(() {
    repository = MockAuthRepository();
    sendPasswordReset = SendPasswordReset(repository);
  });

  test('sends the reset email to the normalized address', () async {
    when(
      () => repository.sendPasswordReset(email: 'ana@mail.com'),
    ).thenAnswer((_) async {});

    await sendPasswordReset(email: ' Ana@Mail.com');

    verify(() => repository.sendPasswordReset(email: 'ana@mail.com')).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.sendPasswordReset(email: any(named: 'email')),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(
      () => sendPasswordReset(email: 'ana@mail.com'),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('throws ValidationFailure on an invalid email, no call', () {
    expect(
      () => sendPasswordReset(email: 'nope'),
      throwsA(isA<ValidationFailure>()),
    );
    verifyNever(() => repository.sendPasswordReset(email: any(named: 'email')));
  });
}
