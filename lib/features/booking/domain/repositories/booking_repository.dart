import '../entities/booking.dart';

abstract interface class BookingRepository {
  Future<List<TimeSlot>> availableSlots({
    required String salonId,
    required String serviceId,
    required DateTime date,
  });

  Future<Booking> createBooking({
    required String salonId,
    required String serviceId,
    required DateTime startsAt,
    String? professionalId,
  });
}
