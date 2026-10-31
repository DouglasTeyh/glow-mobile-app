import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';

final class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DashboardSummary> getSummary() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final response = await _client
        .from('bookings')
        .select('status, total_cents')
        .gte('starts_at', startOfDay.toIso8601String())
        .lt('starts_at', endOfDay.toIso8601String());

    var confirmed = 0;
    var completed = 0;
    var revenue = 0;

    for (final row in response) {
      final status = row['status'] as String? ?? 'pending';
      if (status == 'confirmed') confirmed++;
      if (status == 'completed') {
        completed++;
        revenue += (row['total_cents'] as num?)?.toInt() ?? 0;
      }
    }

    final total = response.length;

    return DashboardSummary(
      todayBookings: total,
      confirmedBookings: confirmed,
      completedBookings: completed,
      netRevenueCents: revenue,
      occupancyRate: total == 0 ? 0 : completed / total,
      pendingSyncItems: 0,
    );
  }
}
