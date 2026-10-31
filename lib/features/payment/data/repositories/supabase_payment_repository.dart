import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/pix_charge.dart';
import '../../domain/repositories/payment_repository.dart';

final class SupabasePaymentRepository implements PaymentRepository {
  SupabasePaymentRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<PixCharge> createPixCharge(String bookingId) async {
    final response = await _client.functions.invoke(
      'create-pix-charge',
      body: {'booking_id': bookingId},
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const ServerFailure('Resposta inválida do gateway Pix.');
    }

    return PixCharge(
      bookingId: data['booking_id'] as String? ?? bookingId,
      txid: data['txid'] as String? ?? '',
      copyPaste: data['copy_paste'] as String? ?? '',
      qrPayload: data['qr_payload'] as String? ?? '',
      amountCents: (data['amount_cents'] as num?)?.toInt() ?? 0,
      expiresAt:
          DateTime.tryParse(data['expires_at'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 10)),
    );
  }

  @override
  Future<void> confirmPixPayment(String txid) async {
    if (txid.trim().isEmpty) {
      throw const ValidationFailure('Transação Pix inválida.');
    }
    await _client
        .from('bookings')
        .update({'status': 'confirmed', 'pix_txid': txid})
        .eq('pix_txid', txid);
  }
}
