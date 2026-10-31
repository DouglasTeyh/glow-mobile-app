import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_booking_repository.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/usecases/create_booking.dart';
import '../../domain/usecases/get_available_slots.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => SupabaseBookingRepository(ref.watch(supabaseClientProvider)),
);

final getAvailableSlotsProvider = Provider<GetAvailableSlots>(
  (ref) => GetAvailableSlots(ref.watch(bookingRepositoryProvider)),
);

final createBookingProvider = Provider<CreateBooking>(
  (ref) => CreateBooking(ref.watch(bookingRepositoryProvider)),
);
