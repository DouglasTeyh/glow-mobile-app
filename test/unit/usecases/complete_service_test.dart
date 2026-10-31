import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/execution/domain/entities/service_execution.dart';
import 'package:glow/features/execution/domain/repositories/execution_repository.dart';
import 'package:glow/features/execution/domain/usecases/complete_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockExecutionRepository extends Mock implements ExecutionRepository {}

void main() {
  late _MockExecutionRepository repository;

  setUp(() {
    repository = _MockExecutionRepository();
    registerFallbackValue(
      const ServiceExecution(
        bookingId: 'fallback',
        notes: '',
        signaturePath: 'fallback',
      ),
    );
  });

  group('CompleteService', () {
    test('delega a conclusão com assinatura válida', () async {
      const execution = ServiceExecution(
        bookingId: 'booking-1',
        notes: 'Coloração aplicada',
        signaturePath: 'signatures/user-1/booking-1.png',
      );

      when(() => repository.complete(execution)).thenAnswer((_) async {});

      await CompleteService(repository)(execution);

      verify(() => repository.complete(execution)).called(1);
    });

    test('exige assinatura do cliente', () {
      const execution = ServiceExecution(
        bookingId: 'booking-1',
        notes: '',
        signaturePath: '',
      );

      expect(
        () => CompleteService(repository)(execution),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => repository.complete(any()));
    });

    test('rejeita reserva não informada', () {
      const execution = ServiceExecution(
        bookingId: ' ',
        notes: '',
        signaturePath: 'signatures/user-1/booking-1.png',
      );

      expect(
        () => CompleteService(repository)(execution),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
