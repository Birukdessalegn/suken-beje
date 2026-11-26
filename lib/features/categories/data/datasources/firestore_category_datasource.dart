import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/categories/data/models/category_model.dart';

class FirestoreCategoryDataSource {
  FirestoreCategoryDataSource({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _categoriesRef(String shopId) {
    return _firestore
        .collection(AppConstants.shopsCollection)
        .doc(shopId)
        .collection(AppConstants.categoriesSubcollection);
  }

  Stream<List<ShopCategoryModel>> watchCategories(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _categoriesRef(shopId).orderBy('sortOrder').snapshots().map(
          (snap) => snap.docs
              .map((doc) => ShopCategoryModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<ShopCategoryModel> createCategory({
    required String shopId,
    required String name,
    int sortOrder = 0,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final docRef = _categoriesRef(shopId).doc();
    final model = ShopCategoryModel(
      id: docRef.id,
      shopId: shopId,
      name: name.trim(),
      sortOrder: sortOrder,
      isDefault: false,
      createdAt: now,
      updatedAt: now,
    );
    await docRef.set(model.toFirestore(isNew: true));
    return model;
  }

  Future<void> updateCategory({
    required String shopId,
    required String categoryId,
    required String name,
  }) async {
    await _categoriesRef(shopId).doc(categoryId).update({
      'name': name.trim(),
      'updatedAt': Timestamp.fromDate(DateTimeUtils.nowUtc()),
    });
  }

  Future<void> deleteCategory({
    required String shopId,
    required String categoryId,
  }) async {
    await _categoriesRef(shopId).doc(categoryId).delete();
  }
}
