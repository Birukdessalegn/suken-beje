import 'package:equatable/equatable.dart';

enum SyncOperationType {
  saleCheckout('sale_checkout'),
  stockAdjustment('stock_adjustment');

  const SyncOperationType(this.value);
  final String value;

  static SyncOperationType fromValue(String value) {
    return SyncOperationType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SyncOperationType.saleCheckout,
    );
  }
}

enum SyncOperationStatus {
  pending('pending'),
  syncing('syncing'),
  failed('failed');

  const SyncOperationStatus(this.value);
  final String value;

  static SyncOperationStatus fromValue(String value) {
    return SyncOperationStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => SyncOperationStatus.pending,
    );
  }
}

/// A queued offline mutation waiting to be synchronized with Firestore.
///
/// The [id] serves as an idempotency key so retries never duplicate writes.
class SyncOperation extends Equatable {
  const SyncOperation({
    required this.id,
    required this.shopId,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.status = SyncOperationStatus.pending,
    this.retryCount = 0,
    this.lastError,
  });

  final String id;
  final String shopId;
  final SyncOperationType type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final SyncOperationStatus status;
  final int retryCount;
  final String? lastError;

  String get displayTitle {
    switch (type) {
      case SyncOperationType.saleCheckout:
        final receipt = payload['receiptNumber'] as String? ?? id;
        return 'Offline Sale $receipt';
      case SyncOperationType.stockAdjustment:
        final productName = payload['productName'] as String? ?? 'Product';
        return 'Stock Adjustment: $productName';
    }
  }

  SyncOperation copyWith({
    SyncOperationStatus? status,
    int? retryCount,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncOperation(
      id: id,
      shopId: shopId,
      type: type,
      payload: payload,
      createdAt: createdAt,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'type': type.value,
      'payload': payload,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'status': status.value,
      'retryCount': retryCount,
      if (lastError != null) 'lastError': lastError,
    };
  }

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    return SyncOperation(
      id: json['id'] as String,
      shopId: json['shopId'] as String,
      type: SyncOperationType.fromValue(json['type'] as String? ?? ''),
      payload: Map<String, dynamic>.from(
        json['payload'] as Map? ?? const {},
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      status: SyncOperationStatus.fromValue(json['status'] as String? ?? ''),
      retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
      lastError: json['lastError'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        shopId,
        type,
        payload,
        createdAt,
        status,
        retryCount,
        lastError,
      ];
}
