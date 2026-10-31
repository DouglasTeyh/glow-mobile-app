import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_execution_repository.dart';
import '../../domain/repositories/execution_repository.dart';
import '../../domain/usecases/complete_service.dart';

final executionRepositoryProvider = Provider<ExecutionRepository>(
  (ref) => SupabaseExecutionRepository(ref.watch(supabaseClientProvider)),
);

final completeServiceProvider = Provider<CompleteService>(
  (ref) => CompleteService(ref.watch(executionRepositoryProvider)),
);
