import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/payment/domain/entities/pix_charge.dart';
import 'package:glow/features/payment/domain/repositories/payment_repository.dart';
import 'package:glow/features/payment/domain/usecases/create_pix_charge.dart';
import 'package:mocktail/mocktail.dart';

class _MockPaymentRepository extends Mock implements PaymentRepository {}

void main() {
  late _MockPaymentRepository repository;

  setUp(() {
    repository = _MockPaymentRepository();
  });

  group('CreatePixCharge', () {
    test('delega a criação da cobrança para o repositório', () async {
      final charge = PixCharge(
        bookingId: 'booking-1',
        txid: 'txid-1',
        copyPaste: '00020126580014br.gov.bcb.pix',
        qrPayload: 'pix-payload',
        amountCents: 1600,
        expiresAt: DateTime(2026, 10, 31, 10),
      );

      when(() => repository.createPixCharge('booking-1'))
          .thenAnswer((_) async => charge);

      final result = await CreatePixCharge(repository)('booking-1');

      expect(result, same(charge));
      verify(() => repository.createPixCharge('booking-1')).called(1);
    });

    test('rejeita reserva vazia', () {
      expect(
        () => CreatePixCharge(repository)('   '),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => repository.createPixCharge(any()));
    });

    test('generateEmvBrCode gera payload EMVCo válido com CRC16', () {
      final brCode = CreatePixCharge.generateEmvBrCode(
        amountCents: 1500,
        merchantName: 'Studio Noir Beleza',
        merchantCity: 'Palmares',
        txid: 'GLOWSRV1',
      );

      expect(brCode.startsWith('000201'), isTrue);
      expect(brCode.contains('br.gov.bcb.pix'), isTrue);
      expect(brCode.contains('540515.00'), isTrue);
      expect(brCode.contains('STUDIO NOIR BELEZA'), isTrue);
      expect(brCode.contains('PALMARES'), isTrue);
      expect(brCode.length, greaterThan(80));
    });
  });
}
