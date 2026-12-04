import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/validation/auth_validators.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> submit({required String email, required String password}) async {
    final emailError = AuthValidators.email(email);
    final passwordError = AuthValidators.requiredPassword(password);
    if (emailError != null || passwordError != null) {
      emit(LoginState(emailError: emailError, passwordError: passwordError));
      return;
    }

    emit(const LoginState(status: LoginStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      // The router leaves /login when the auth state changes.
      emit(const LoginState(status: LoginStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        LoginState(status: LoginStatus.failure, errorMessage: failure.message),
      );
    }
  }
}
