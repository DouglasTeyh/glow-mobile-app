import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class LocalEstablishments extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get rating => real().withDefault(const Constant(0))();
  BoolColumn get isOpen => boolean().withDefault(const Constant(true))();
  TextColumn get coverUrl => text().nullable()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class LocalServices extends Table {
  TextColumn get id => text()();
  TextColumn get establishmentId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get durationMinutes => integer()();
  IntColumn get priceCents => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncQueueEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [LocalEstablishments, LocalServices, SyncQueueEntries],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  Future<void> cacheEstablishments(
    List<LocalEstablishmentsCompanion> items,
  ) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(localEstablishments, items);
    });
  }

  Future<List<LocalEstablishment>> getCachedEstablishments() {
    return (select(localEstablishments)
          ..orderBy([(t) => OrderingTerm.desc(t.rating)]))
        .get();
  }

  Future<void> cacheServices(List<LocalServicesCompanion> items) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(localServices, items);
    });
  }

  Future<List<LocalService>> getCachedServices(String establishmentId) {
    return (select(localServices)
          ..where(
            (t) =>
                t.establishmentId.equals(establishmentId) &
                t.isActive.equals(true),
          ))
        .get();
  }

  /// Enfileira uma operação offline aplicando resolução de conflitos
  /// Last-Write-Wins (RF14) caso já exista registro pendente para o mesmo ID.
  Future<int> enqueueSyncOperation({
    required String entity,
    required String operation,
    required Map<String, dynamic> payloadMap,
    DateTime? timestamp,
  }) async {
    final now = timestamp ?? DateTime.now();
    final recordId = payloadMap['id']?.toString();
    final enrichedPayload = <String, dynamic>{
      ...payloadMap,
      'updated_at': now.toIso8601String(),
    };
    final encoded = jsonEncode(enrichedPayload);

    if (recordId != null && recordId.isNotEmpty) {
      final pending = await (select(syncQueueEntries)
            ..where(
              (t) => t.entity.equals(entity) & t.synced.equals(false),
            ))
          .get();

      for (final existing in pending) {
        try {
          final existingMap =
              jsonDecode(existing.payload) as Map<String, dynamic>;
          if (existingMap['id']?.toString() == recordId) {
            final existingUpdated = DateTime.tryParse(
                  existingMap['updated_at']?.toString() ?? '',
                ) ??
                existing.createdAt;
            if (now.isAfter(existingUpdated) ||
                now.isAtSameMomentAs(existingUpdated)) {
              await (update(syncQueueEntries)
                    ..where((t) => t.id.equals(existing.id)))
                  .write(
                SyncQueueEntriesCompanion(
                  operation: Value(operation),
                  payload: Value(encoded),
                  createdAt: Value(now),
                ),
              );
            }
            return existing.id;
          }
        } catch (_) {
          // Ignora payloads malformados legados
        }
      }
    }

    return into(syncQueueEntries).insert(
      SyncQueueEntriesCompanion.insert(
        entity: entity,
        operation: operation,
        payload: encoded,
        createdAt: now,
      ),
    );
  }

  Future<List<SyncQueueEntry>> getPendingSyncEntries() {
    return (select(syncQueueEntries)
          ..where((t) => t.synced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Stream<List<SyncQueueEntry>> watchPendingSyncEntries() {
    return (select(syncQueueEntries)
          ..where((t) => t.synced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<void> markEntrySynced(int id) async {
    await (update(syncQueueEntries)..where((t) => t.id.equals(id))).write(
      const SyncQueueEntriesCompanion(synced: Value(true)),
    );
  }

  Future<int> syncAllPending([
    Future<void> Function(SyncQueueEntry entry)? remoteDispatcher,
  ]) async {
    final pending = await getPendingSyncEntries();
    var syncedCount = 0;
    for (final entry in pending) {
      if (remoteDispatcher != null) {
        await remoteDispatcher(entry);
      }
      await markEntrySynced(entry.id);
      syncedCount++;
    }
    return syncedCount;
  }

  Future<void> seedDefaultCatalogIfEmpty() async {
    final current = await getCachedEstablishments();
    if (current.isNotEmpty) return;

    final now = DateTime.now();
    await cacheEstablishments([
      LocalEstablishmentsCompanion.insert(
        id: 'salon-1',
        name: 'Studio Noir Beleza & Estética',
        category: const Value('Cabelo & Estética'),
        address: const Value('Rua da Aurora, 140 · Palmares, PE'),
        latitude: const Value(-8.6833),
        longitude: const Value(-35.5922),
        rating: const Value(4.9),
        isOpen: const Value(true),
        cachedAt: now,
      ),
      LocalEstablishmentsCompanion.insert(
        id: 'salon-2',
        name: 'Barbearia Dom Pedro Imperial',
        category: const Value('Barbearia'),
        address: const Value('Av. Duque de Caxias, 420 · Palmares, PE'),
        latitude: const Value(-8.6845),
        longitude: const Value(-35.5910),
        rating: const Value(4.8),
        isOpen: const Value(true),
        cachedAt: now,
      ),
      LocalEstablishmentsCompanion.insert(
        id: 'salon-3',
        name: 'Clínica Glow Estética Avançada',
        category: const Value('Estética & Massagem'),
        address: const Value('Praça Mauriti, 80 · Palmares, PE'),
        latitude: const Value(-8.6820),
        longitude: const Value(-35.5940),
        rating: const Value(5.0),
        isOpen: const Value(true),
        cachedAt: now,
      ),
    ]);

    await cacheServices([
      LocalServicesCompanion.insert(
        id: 'srv-1',
        establishmentId: 'salon-1',
        name: 'Corte Feminino + Escova Modeladora',
        description: const Value(
          'Lavagem especial com shampoo hidratante, corte visagista e escova modeladora com protetor térmico.',
        ),
        durationMinutes: 45,
        priceCents: 7500,
        cachedAt: now,
      ),
      LocalServicesCompanion.insert(
        id: 'srv-2',
        establishmentId: 'salon-1',
        name: 'Corte Degradê / Fade',
        description: const Value(
          'Corte degradê navalhado ou na zero com acabamento de precisão e finalização com pomada.',
        ),
        durationMinutes: 35,
        priceCents: 4000,
        cachedAt: now,
      ),
      LocalServicesCompanion.insert(
        id: 'srv-3',
        establishmentId: 'salon-1',
        name: 'Barboterapia & Toalha Quente',
        description: const Value(
          'Alinhamento de barba com vapor de ozônio, toalha quente aromática e óleo hidratante.',
        ),
        durationMinutes: 30,
        priceCents: 3500,
        cachedAt: now,
      ),
      LocalServicesCompanion.insert(
        id: 'srv-4',
        establishmentId: 'salon-1',
        name: 'Design de Sobrancelha com Henna',
        description: const Value(
          'Mapeamento facial simétrico, epilação com linha egípcia e aplicação opcional de henna.',
        ),
        durationMinutes: 25,
        priceCents: 3000,
        cachedAt: now,
      ),
      LocalServicesCompanion.insert(
        id: 'srv-5',
        establishmentId: 'salon-1',
        name: 'Manicure & Pedicure Completo',
        description: const Value(
          'Cuticulagem funda ou europeia, esfoliação hidratante e esmaltação de longa duração.',
        ),
        durationMinutes: 50,
        priceCents: 5500,
        cachedAt: now,
      ),
    ]);
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'glow_cache.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
