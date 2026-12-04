import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/sign_out.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late SignOut signOut;

  setUp(() {
    repository = MockAuthRepository();
    signOut = SignOut(repository);
  });

  test('signs out through the repository', () async {
    when(() => repository.signOut()).thenAnswer((_) async {});

    await signOut();

    verify(() => repository.signOut()).called(1);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.signOut(),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => signOut(), throwsA(isA<NetworkFailure>()));
  });
}
