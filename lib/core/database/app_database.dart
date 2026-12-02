import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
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
    await delete(localEstablishments).go();
    if (items.isEmpty) return;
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
        } catch (_) {}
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

  /// Dispatches every pending entry and only marks the ones that were really
  /// accepted by the API. Entries whose dispatcher returns `false` (or throws)
  /// stay in the queue so nothing is silently lost.
  Future<int> syncAllPending([
    Future<bool> Function(SyncQueueEntry entry)? remoteDispatcher,
  ]) async {
    final pending = await getPendingSyncEntries();
    var syncedCount = 0;
    for (final entry in pending) {
      if (remoteDispatcher == null) break;
      var accepted = false;
      try {
        accepted = await remoteDispatcher(entry);
      } catch (_) {
        accepted = false;
      }
      if (!accepted) continue;
      await markEntrySynced(entry.id);
      syncedCount++;
    }
    return syncedCount;
  }

  Future<void> seedDefaultCatalogIfEmpty() async {
    final current = await getCachedEstablishments();
    if (current.isNotEmpty) return;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/glow_cache.sqlite');
    return NativeDatabase.createInBackground(file);
  });
}
