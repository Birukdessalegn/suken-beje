import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/core/network/api_client.dart';
import 'package:suken_beje/features/sales/domain/entities/sale.dart';
import 'package:suken_beje/features/shop_management/presentation/providers/shop_providers.dart';
import 'package:suken_beje/features/sync/data/repositories/outbox_repository.dart';
import 'package:suken_beje/features/sync/data/services/offline_sync_service.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';

class SyncState extends Equatable {
  const SyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.operations = const [],
    this.lastSyncedAt,
    this.lastConflictMessage,
  });

  final bool isOnline;
  final bool isSyncing;
  final List<SyncOperation> operations;
  final DateTime? lastSyncedAt;
  final String? lastConflictMessage;

  int get pendingCount =>
      operations.where((op) => op.status != SyncOperationStatus.failed).length;
  int get failedCount =>
      operations.where((op) => op.status == SyncOperationStatus.failed).length;
  bool get hasPending => operations.isNotEmpty;

  SyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    List<SyncOperation>? operations,
    DateTime? lastSyncedAt,
    String? lastConflictMessage,
    bool clearConflict = false,
  }) {
    return SyncState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      operations: operations ?? this.operations,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastConflictMessage: clearConflict
          ? null
          : (lastConflictMessage ?? this.lastConflictMessage),
    );
  }

  @override
  List<Object?> get props => [
        isOnline,
        isSyncing,
        operations,
        lastSyncedAt,
        lastConflictMessage,
      ];
}

final outboxRepositoryProvider = Provider<OutboxRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OutboxRepository(prefs);
});

final offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  return OfflineSyncService(api: ref.watch(apiClientProvider));
});

final connectivityResultsProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool mapResults(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  try {
    final initial = await connectivity.checkConnectivity();
    yield mapResults(initial);
  } catch (_) {
    yield true;
  }

  await for (final results in connectivity.onConnectivityChanged) {
    yield mapResults(results);
  }
});

final syncControllerProvider =
    StateNotifierProvider<SyncController, SyncState>((ref) {
  final outbox = ref.watch(outboxRepositoryProvider);
  final service = ref.watch(offlineSyncServiceProvider);
  final controller = SyncController(outbox: outbox, syncService: service);

  ref.listen<AsyncValue<bool>>(connectivityResultsProvider, (_, next) {
    next.whenData(controller.setOnline);
  }, fireImmediately: true);

  return controller;
});

class SyncController extends StateNotifier<SyncState> {
  SyncController({
    required OutboxRepository outbox,
    required OfflineSyncService syncService,
  })  : _outbox = outbox,
        _syncService = syncService,
        super(SyncState(operations: outbox.loadAll()));

  final OutboxRepository _outbox;
  final OfflineSyncService _syncService;
  bool _syncInFlight = false;

  void setOnline(bool online) {
    final wasOffline = !state.isOnline;
    state = state.copyWith(isOnline: online);
    if (online && (wasOffline || state.pendingCount > 0)) {
      unawaited(syncNow());
    }
  }

  Future<void> enqueue(SyncOperation operation) async {
    final updated = await _outbox.enqueue(operation);
    state = state.copyWith(operations: updated);
    if (state.isOnline) {
      unawaited(syncNow());
    }
  }

  Future<void> syncNow() async {
    if (_syncInFlight || !state.isOnline) return;
    final currentOps = _outbox.loadAll();
    if (currentOps.isEmpty) {
      state = state.copyWith(operations: const [], isSyncing: false);
      return;
    }

    _syncInFlight = true;
    state = state.copyWith(isSyncing: true, clearConflict: true);
    String? latestConflict;

    try {
      for (final op in currentOps) {
        if (!state.isOnline) break;
        if (op.status == SyncOperationStatus.failed && op.retryCount >= 3) {
          continue;
        }

        final syncingOp = op.copyWith(status: SyncOperationStatus.syncing);
        state = state.copyWith(operations: await _outbox.update(syncingOp));

        try {
          final result = await _syncService.processOperation(syncingOp);
          if (result.hadConflict && result.conflictMessage != null) {
            latestConflict = result.conflictMessage;
          }
          final remaining = await _outbox.remove(op.id);
          state = state.copyWith(
            operations: remaining,
            lastSyncedAt: DateTime.now().toUtc(),
          );
        } catch (e) {
          if (OfflineSyncService.isOfflineError(e)) {
            final resetOp = op.copyWith(
              status: SyncOperationStatus.pending,
              lastError: 'Waiting for connection',
            );
            state = state.copyWith(
              isOnline: false,
              operations: await _outbox.update(resetOp),
            );
            break;
          } else {
            final failedOp = op.copyWith(
              status: SyncOperationStatus.failed,
              retryCount: op.retryCount + 1,
              lastError: e.toString(),
            );
            state = state.copyWith(operations: await _outbox.update(failedOp));
          }
        }
      }
    } finally {
      _syncInFlight = false;
      state = state.copyWith(
        isSyncing: false,
        lastConflictMessage: latestConflict,
      );
    }
  }

  Future<void> retryFailed() async {
    final ops = _outbox.loadAll();
    for (final op in ops.where((o) => o.status == SyncOperationStatus.failed)) {
      await _outbox.update(
        op.copyWith(
          status: SyncOperationStatus.pending,
          retryCount: 0,
          clearError: true,
        ),
      );
    }
    state = state.copyWith(operations: _outbox.loadAll(), clearConflict: true);
    await syncNow();
  }

  Future<void> dismissOperation(String operationId) async {
    final updated = await _outbox.remove(operationId);
    state = state.copyWith(operations: updated);
  }
}

/// Converts queued offline checkout operations into [Sale] items for the active
/// shop so Dashboard and Sales History reflect them immediately while offline.
final pendingOfflineSalesProvider = Provider<List<Sale>>((ref) {
  final shopId = ref.watch(activeShopIdProvider);
  if (shopId == null) return const [];
  final syncState = ref.watch(syncControllerProvider);

  return syncState.operations
      .where(
        (op) =>
            op.shopId == shopId && op.type == SyncOperationType.saleCheckout,
      )
      .map((op) => OfflineSyncService.saleFromJson(op.payload, shopId: shopId))
      .toList();
});
