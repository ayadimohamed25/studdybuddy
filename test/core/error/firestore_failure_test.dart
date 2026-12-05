import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/core/error/failure.dart';
import 'package:studdybuddy/core/error/firestore_failure.dart';

FirebaseException _firestoreError(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  test('unavailable becomes a NetworkFailure', () {
    final failure = failureFromFirestore(_firestoreError('unavailable'));
    expect(failure, isA<NetworkFailure>());
    expect(failure.message, 'No connection. Try again.');
  });

  test('permission-denied becomes an AuthFailure', () {
    expect(
      failureFromFirestore(_firestoreError('permission-denied')),
      isA<AuthFailure>(),
    );
  });

  test('not-found becomes a NotFoundFailure', () {
    expect(
      failureFromFirestore(_firestoreError('not-found')),
      isA<NotFoundFailure>(),
    );
  });

  test('a Failure is passed through unchanged', () {
    const failure = ValidationFailure('Title is required');
    expect(failureFromFirestore(failure), same(failure));
  });

  test('a timeout becomes a NetworkFailure', () {
    expect(
      failureFromFirestore(TimeoutException('slow')),
      isA<NetworkFailure>(),
    );
  });

  test('anything else becomes an UnknownFailure with a generic message', () {
    final failure = failureFromFirestore(StateError('boom'));

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, 'Something went wrong. Try again.');
  });

  test('an unknown Firestore code is not mistaken for an auth problem', () {
    expect(
      failureFromFirestore(_firestoreError('internal')),
      isA<UnknownFailure>(),
    );
  });
}
