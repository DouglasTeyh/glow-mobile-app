import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/booking/domain/entities/booking.dart';
import 'package:glow/features/booking/domain/repositories/booking_repository.dart';
import 'package:glow/features/booking/domain/usecases/create_booking.dart';
import 'package:glow/features/booking/domain/usecases/get_available_slots.dart';
import 'package:mocktail/mocktail.dart';

class _MockBookingRepository extends Mock implements BookingRepository {}

void main() {
  late _MockBookingRepository repository;

  setUp(() {
    repository = _MockBookingRepository();
  });

  group('GetAvailableSlots', () {
    test('delega a consulta para uma data futura', () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final normalizedDate =
          DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      final slot = TimeSlot(
        startsAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9),
        endsAt: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9, 45),
      );

      when(
        () => repository.availableSlots(
          salonId: 'salon-1',
          serviceId: 'service-1',
          date: normalizedDate,
        ),
      ).thenAnswer((_) async => [slot]);

      final result = await GetAvailableSlots(repository)(
        salonId: 'salon-1',
        serviceId: 'service-1',
        date: tomorrow,
      );

      expect(result, [slot]);
    });

    test('rejeita salão ou serviço vazio', () {
      expect(
        () => GetAvailableSlots(repository)(
          salonId: '',
          serviceId: 'service-1',
          date: DateTime.now(),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejeita data no passado', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(
        () => GetAvailableSlots(repository)(
          salonId: 'salon-1',
          serviceId: 'service-1',
          date: yesterday,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test(
      'computeNonOverlappingSlots gera slots sem sobreposição conforme duração e bloqueia conflitos',
      () {
        final date = DateTime(2026, 11, 10);
        final busy = [
          (
            start: DateTime(2026, 11, 10, 9, 45),
            end: DateTime(2026, 11, 10, 10, 30),
          ),
        ];

        final slots = GetAvailableSlots.computeNonOverlappingSlots(
          date: date,
          durationMinutes: 45,
          busyIntervals: busy,
          openingHour: 9,
          closingHour: 12,
        );

        // 09:00-09:45 (livre), 09:45-10:30 (ocupado), 10:30-11:15 (livre), 11:15-12:00 (livre)
        expect(slots.length, 3);
        expect(slots[0].startsAt, DateTime(2026, 11, 10, 9, 0));
        expect(slots[1].startsAt, DateTime(2026, 11, 10, 10, 30));
        expect(slots[2].startsAt, DateTime(2026, 11, 10, 11, 15));
      },
    );

    test('CreateBooking.calculateDepositCents calcula 20% exatos de sinal', () {
      expect(CreateBooking.calculateDepositCents(7500), 1500);
      expect(CreateBooking.calculateDepositCents(8000), 1600);
      expect(
        () => CreateBooking.calculateDepositCents(0),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
