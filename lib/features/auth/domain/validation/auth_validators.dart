/// Pure validation rules for the auth forms.
///
/// Each check returns an error message, or `null` when the value is valid.
abstract final class AuthValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Trims spaces and lowercases, as required before sending an email.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String? name(String value) {
    final length = value.trim().length;
    if (length < 2 || length > 40) return 'Name must be 2 to 40 characters';
    return null;
  }

  static String? email(String value) {
    final email = normalizeEmail(value);
    if (email.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  /// Rule for a new password (register).
  static String? password(String value) {
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  /// Rule for an existing password (sign in): only required.
  static String? requiredPassword(String value) {
    if (value.isEmpty) return 'Password is required';
    return null;
  }

  static String? confirmPassword(String password, String confirmation) {
    if (password != confirmation) return 'Passwords do not match';
    return null;
  }
}
