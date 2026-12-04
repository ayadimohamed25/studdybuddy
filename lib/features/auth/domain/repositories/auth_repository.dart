import '../entities/app_user.dart';

/// Contract for authentication and the user's profile.
///
/// Implementations throw a `Failure` from `core/error/failure.dart`.
abstract interface class AuthRepository {
  /// Emits the signed-in user, or `null` when signed out.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user with their profile, or `null` when signed out.
  Future<AppUser?> currentUser();

  Future<AppUser> signIn({required String email, required String password});

  /// Creates the account and its `users/{uid}` profile.
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset({required String email});

  Future<AppUser> updateDisplayName(String displayName);
}
