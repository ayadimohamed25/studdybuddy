import '../../../../core/error/failure.dart';
import '../repositories/auth_repository.dart';
import '../validation/auth_validators.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    final error = AuthValidators.email(email);
    if (error != null) throw ValidationFailure(error);
    return _repository.sendPasswordReset(
      email: AuthValidators.normalizeEmail(email),
    );
  }
}
