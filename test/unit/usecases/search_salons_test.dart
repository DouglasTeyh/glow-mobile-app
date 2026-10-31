import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/catalog/domain/entities/salon.dart';
import 'package:glow/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:glow/features/catalog/domain/usecases/search_salons.dart';
import 'package:mocktail/mocktail.dart';

class _MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late _MockCatalogRepository repository;

  setUp(() {
    repository = _MockCatalogRepository();
  });

  group('SearchSalons', () {
    test('delega a busca com raio e categoria informados', () async {
      const salon = Salon(
        id: 'salon-1',
        name: 'Studio Noir',
        category: 'cabelo',
        address: 'Rua da Aurora, 140',
        latitude: -8.68,
        longitude: -35.83,
        rating: 4.9,
        isOpen: true,
        distanceKm: 0.8,
      );

      when(
        () => repository.searchSalons(
          latitude: -8.68,
          longitude: -35.83,
          radiusKm: 5,
          category: 'cabelo',
        ),
      ).thenAnswer((_) async => [salon]);

      final result = await SearchSalons(repository)(
        latitude: -8.68,
        longitude: -35.83,
        category: 'cabelo',
      );

      expect(result, [salon]);
    });

    test('rejeita raio acima do limite', () {
      expect(
        () => SearchSalons(repository)(
          latitude: -8.68,
          longitude: -35.83,
          radiusKm: 80,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejeita coordenadas inválidas', () {
      expect(
        () => SearchSalons(repository)(latitude: 120, longitude: -35.83),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
