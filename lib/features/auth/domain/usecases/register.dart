import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validation/auth_validators.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final error =
        AuthValidators.name(name) ??
        AuthValidators.email(email) ??
        AuthValidators.password(password) ??
        AuthValidators.confirmPassword(password, confirmPassword);
    if (error != null) throw ValidationFailure(error);
    return _repository.register(
      name: name.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
