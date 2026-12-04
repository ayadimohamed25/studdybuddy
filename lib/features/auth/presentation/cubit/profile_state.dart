import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum ProfileStatus {
  initial,
  loading,

  /// Loading failed: no user to show, the page offers a retry.
  loadFailure,
  ready,
  saving,
  saved,

  /// Saving or signing out failed: the user stays on screen, plus a snackbar.
  actionFailure,
}

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.nameError,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? nameError;
  final String? errorMessage;

  /// [nameError] and [errorMessage] are cleared unless passed again.
  ProfileState copyWith({
    ProfileStatus? status,
    AppUser? user,
    String? nameError,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      nameError: nameError,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, nameError, errorMessage];
}
