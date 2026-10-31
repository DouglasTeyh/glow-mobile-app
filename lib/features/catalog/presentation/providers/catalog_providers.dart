import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_catalog_repository.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/usecases/list_salon_services.dart';
import '../../domain/usecases/search_salons.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => SupabaseCatalogRepository(ref.watch(supabaseClientProvider)),
);

final searchSalonsProvider = Provider<SearchSalons>(
  (ref) => SearchSalons(ref.watch(catalogRepositoryProvider)),
);

final listSalonServicesProvider = Provider<ListSalonServices>(
  (ref) => ListSalonServices(ref.watch(catalogRepositoryProvider)),
);
