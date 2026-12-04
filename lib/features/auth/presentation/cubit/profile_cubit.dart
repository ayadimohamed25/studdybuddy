import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import '../../domain/validation/auth_validators.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final GetCurrentUser _getCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  Future<void> load() async {
    emit(const ProfileState(status: ProfileStatus.loading));
    try {
      final user = await _getCurrentUser();
      if (isClosed) return;
      if (user == null) {
        emit(
          const ProfileState(
            status: ProfileStatus.loadFailure,
            errorMessage: 'You are signed out. Sign in again.',
          ),
        );
        return;
      }
      emit(ProfileState(status: ProfileStatus.ready, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.loadFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> save(String displayName) async {
    final nameError = AuthValidators.name(displayName);
    if (nameError != null) {
      emit(state.copyWith(status: ProfileStatus.ready, nameError: nameError));
      return;
    }

    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final user = await _updateDisplayName(displayName);
      if (isClosed) return;
      emit(state.copyWith(status: ProfileStatus.saved, user: user));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.actionFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// On success the router redirects to /login, so nothing is emitted.
  Future<void> signOut() async {
    try {
      await _signOut();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ProfileStatus.actionFailure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
