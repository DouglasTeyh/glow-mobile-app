import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_checkin_repository.dart';
import '../../domain/repositories/checkin_repository.dart';
import '../../domain/usecases/validate_checkin.dart';

final checkinRepositoryProvider = Provider<CheckinRepository>(
  (ref) => SupabaseCheckinRepository(ref.watch(supabaseClientProvider)),
);

final validateCheckinProvider = Provider<ValidateCheckin>(
  (ref) => ValidateCheckin(ref.watch(checkinRepositoryProvider)),
);
