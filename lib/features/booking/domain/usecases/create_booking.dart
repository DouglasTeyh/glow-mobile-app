import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class CreateBooking {
  const CreateBooking(this._repository);

  final BookingRepository _repository;

  Future<Booking> call({
    required String salonId,
    required String serviceId,
    required DateTime startsAt,
    String? professionalId,
  }) {
    if (salonId.trim().isEmpty || serviceId.trim().isEmpty) {
      throw const ValidationFailure('Salão e serviço são obrigatórios.');
    }
    if (!startsAt.isAfter(DateTime.now())) {
      throw const ValidationFailure('Escolha um horário futuro.');
    }

    return _repository.createBooking(
      salonId: salonId,
      serviceId: serviceId,
      startsAt: startsAt,
      professionalId: professionalId,
    );
  }

  /// Calcula o sinal anti-no-show de 20% (RF08).
  static int calculateDepositCents(int totalCents) {
    if (totalCents <= 0) {
      throw const ValidationFailure('Valor do serviço inválido.');
    }
    return (totalCents * AppConstants.depositPercent) ~/ 100;
  }

  /// Verifica se há sobreposição de horário na agenda (RF07).
  static bool hasScheduleConflict({
    required DateTime startsAt,
    required DateTime endsAt,
    required List<({DateTime start, DateTime end})> existingBookings,
  }) {
    return existingBookings.any(
      (b) => startsAt.isBefore(b.end) && endsAt.isAfter(b.start),
    );
  }
}
