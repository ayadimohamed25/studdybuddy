import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import 'failure.dart';

/// Turns an error thrown by a Firestore call into a user-safe [Failure].
///
/// Used by the data layer only. It maps errors; it never calls Firebase.
Failure failureFromFirestore(Object error) => switch (error) {
  Failure() => error,
  FirebaseException(code: 'unavailable') ||
  TimeoutException() => const NetworkFailure('No connection. Try again.'),
  FirebaseException(code: 'permission-denied' || 'unauthenticated') =>
    const AuthFailure('You are signed out. Sign in again.'),
  FirebaseException(code: 'not-found') => const NotFoundFailure(
    'This item no longer exists',
  ),
  _ => const AuthFailure('Something went wrong. Try again.'),
};
