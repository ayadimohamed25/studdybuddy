import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import '../../domain/validation/auth_validators.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> submit({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final fieldErrors = RegisterState(
      nameError: AuthValidators.name(name),
      emailError: AuthValidators.email(email),
      passwordError: AuthValidators.password(password),
      confirmPasswordError: AuthValidators.confirmPassword(
        password,
        confirmPassword,
      ),
    );
    if (fieldErrors != const RegisterState()) {
      emit(fieldErrors);
      return;
    }

    emit(const RegisterState(status: RegisterStatus.loading));
    try {
      await _register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      if (isClosed) return;
      // The router leaves /register when the auth state changes.
      emit(const RegisterState(status: RegisterStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        RegisterState(
          status: RegisterStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
