import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/domain/usecases/watch_auth_state.dart';

import '../../helpers.dart';

void main() {
  late MockAuthRepository repository;
  late WatchAuthState watchAuthState;

  setUp(() {
    repository = MockAuthRepository();
    watchAuthState = WatchAuthState(repository);
  });

  test('emits the users from the repository stream', () {
    when(
      () => repository.authStateChanges(),
    ).thenAnswer((_) => Stream.fromIterable([null, tUser]));

    expect(watchAuthState(), emitsInOrder([null, tUser]));
  });

  test('forwards errors from the repository stream', () {
    when(
      () => repository.authStateChanges(),
    ).thenAnswer((_) => Stream.error(const AuthFailure('Session error')));

    expect(watchAuthState(), emitsError(isA<AuthFailure>()));
  });
}
