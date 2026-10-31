import '../../../../core/errors/failures.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw const ValidationFailure('Informe um e-mail válido.');
    }
    if (password.length < 6) {
      throw const ValidationFailure('A senha deve ter ao menos 6 caracteres.');
    }
    return _repository.signInWithEmail(
      email: normalizedEmail,
      password: password,
    );
  }
}
