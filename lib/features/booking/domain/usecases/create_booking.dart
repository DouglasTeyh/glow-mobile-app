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
      throw const ValidationFailure('Selecione um horário futuro.');
    }
    return _repository.createBooking(
      salonId: salonId,
      serviceId: serviceId,
      startsAt: startsAt,
      professionalId: professionalId,
    );
  }
}
