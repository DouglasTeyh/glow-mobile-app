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
    final dayOnly = DateTime(date.year, date.month, date.day);
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (dayOnly.isBefore(todayOnly)) {
      throw const ValidationFailure('Selecione uma data igual ou futura.');
    }

    return _repository.availableSlots(
      salonId: salonId,
      serviceId: serviceId,
      date: dayOnly,
    );
  }

  /// Calcula a grade completa de slots (livres e ocupados) sem sobreposição
  /// conforme a duração do serviço em minutos (RF07).
  static List<({TimeSlot slot, bool available})> computeSlotGrid({
    required DateTime date,
    required int durationMinutes,
    List<({DateTime start, DateTime end})> busyIntervals = const [],
    int openingHour = 9,
    int closingHour = 18,
    int? lunchStartHour = 12,
    int? lunchEndHour = 13,
  }) {
    if (durationMinutes <= 0) {
      throw const ValidationFailure('Duração do serviço inválida.');
    }

    final startOfDay = DateTime(date.year, date.month, date.day, openingHour);
    final endOfDay = DateTime(date.year, date.month, date.day, closingHour);
    final serviceDuration = Duration(minutes: durationMinutes);

    final grid = <({TimeSlot slot, bool available})>[];
    var cursor = startOfDay;

    while (cursor.add(serviceDuration).isBefore(endOfDay) ||
        cursor.add(serviceDuration).isAtSameMomentAs(endOfDay)) {
      if (lunchStartHour != null && lunchEndHour != null) {
        final lunchStart =
            DateTime(date.year, date.month, date.day, lunchStartHour);
        final lunchEnd =
            DateTime(date.year, date.month, date.day, lunchEndHour);
        final candidateEnd = cursor.add(serviceDuration);
        if (cursor.isBefore(lunchEnd) && candidateEnd.isAfter(lunchStart)) {
          cursor = lunchEnd;
          continue;
        }
      }

      final slotEnd = cursor.add(serviceDuration);
      final overlaps = busyIntervals.any(
        (busy) => cursor.isBefore(busy.end) && slotEnd.isAfter(busy.start),
      );

      grid.add((
        slot: TimeSlot(startsAt: cursor, endsAt: slotEnd),
        available: !overlaps,
      ));

      cursor = slotEnd;
    }

    return grid;
  }

  /// Retorna apenas os slots livres sem sobreposição para uma data e duração.
  static List<TimeSlot> computeNonOverlappingSlots({
    required DateTime date,
    required int durationMinutes,
    List<({DateTime start, DateTime end})> busyIntervals = const [],
    int openingHour = 9,
    int closingHour = 18,
    int? lunchStartHour,
    int? lunchEndHour,
  }) {
    return computeSlotGrid(
      date: date,
      durationMinutes: durationMinutes,
      busyIntervals: busyIntervals,
      openingHour: openingHour,
      closingHour: closingHour,
      lunchStartHour: lunchStartHour,
      lunchEndHour: lunchEndHour,
    ).where((item) => item.available).map((item) => item.slot).toList();
  }
}
