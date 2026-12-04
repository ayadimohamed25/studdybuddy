import 'package:equatable/equatable.dart';

enum ForgotPasswordStatus { initial, loading, sent, failure }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.emailError,
    this.errorMessage,
  });

  final ForgotPasswordStatus status;
  final String? emailError;

  /// Shown in a snackbar when [status] is [ForgotPasswordStatus.failure].
  final String? errorMessage;

  @override
  List<Object?> get props => [status, emailError, errorMessage];
}
