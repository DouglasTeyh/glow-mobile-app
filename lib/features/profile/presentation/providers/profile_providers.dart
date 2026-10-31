import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_profile_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/generate_counter_qr_code.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);

final generateCounterQrCodeProvider = Provider<GenerateCounterQrCode>(
  (ref) => GenerateCounterQrCode(ref.watch(profileRepositoryProvider)),
);
