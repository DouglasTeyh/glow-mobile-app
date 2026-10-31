import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class GetAvailableSlots {
  const GetAvailableSlots(this._repository);

  final BookingRepository _repository;

  Future<List<TimeSlot>> call({
    required String salonId,
    required String serviceId,
    required DateTime date,
  }) {
    if (salonId.trim().isEmpty || serviceId.trim().isEmpty) {
      throw const ValidationFailure('Salão e serviço são obrigatórios.');
    }
    final today = DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    if (date.isBefore(startOfToday)) {
      throw const ValidationFailure('Não é possível agendar no passado.');
    }
    return _repository.availableSlots(
      salonId: salonId,
      serviceId: serviceId,
      date: date,
    );
  }
}
