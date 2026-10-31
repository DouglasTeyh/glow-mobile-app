import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../entities/salon.dart';
import '../repositories/catalog_repository.dart';

class SearchSalons {
  const SearchSalons(this._repository);

  final CatalogRepository _repository;

  Future<List<Salon>> call({
    required double latitude,
    required double longitude,
    double radiusKm = AppConstants.defaultRadiusKm,
    String? category,
  }) {
    if (latitude.abs() > 90 || longitude.abs() > 180) {
      throw const ValidationFailure('Coordenadas inválidas.');
    }
    if (radiusKm <= 0 || radiusKm > AppConstants.maxRadiusKm) {
      throw const ValidationFailure('O raio deve ficar entre 1 e 50 km.');
    }
    return _repository.searchSalons(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
      category: category,
    );
  }
}
