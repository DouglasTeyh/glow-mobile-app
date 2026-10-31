import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/counter_qr_code.dart';
import '../../domain/repositories/profile_repository.dart';

final class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<CounterQrCode> generateCounterQrCode(String establishmentId) async {
    final payload = 'glow://checkin/$establishmentId';
    return CounterQrCode(
      establishmentId: establishmentId,
      payload: payload,
      generatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> updatePixKey({
    required String userId,
    required String pixKey,
  }) async {
    await _client.from('profiles').update({'pix_key': pixKey}).eq('id', userId);
  }
}
