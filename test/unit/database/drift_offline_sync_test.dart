import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase — Cache Offline & Fila de Sincronização (RF14)', () {
    test('seedDefaultCatalogIfEmpty popula salões e serviços locais', () async {
      await db.seedDefaultCatalogIfEmpty();

      final salons = await db.getCachedEstablishments();
      expect(salons.length, greaterThanOrEqualTo(3));
      expect(salons.first.rating, 5.0);

      final services = await db.getCachedServices('salon-1');
      expect(services.length, 5);
      expect(
        services.any((s) => s.name.contains('Corte Feminino')),
        isTrue,
      );
    });

    test('cacheEstablishments faz upsert sem duplicar registros', () async {
      final now = DateTime(2026, 11, 5, 10);
      await db.cacheEstablishments([
        LocalEstablishmentsCompanion.insert(
          id: 'salon-99',
          name: 'Salão Original',
          rating: const Value(4.5),
          cachedAt: now,
        ),
      ]);

      await db.cacheEstablishments([
        LocalEstablishmentsCompanion.insert(
          id: 'salon-99',
          name: 'Salão Atualizado',
          rating: const Value(4.9),
          cachedAt: now.add(const Duration(minutes: 10)),
        ),
      ]);

      final cached = await db.getCachedEstablishments();
      expect(cached.length, 1);
      expect(cached.first.name, 'Salão Atualizado');
      expect(cached.first.rating, 4.9);
    });

    test(
      'enqueueSyncOperation aplica Last-Write-Wins para mesmo ID pendente',
      () async {
        final t1 = DateTime(2026, 11, 5, 10, 0);
        final t2 = DateTime(2026, 11, 5, 10, 5);
        final tOld = DateTime(2026, 11, 5, 9, 55);

        await db.enqueueSyncOperation(
          entity: 'bookings',
          operation: 'CREATE',
          payloadMap: {'id': 'bk-100', 'status': 'pending'},
          timestamp: t1,
        );

        await db.enqueueSyncOperation(
          entity: 'bookings',
          operation: 'CONFIRM_PIX',
          payloadMap: {'id': 'bk-100', 'status': 'confirmed'},
          timestamp: t2,
        );

        await db.enqueueSyncOperation(
          entity: 'bookings',
          operation: 'CANCEL',
          payloadMap: {'id': 'bk-100', 'status': 'cancelled'},
          timestamp: tOld,
        );

        final pending = await db.getPendingSyncEntries();
        expect(pending.length, 1);
        expect(pending.first.operation, 'CONFIRM_PIX');

        final decoded =
            jsonDecode(pending.first.payload) as Map<String, dynamic>;
        expect(decoded['status'], 'confirmed');
      },
    );

    test('syncAllPending despacha itens em ordem FIFO e marca synced', () async {
      await db.enqueueSyncOperation(
        entity: 'bookings',
        operation: 'CREATE',
        payloadMap: {'id': 'bk-1'},
        timestamp: DateTime(2026, 11, 5, 10, 0),
      );
      await db.enqueueSyncOperation(
        entity: 'bookings',
        operation: 'CREATE',
        payloadMap: {'id': 'bk-2'},
        timestamp: DateTime(2026, 11, 5, 10, 1),
      );

      final dispatchedIds = <String>[];
      final count = await db.syncAllPending((entry) async {
        final map = jsonDecode(entry.payload) as Map<String, dynamic>;
        dispatchedIds.add(map['id'] as String);
      });

      expect(count, 2);
      expect(dispatchedIds, ['bk-1', 'bk-2']);
      expect(await db.getPendingSyncEntries(), isEmpty);
    });

    test('operacoes offline de booking e split payment persistem na fila Drift e sincronizam online', () async {
      await db.enqueueSyncOperation(
        entity: 'bookings',
        operation: 'CREATE_AND_CONFIRM_PAYMENT',
        payloadMap: {
          'id': 'bk-sprint2-offline-01',
          'salon': 'Studio Noir',
          'service': 'Corte Feminino',
          'method': 'pix',
          'scope': 'deposit20Percent',
          'finalChargeCents': 1500,
          'salonWalletId': 'wal_studio_noir_001',
          'pix_payload': '00020101021226830014br.gov.bcb.pix...',
        },
        timestamp: DateTime.now(),
      );

      final pending = await db.getPendingSyncEntries();
      expect(pending.length, 1);
      expect(pending.first.entity, 'bookings');
      expect(pending.first.operation, 'CREATE_AND_CONFIRM_PAYMENT');

      final payload = jsonDecode(pending.first.payload) as Map<String, dynamic>;
      expect(payload['id'], 'bk-sprint2-offline-01');
      expect(payload['finalChargeCents'], 1500);
      expect(payload['salonWalletId'], 'wal_studio_noir_001');

      final syncedCount = await db.syncAllPending();
      expect(syncedCount, 1);
      expect(await db.getPendingSyncEntries(), isEmpty);
    });
  });
}

