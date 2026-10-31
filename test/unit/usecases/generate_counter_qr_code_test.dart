import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/profile/domain/entities/counter_qr_code.dart';
import 'package:glow/features/profile/domain/repositories/profile_repository.dart';
import 'package:glow/features/profile/domain/usecases/generate_counter_qr_code.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late _MockProfileRepository repository;

  setUp(() {
    repository = _MockProfileRepository();
  });

  group('GenerateCounterQrCode', () {
    test('delega a geração para o repositório', () async {
      final qrCode = CounterQrCode(
        establishmentId: 'salon-1',
        payload: 'glow://checkin/salon-1',
        generatedAt: DateTime(2026, 10, 31),
      );

      when(() => repository.generateCounterQrCode('salon-1'))
          .thenAnswer((_) async => qrCode);

      final result = await GenerateCounterQrCode(repository)('salon-1');

      expect(result, same(qrCode));
    });

    test('rejeita estabelecimento vazio', () {
      expect(
        () => GenerateCounterQrCode(repository)('  '),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => repository.generateCounterQrCode(any()));
    });
  });
}
