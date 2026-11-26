import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';

class ShopModel extends Shop {
  const ShopModel({
    required super.id,
    required super.name,
    required super.shopType,
    super.address,
    required super.ownerId,
    required super.defaultLowStockThreshold,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ShopModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final settings = (data['settings'] as Map<String, dynamic>?) ?? {};
    return ShopModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      shopType: ShopType.fromString((data['shopType'] as String?) ?? 'other'),
      address: data['address'] as String?,
      ownerId: (data['ownerId'] as String?) ?? '',
      defaultLowStockThreshold:
          (settings['defaultLowStockThreshold'] as num?)?.toInt() ?? 5,
      createdAt: _parseTimestamp(data['createdAt']),
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore({required List<String> suggestedUnits}) {
    return {
      'name': name.trim(),
      'shopType': shopType.value,
      if (address != null && address!.trim().isNotEmpty)
        'address': address!.trim(),
      'ownerId': ownerId,
      'settings': {
        'currency': 'ETB',
        'timezone': 'Africa/Addis_Ababa',
        'defaultLowStockThreshold': defaultLowStockThreshold,
        'suggestedUnits': suggestedUnits,
      },
      'createdAt': Timestamp.fromDate(createdAt.toUtc()),
      'updatedAt': Timestamp.fromDate(updatedAt.toUtc()),
    };
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}

class ShopMemberModel extends ShopMember {
  const ShopMemberModel({
    required super.uid,
    required super.shopId,
    required super.role,
    required super.isActive,
    required super.joinedAt,
  });

  factory ShopMemberModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required String shopId,
  }) {
    final data = doc.data() ?? <String, dynamic>{};
    return ShopMemberModel(
      uid: doc.id,
      shopId: shopId,
      role: ShopRole.fromString((data['role'] as String?) ?? 'sales_person'),
      isActive: (data['isActive'] as bool?) ?? false,
      joinedAt: _parseTimestamp(data['joinedAt']),
    );
  }

  static DateTime _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate().toUtc();
    return DateTime.now().toUtc();
  }
}
