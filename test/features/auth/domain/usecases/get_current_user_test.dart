import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/get_current_user.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late GetCurrentUser getCurrentUser;

  setUp(() {
    repository = MockAuthRepository();
    getCurrentUser = GetCurrentUser(repository);
  });

  test('returns the current user', () async {
    when(() => repository.currentUser()).thenAnswer((_) async => tUser);

    expect(await getCurrentUser(), tUser);
  });

  test('rethrows the Failure from the repository', () {
    when(
      () => repository.currentUser(),
    ).thenThrow(const NetworkFailure('No connection. Try again.'));

    expect(() => getCurrentUser(), throwsA(isA<NetworkFailure>()));
  });
}
