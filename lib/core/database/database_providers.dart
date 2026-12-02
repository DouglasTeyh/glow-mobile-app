import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/booking/presentation/providers/booking_flow_provider.dart';
import '../../features/payment/data/datasources/glow_api_payment_datasource.dart';
import '../../features/payment/domain/entities/checkout_quote.dart';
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
    } catch (_) {}
  }

  Future<int> syncPendingOperations() async {
    if (state.pendingItems.isEmpty) return 0;
    state = state.copyWith(isSyncing: true);

    var synced = 0;
    final db = ref.read(appDatabaseProvider);
    try {
      synced = await db.syncAllPending(_dispatchPendingEntry);
    } catch (_) {
      synced = 0;
    }

    final stillPending = <Map<String, dynamic>>[];
    for (final item in state.pendingItems) {
      final payload = Map<String, dynamic>.from(
        (item['payload'] as Map?) ?? const {},
      );
      final id = payload['id']?.toString();
      final wasSynced = await _isEntrySynced(db, item, id);
      if (!wasSynced) {
        stillPending.add(item);
      }
    }

    state = OfflineSyncQueueState(
      pendingItems: stillPending,
      lastSyncedCount: synced,
      lastSyncedAt: DateTime.now(),
      isSyncing: false,
    );
    return synced;
  }

  Future<bool> _isEntrySynced(
    AppDatabase db,
    Map<String, dynamic> item,
    String? id,
  ) async {
    if (id == null) return false;
    final pending = await db.getPendingSyncEntries();
    final payload = Map<String, dynamic>.from(
      (item['payload'] as Map?) ?? const {},
    );
    for (final entry in pending) {
      if (entry.entity != item['entity']) continue;
      try {
        final map = jsonDecode(entry.payload) as Map<String, dynamic>;
        if (map['id']?.toString() == id &&
            map['updated_at']?.toString() == payload['updated_at']) {
          // Same logical operation is still queued: not synced.
          return false;
        }
      } catch (_) {}
    }
    return true;
  }

  /// Sends a queued booking to the API. Returns `true` only when the server
  /// accepted the charge, so the queue never drops an unsent reservation.
  Future<bool> _dispatchPendingEntry(SyncQueueEntry entry) async {
    if (entry.entity != 'bookings' &&
        entry.operation != 'CREATE_AND_CONFIRM_PAYMENT') {
      // Unknown entities are not sent blindly; keep them for manual review.
      return false;
    }

    Map<String, dynamic> payload;
    try {
      payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    } catch (_) {
      return false;
    }

    final profile = ref.read(authActiveUserProfileProvider);
    final cpf = profile?.cpfCnpj.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    final email = profile?.email.trim() ?? '';
    final name = profile?.fullName.trim() ?? '';
    final establishmentId = (payload['salonId'] ?? '').toString();
    final bookingId = (payload['id'] ?? '').toString();
    final totalCents = (payload['totalServiceCents'] as num?)?.toInt() ?? 0;

    if (cpf.length != 11 ||
        email.isEmpty ||
        name.isEmpty ||
        establishmentId.isEmpty ||
        bookingId.isEmpty ||
        totalCents <= 0) {
      return false;
    }

    final methodName = (payload['method'] ?? 'pix').toString().toLowerCase();
    if (methodName != 'pix') {
      // Card data is never persisted on device; re-enter the card to pay.
      return false;
    }

    final api = GlowApiPaymentDataSource();
    final walletId = await api.fetchSalonWalletId(establishmentId) ?? 'NO_SPLIT';
    final scope = (payload['scope'] ?? '').toString().contains('full')
        ? PaymentScope.full100Percent
        : PaymentScope.deposit20Percent;

    final response = await api.checkout(
      bookingId: bookingId,
      establishmentId: establishmentId,
      salonWalletId: walletId,
      salonName: (payload['salon'] ?? '').toString(),
      bookingDate: payload['dateIso']?.toString(),
      bookingTime: payload['time']?.toString(),
      serviceName: payload['service']?.toString(),
      customerName: name,
      customerEmail: email,
      customerCpfCnpj: cpf,
      totalServiceCents: totalCents,
      scope: scope,
      method: CheckoutPaymentMethod.pix,
    );

    if (response == null) return false;

    ref
        .read(bookingFlowProvider.notifier)
        .markBookingSynced(bookingId);
    return true;
  }
}

final offlineSyncControllerProvider =
    NotifierProvider<OfflineSyncController, OfflineSyncQueueState>(
      OfflineSyncController.new,
    );

