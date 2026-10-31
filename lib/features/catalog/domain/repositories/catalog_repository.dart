import '../entities/beauty_service.dart';
import '../entities/salon.dart';

abstract interface class CatalogRepository {
  Future<List<Salon>> searchSalons({
    required double latitude,
    required double longitude,
    required double radiusKm,
    String? category,
  });

  Future<Salon?> getSalonById(String id);

  Future<List<BeautyService>> listServices(String salonId);
}
