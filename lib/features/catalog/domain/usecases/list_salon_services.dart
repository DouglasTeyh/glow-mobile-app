import '../../../../core/errors/failures.dart';
import '../entities/beauty_service.dart';
import '../repositories/catalog_repository.dart';

class ListSalonServices {
  const ListSalonServices(this._repository);

  final CatalogRepository _repository;

  Future<List<BeautyService>> call(String salonId) {
    if (salonId.trim().isEmpty) {
      throw const ValidationFailure('Salão não informado.');
    }
    return _repository.listServices(salonId);
  }
}
