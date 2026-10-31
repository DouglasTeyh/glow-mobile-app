import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/service_execution.dart';
import '../../domain/repositories/execution_repository.dart';

final class SupabaseExecutionRepository implements ExecutionRepository {
  SupabaseExecutionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> complete(ServiceExecution execution) async {
    await _client
        .from('bookings')
        .update({
          'status': 'completed',
          'notes': execution.notes,
          'signature_path': execution.signaturePath,
        })
        .eq('id', execution.bookingId);

    if (execution.photoPaths.isEmpty) return;

    await _client
        .from('execution_photos')
        .insert(
          execution.photoPaths
              .map(
                (path) => {
                  'booking_id': execution.bookingId,
                  'storage_path': path,
                },
              )
              .toList(growable: false),
        );
  }
}
