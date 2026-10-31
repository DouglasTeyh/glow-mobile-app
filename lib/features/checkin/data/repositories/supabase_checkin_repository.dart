import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/repositories/checkin_repository.dart';

final class SupabaseCheckinRepository implements CheckinRepository {
  SupabaseCheckinRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> validateCheckin(String qrPayload) async {
    await _client.rpc<dynamic>(
      'checkin_booking',
      params: {'p_qr_payload': qrPayload},
    );
  }
}
