import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

final class SupabaseBookingRepository implements BookingRepository {
  SupabaseBookingRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<TimeSlot>> availableSlots({
    required String salonId,
    required String serviceId,
    required DateTime date,
  }) async {
    final service = await _client
        .from('services')
        .select('duration_minutes')
        .eq('id', serviceId)
        .maybeSingle();

    if (service == null) {
      throw const NotFoundFailure('Serviço não encontrado.');
    }

    final duration = (service['duration_minutes'] as num).toInt();
    final startOfDay = DateTime(date.year, date.month, date.day, 9);
    final endOfDay = DateTime(date.year, date.month, date.day, 19);

    final response = await _client
        .from('bookings')
        .select('starts_at, ends_at')
        .eq('establishment_id', salonId)
        .neq('status', 'cancelled')
        .gte('starts_at', startOfDay.toIso8601String())
        .lt('starts_at', endOfDay.toIso8601String());

    final busy = response
        .map(
          (row) => (
            start: DateTime.parse(row['starts_at'] as String),
            end: DateTime.parse(row['ends_at'] as String),
          ),
        )
        .toList(growable: false);

    final slots = <TimeSlot>[];
    var cursor = startOfDay;
    final step = Duration(minutes: AppConstants.slotStepMinutes);
    final serviceDuration = Duration(minutes: duration);

    while (cursor.add(serviceDuration).isBefore(endOfDay) ||
        cursor.add(serviceDuration).isAtSameMomentAs(endOfDay)) {
      final slotEnd = cursor.add(serviceDuration);
      final overlaps = busy.any(
        (item) => cursor.isBefore(item.end) && slotEnd.isAfter(item.start),
      );
      if (!overlaps) {
        slots.add(TimeSlot(startsAt: cursor, endsAt: slotEnd));
      }
      cursor = cursor.add(step);
    }

    return slots;
  }

  @override
  Future<Booking> createBooking({
    required String salonId,
    required String serviceId,
    required DateTime startsAt,
    String? professionalId,
  }) async {
    final service = await _client
        .from('services')
        .select('duration_minutes, price_cents')
        .eq('id', serviceId)
        .maybeSingle();

    if (service == null) {
      throw const NotFoundFailure('Serviço não encontrado.');
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthFailure('É necessário estar autenticado.');
    }

    final duration = (service['duration_minutes'] as num).toInt();
    final totalCents = (service['price_cents'] as num).toInt();
    final depositCents = (totalCents * AppConstants.depositPercent) ~/ 100;
    final endsAt = startsAt.add(Duration(minutes: duration));

    final response = await _client
        .from('bookings')
        .insert({
          'client_id': user.id,
          'establishment_id': salonId,
          'service_id': serviceId,
          'professional_id': professionalId,
          'starts_at': startsAt.toIso8601String(),
          'ends_at': endsAt.toIso8601String(),
          'total_cents': totalCents,
          'deposit_cents': depositCents,
        })
        .select()
        .single();

    return _mapBooking(response);
  }

  Booking _mapBooking(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      establishmentId: json['establishment_id'] as String,
      serviceId: json['service_id'] as String,
      professionalId: json['professional_id'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      status: BookingStatus.fromValue(json['status'] as String? ?? 'pending'),
      totalCents: (json['total_cents'] as num).toInt(),
      depositCents: (json['deposit_cents'] as num).toInt(),
    );
  }
}
