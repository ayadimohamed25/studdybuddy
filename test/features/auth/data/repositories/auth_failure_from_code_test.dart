import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/features/auth/data/repositories/auth_repository_impl.dart';

void main() {
  test('wrong credentials never say which field is wrong', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
      'invalid-email',
      'user-disabled',
    ]) {
      final failure = authFailureFromCode(code);
      expect(failure, isA<AuthFailure>(), reason: code);
      expect(failure.message, 'Wrong email or password', reason: code);
    }
  });

  test('email-already-in-use maps to the spec message', () {
    expect(
      authFailureFromCode('email-already-in-use').message,
      'This email is already used',
    );
  });

  test('network-request-failed maps to a NetworkFailure', () {
    final failure = authFailureFromCode('network-request-failed');
    expect(failure, isA<NetworkFailure>());
    expect(failure.message, 'No connection. Try again.');
  });

  test('too-many-requests maps to the wait message', () {
    expect(
      authFailureFromCode('too-many-requests').message,
      'Too many attempts. Wait a moment.',
    );
  });

  test('an unknown code maps to an UnknownFailure with a generic message', () {
    final failure = authFailureFromCode('something-new');

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, 'Something went wrong. Try again.');
  });
}
