import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/repositories/history_repository.dart';

final class SupabaseHistoryRepository implements HistoryRepository {
  SupabaseHistoryRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Receipt>> listReceipts() async {
    final response = await _client
        .from('bookings')
        .select(
          'id, starts_at, total_cents, deposit_cents, '
          'services(name), establishments(name), reviews(rating, comment)',
        )
        .eq('status', 'completed')
        .order('starts_at', ascending: false);

    return response.map(_mapReceipt).toList(growable: false);
  }

  @override
  Future<void> submitReview({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    if (rating < 1 || rating > 5) {
      throw const ValidationFailure('A nota deve ficar entre 1 e 5.');
    }
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthFailure('É necessário estar autenticado.');
    }
    await _client.from('reviews').upsert({
      'booking_id': bookingId,
      'client_id': user.id,
      'rating': rating,
      'comment': comment,
    }, onConflict: 'booking_id');
  }

  Receipt _mapReceipt(Map<String, dynamic> json) {
    final service = json['services'] as Map<String, dynamic>?;
    final establishment = json['establishments'] as Map<String, dynamic>?;
    final reviews = json['reviews'];
    final review = reviews is List && reviews.isNotEmpty
        ? reviews.first as Map<String, dynamic>
        : null;

    return Receipt(
      bookingId: json['id'] as String,
      establishmentName: establishment?['name'] as String? ?? '',
      serviceName: service?['name'] as String? ?? '',
      performedAt: DateTime.parse(json['starts_at'] as String),
      totalCents: (json['total_cents'] as num?)?.toInt() ?? 0,
      depositCents: (json['deposit_cents'] as num?)?.toInt() ?? 0,
      rating: (review?['rating'] as num?)?.toInt(),
      reviewComment: review?['comment'] as String?,
    );
  }
}
