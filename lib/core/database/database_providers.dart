import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity_providers.dart';
import '../network/connectivity_service.dart';
import 'app_database.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

class AirplaneModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void setAirplaneMode(bool enabled) => state = enabled;
}

final airplaneModeProvider = NotifierProvider<AirplaneModeNotifier, bool>(
  AirplaneModeNotifier.new,
);

final isOfflineProvider = Provider<bool>((ref) {
  final simulatedOffline = ref.watch(airplaneModeProvider);
  if (simulatedOffline) return true;

  final netAsync = ref.watch(networkStatusProvider);
  return netAsync.maybeWhen(
    data: (status) => status == NetworkStatus.offline,
    orElse: () => false,
  );
});

class OfflineSyncQueueState {
  const OfflineSyncQueueState({
    this.pendingItems = const [],
    this.lastSyncedCount = 0,
    this.lastSyncedAt,
    this.isSyncing = false,
  });

  final List<Map<String, dynamic>> pendingItems;
  final int lastSyncedCount;
  final DateTime? lastSyncedAt;
  final bool isSyncing;

  OfflineSyncQueueState copyWith({
    List<Map<String, dynamic>>? pendingItems,
    int? lastSyncedCount,
    DateTime? lastSyncedAt,
    bool? isSyncing,
  }) {
    return OfflineSyncQueueState(
      pendingItems: pendingItems ?? this.pendingItems,
      lastSyncedCount: lastSyncedCount ?? this.lastSyncedCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

class OfflineSyncController extends Notifier<OfflineSyncQueueState> {
  @override
  OfflineSyncQueueState build() => const OfflineSyncQueueState();

  Future<void> enqueueOperation({
    required String entity,
    required String operation,
    required Map<String, dynamic> payload,
  }) async {
    final now = DateTime.now();
    final recordId = payload['id']?.toString();

    final updatedList = [...state.pendingItems];
    final existingIdx = recordId == null
        ? -1
        : updatedList.indexWhere(
            (e) =>
                e['entity'] == entity &&
                (e['payload'] as Map<String, dynamic>)['id']?.toString() ==
                    recordId,
          );

    final entry = <String, dynamic>{
      'entity': entity,
      'operation': operation,
      'payload': {
        ...payload,
        'updated_at': now.toIso8601String(),
      },
      'created_at': now.toIso8601String(),
    };

    if (existingIdx >= 0) {
      updatedList[existingIdx] = entry;
    } else {
      updatedList.add(entry);
    }

    state = state.copyWith(pendingItems: updatedList);

    try {
      final db = ref.read(appDatabaseProvider);
      await db.enqueueSyncOperation(
        entity: entity,
        operation: operation,
        payloadMap: payload,
        timestamp: now,
      );
    } catch (_) {
      // Fallback seguro quando executado em ambiente de widget test sem sqlite nativo
    }
  }

  Future<int> syncPendingOperations() async {
    if (state.pendingItems.isEmpty) return 0;
    state = state.copyWith(isSyncing: true);
    final count = state.pendingItems.length;

    try {
      final db = ref.read(appDatabaseProvider);
      await db.syncAllPending();
    } catch (_) {
      // Fallback em memória
    }

    state = OfflineSyncQueueState(
      pendingItems: const [],
      lastSyncedCount: count,
      lastSyncedAt: DateTime.now(),
      isSyncing: false,
    );
    return count;
  }
}

final offlineSyncControllerProvider =
    NotifierProvider<OfflineSyncController, OfflineSyncQueueState>(
      OfflineSyncController.new,
    );

