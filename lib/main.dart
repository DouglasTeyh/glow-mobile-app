import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/env.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/booking/data/booking_store.dart';
import 'features/booking/presentation/providers/booking_flow_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Env.hasSupabaseConfig) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
  }

  final initialProfile = await loadPersistedAuthProfile();
  final initialBookings = await BookingStore.load();
  try {
    await GoogleFonts.pendingFonts([GoogleFonts.poppins()]).timeout(
      const Duration(seconds: 3),
    );
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [
        initialAuthUserProfileProvider.overrideWithValue(initialProfile),
        initialBookingsProvider.overrideWithValue(initialBookings),
      ],
      child: const GlowApp(),
    ),
  );
}
