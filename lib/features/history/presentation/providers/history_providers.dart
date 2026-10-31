import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_history_repository.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/list_receipts.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => SupabaseHistoryRepository(ref.watch(supabaseClientProvider)),
);

final listReceiptsProvider = Provider<ListReceipts>(
  (ref) => ListReceipts(ref.watch(historyRepositoryProvider)),
);
