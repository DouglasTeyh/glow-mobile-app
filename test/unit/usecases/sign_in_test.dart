import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/auth/domain/entities/app_user.dart';
import 'package:glow/features/auth/domain/repositories/auth_repository.dart';
import 'package:glow/features/auth/domain/usecases/sign_in.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;

  setUp(() {
    repository = _MockAuthRepository();
  });

  group('SignIn', () {
    test('normaliza o e-mail e delega para o repositório', () async {
      const user = AppUser(
        id: 'user-1',
        email: 'cliente@glow.app',
        fullName: 'Cliente',
        role: UserRole.client,
      );

      when(
        () => repository.signInWithEmail(
          email: 'cliente@glow.app',
          password: '123456',
        ),
      ).thenAnswer((_) async => user);

      final result = await SignIn(repository)(
        email: ' Cliente@Glow.App ',
        password: '123456',
      );

      expect(result, same(user));
      verify(
        () => repository.signInWithEmail(
          email: 'cliente@glow.app',
          password: '123456',
        ),
      ).called(1);
    });

    test('rejeita e-mail inválido sem acessar o repositório', () {
      expect(
        () => SignIn(repository)(email: 'invalido', password: '123456'),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => repository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });

    test('rejeita senha com menos de seis caracteres', () {
      expect(
        () => SignIn(repository)(email: 'cliente@glow.app', password: '123'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
