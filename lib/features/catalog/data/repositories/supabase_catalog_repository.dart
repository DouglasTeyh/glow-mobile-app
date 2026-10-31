import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/beauty_service.dart';
import '../../domain/entities/salon.dart';
import '../../domain/repositories/catalog_repository.dart';

final class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Salon>> searchSalons({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? category,
  }) async {
    final response = await _client.rpc<List<dynamic>>(
      'search_salons',
      params: {
        'p_lat': latitude,
        'p_lng': longitude,
        'p_radius_km': radiusKm,
        'p_category': category,
        'p_limit': AppConstants.maxQueryResults,
      },
    );

    return response
        .cast<Map<String, dynamic>>()
        .map(_mapSalon)
        .toList(growable: false);
  }

  @override
  Future<Salon?> getSalonById(String id) async {
    final response = await _client
        .from('establishments')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response == null ? null : _mapSalon(response);
  }

  @override
  Future<List<BeautyService>> listServices(String salonId) async {
    final response = await _client
        .from('services')
        .select()
        .eq('establishment_id', salonId)
        .eq('is_active', true)
        .order('name');

    return response.map(_mapService).toList(growable: false);
  }

  Salon _mapSalon(Map<String, dynamic> json) {
    return Salon(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Beleza',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      isOpen: json['is_open'] as bool? ?? false,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      coverUrl: json['cover_url'] as String?,
    );
  }

  BeautyService _mapService(Map<String, dynamic> json) {
    return BeautyService(
      id: json['id'] as String,
      salonId: json['establishment_id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
      priceCents: (json['price_cents'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? false,
    );
  }
}
