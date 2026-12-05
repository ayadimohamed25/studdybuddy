/// Base type for every error the app shows to the user.
///
/// The data layer catches SDK exceptions and throws a [Failure].
/// Cubits catch [Failure] and emit an error state with [message].
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Safe to show to the user.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class AiFailure extends Failure {
  const AiFailure(super.message);
}

/// An error no other [Failure] describes (unexpected SDK error or code).
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong. Try again.']);
}
