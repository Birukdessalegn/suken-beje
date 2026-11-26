import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/permissions/shop_role.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/shop_management/data/models/shop_model.dart';
import 'package:suken_beje/features/shop_management/domain/entities/shop_type.dart';
import 'package:uuid/uuid.dart';

class FirestoreShopDataSource {
  FirestoreShopDataSource({
    FirebaseFirestore? firestore,
    Uuid? uuid,
  })  : _firestoreOverride = firestore,
        _uuid = uuid ?? const Uuid();

  final FirebaseFirestore? _firestoreOverride;
  final Uuid _uuid;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  Future<List<ShopModel>> getUserShops(String uid) async {
    // Query owned shops directly, plus check collectionGroup memberships
    // for employee accounts.
    final ownedSnap = await _firestore
        .collection(AppConstants.shopsCollection)
        .where('ownerId', isEqualTo: uid)
        .get();

    final Map<String, ShopModel> shopsById = {
      for (final doc in ownedSnap.docs) doc.id: ShopModel.fromFirestore(doc),
    };

    try {
      final memberSnap = await _firestore
          .collectionGroup(AppConstants.membersSubcollection)
          .where('uid', isEqualTo: uid)
          .where('isActive', isEqualTo: true)
          .get();

      for (final memberDoc in memberSnap.docs) {
        final shopRef = memberDoc.reference.parent.parent;
        if (shopRef != null && !shopsById.containsKey(shopRef.id)) {
          final shopDoc = await shopRef.get();
          if (shopDoc.exists) {
            shopsById[shopDoc.id] = ShopModel.fromFirestore(shopDoc);
          }
        }
      }
    } catch (_) {
      // If collectionGroup index is not yet deployed, owned shops still work.
    }

    final shops = shopsById.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return shops;
  }

  Future<ShopMemberModel?> getMembership({
    required String shopId,
    required String uid,
  }) async {
    final doc = await _firestore
        .collection(AppConstants.shopsCollection)
        .doc(shopId)
        .collection(AppConstants.membersSubcollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return ShopMemberModel.fromFirestore(doc, shopId: shopId);
  }

  Future<ShopModel> createShop({
    required String ownerId,
    required String name,
    required ShopType shopType,
    String? address,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final shopId = _uuid.v4();
    final template = ShopTypeConfig.getTemplate(shopType);

    final shopModel = ShopModel(
      id: shopId,
      name: name.trim(),
      shopType: shopType,
      address: address?.trim(),
      ownerId: ownerId,
      defaultLowStockThreshold: template.defaultLowStockThreshold,
      createdAt: now,
      updatedAt: now,
    );

    final shopRef =
        _firestore.collection(AppConstants.shopsCollection).doc(shopId);
    final memberRef =
        shopRef.collection(AppConstants.membersSubcollection).doc(ownerId);
    final userRef =
        _firestore.collection(AppConstants.usersCollection).doc(ownerId);

    final batch = _firestore.batch();

    // 1. Create shop document
    batch.set(
      shopRef,
      shopModel.toFirestore(suggestedUnits: template.suggestedUnits),
    );

    // 2. Assign creator as Owner in members subcollection
    batch.set(memberRef, {
      'uid': ownerId,
      'role': ShopRole.owner.value,
      'isActive': true,
      'joinedAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });

    // 3. Seed default categories for the selected shop type
    for (var i = 0; i < template.defaultCategories.length; i++) {
      final categoryName = template.defaultCategories[i];
      final catRef =
          shopRef.collection(AppConstants.categoriesSubcollection).doc();
      batch.set(catRef, {
        'name': categoryName,
        'sortOrder': i,
        'isDefault': true,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
    }

    // 4. Update user's activeShopId
    batch.set(
      userRef,
      {
        'activeShopId': shopId,
        'updatedAt': Timestamp.fromDate(now),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
    return shopModel;
  }
}
