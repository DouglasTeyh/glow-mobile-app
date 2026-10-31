import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/booking/domain/entities/booking.dart';
import 'package:glow/features/booking/domain/repositories/booking_repository.dart';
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
      final date = DateTime.now().add(const Duration(days: 1));
      final slot = TimeSlot(
        startsAt: DateTime(date.year, date.month, date.day, 9),
        endsAt: DateTime(date.year, date.month, date.day, 9, 45),
      );

      when(
        () => repository.availableSlots(
          salonId: 'salon-1',
          serviceId: 'service-1',
          date: date,
        ),
      ).thenAnswer((_) async => [slot]);

      final result = await GetAvailableSlots(repository)(
        salonId: 'salon-1',
        serviceId: 'service-1',
        date: date,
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
  });
}
