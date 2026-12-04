import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.emailError,
    this.passwordError,
    this.errorMessage,
  });

  final LoginStatus status;
  final String? emailError;
  final String? passwordError;

  /// Shown in a snackbar when [status] is [LoginStatus.failure].
  final String? errorMessage;

  @override
  List<Object?> get props => [status, emailError, passwordError, errorMessage];
}
