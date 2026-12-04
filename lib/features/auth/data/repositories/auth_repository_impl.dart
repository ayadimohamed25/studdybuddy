import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/app_user_model.dart';

const String _wrongCredentials = 'Wrong email or password';
const String _noConnection = 'No connection. Try again.';
const String _generic = 'Something went wrong. Try again.';

/// Maps a Firebase Auth or Firestore error code to a user-safe [Failure].
///
/// Wrong-credential codes share one message so the user never learns
/// whether the email or the password was wrong.
Failure authFailureFromCode(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-email' ||
  'user-disabled' => const AuthFailure(_wrongCredentials),
  'email-already-in-use' => const AuthFailure('This email is already used'),
  'weak-password' => const AuthFailure('Choose a stronger password'),
  'network-request-failed' ||
  'unavailable' => const NetworkFailure(_noConnection),
  'too-many-requests' => const AuthFailure('Too many attempts. Wait a moment.'),
  _ => const AuthFailure(_generic),
};

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._auth, this._firestore);

  static const Duration _writeTimeout = Duration(seconds: 10);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  StreamController<AppUser?>? _authController;
  StreamSubscription<User?>? _authSubscription;

  /// True while [register] is creating the account and its profile. Auth
  /// events are held back meanwhile, so the router doesn't leave the register
  /// page for a half-created account.
  bool _registering = false;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<AppUser?> authStateChanges() {
    final controller = _authController ??= StreamController<AppUser?>.broadcast(
      onListen: _listenToFirebase,
      onCancel: _stopListening,
    );
    return controller.stream;
  }

  void _listenToFirebase() {
    _authSubscription = _auth.authStateChanges().listen(
      (user) {
        if (!_registering) _authController?.add(_toAppUser(user));
      },
      onError: (Object error, StackTrace stackTrace) =>
          _authController?.addError(_mapError(error), stackTrace),
    );
  }

  Future<void> _stopListening() async {
    await _authSubscription?.cancel();
    _authSubscription = null;
  }

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final data = (await _users.doc(user.uid).get()).data();
      if (data == null) return _toAppUser(user);
      final model = AppUserModel.fromMap(user.uid, data);
      return AppUser(
        id: user.uid,
        email: user.email ?? model.email,
        displayName: model.displayName,
      );
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _requireUser(credential.user);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    AppUser? registered;
    _registering = true;
    try {
      final UserCredential credential;
      try {
        credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } catch (error) {
        throw _mapError(error);
      }
      final user = credential.user;
      if (user == null) throw const AuthFailure(_generic);

      final model = AppUserModel(id: user.uid, email: email, displayName: name);
      try {
        await _writeProfileWithRetry(model);
      } catch (_) {
        await _deleteHalfCreatedAccount(user);
        throw const AuthFailure('Could not create your account. Try again.');
      }
      return registered = model.toEntity();
    } finally {
      _registering = false;
      _authController?.add(registered ?? _toAppUser(_auth.currentUser));
    }
  }

  /// Writes `users/{uid}`, retrying once if the first write fails.
  Future<void> _writeProfileWithRetry(AppUserModel model) async {
    final doc = _users.doc(model.id);
    try {
      await doc.set(model.toMap()).timeout(_writeTimeout);
    } catch (_) {
      await doc.set(model.toMap()).timeout(_writeTimeout);
    }
  }

  /// No half-created profile: remove the new account so the same email can
  /// register again, then make sure nobody stays signed in.
  Future<void> _deleteHalfCreatedAccount(User user) async {
    try {
      await user.delete();
    } catch (_) {
      // Best effort: the sign-out below still runs.
    }
    try {
      await _auth.signOut();
    } catch (_) {
      // Already signed out after delete.
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      // Same outcome whether or not the account exists.
      if (error.code == 'user-not-found' || error.code == 'invalid-email') {
        return;
      }
      throw authFailureFromCode(error.code);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<AppUser> updateDisplayName(String displayName) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('You are signed out. Sign in again.');
    }
    try {
      await _users
          .doc(user.uid)
          .update({'displayName': displayName})
          .timeout(_writeTimeout);
      return AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: displayName,
      );
    } catch (error) {
      throw _mapError(error);
    }
  }

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  AppUser _requireUser(User? user) {
    final appUser = _toAppUser(user);
    if (appUser == null) throw const AuthFailure(_generic);
    return appUser;
  }

  Failure _mapError(Object error) => switch (error) {
    Failure() => error,
    FirebaseException(:final code) => authFailureFromCode(code),
    TimeoutException() => const NetworkFailure(_noConnection),
    _ => const AuthFailure(_generic),
  };
}
