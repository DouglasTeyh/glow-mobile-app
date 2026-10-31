import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw const ValidationFailure('Informe um e-mail válido.');
    }
    return _repository.requestPasswordReset(normalizedEmail);
  }
}
