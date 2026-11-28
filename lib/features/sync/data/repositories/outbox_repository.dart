import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/features/sync/domain/entities/sync_operation.dart';

/// Persistent FIFO outbox backed by [SharedPreferences].
///
/// Operations survive app restarts and are deduplicated by [SyncOperation.id].
class OutboxRepository {
  OutboxRepository(this._prefs);

  static const String storageKey = 'suken_beje_sync_outbox_v1';

  final SharedPreferences _prefs;

  List<SyncOperation> loadAll() {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final ops = decoded
          .whereType<Map<String, dynamic>>()
          .map(SyncOperation.fromJson)
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return ops;
    } catch (_) {
      return const [];
    }
  }

  Future<List<SyncOperation>> enqueue(SyncOperation operation) async {
    final current = loadAll().toList();
    if (!current.any((op) => op.id == operation.id)) {
      current.add(operation);
      await _saveAll(current);
    }
    return current;
  }

  Future<List<SyncOperation>> update(SyncOperation operation) async {
    final current = loadAll().toList();
    final idx = current.indexWhere((op) => op.id == operation.id);
    if (idx != -1) {
      current[idx] = operation;
      await _saveAll(current);
    }
    return current;
  }

  Future<List<SyncOperation>> remove(String operationId) async {
    final current = loadAll().where((op) => op.id != operationId).toList();
    await _saveAll(current);
    return current;
  }

  Future<void> clearAll() async {
    await _prefs.remove(storageKey);
  }

  Future<void> _saveAll(List<SyncOperation> ops) async {
    final encoded = jsonEncode(ops.map((e) => e.toJson()).toList());
    await _prefs.setString(storageKey, encoded);
  }
}
