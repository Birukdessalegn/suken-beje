import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/data/models/expense_model.dart';

class FirestoreExpenseDataSource {
  FirestoreExpenseDataSource({FirebaseFirestore? firestore})
      : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      throw StateError('Firebase is not initialized.');
    }
    return _firestoreOverride ?? FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _expensesRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.expensesSubcollection);

  Stream<List<ExpenseModel>> watchExpenses(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _expensesRef(shopId)
        .orderBy('incurredAt', descending: true)
        .limit(200)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => ExpenseModel.fromFirestore(doc, shopId: shopId))
              .toList(),
        );
  }

  Future<ExpenseModel> createExpense({
    required String shopId,
    required String title,
    required String category,
    required int amountMinor,
    required DateTime incurredAt,
    required String recordedBy,
    String? notes,
  }) async {
    final now = DateTimeUtils.nowUtc();
    final docRef = _expensesRef(shopId).doc();
    final model = ExpenseModel(
      id: docRef.id,
      shopId: shopId,
      title: title.trim(),
      category: category.trim(),
      amountMinor: amountMinor,
      notes: notes,
      incurredAt: incurredAt.toUtc(),
      recordedBy: recordedBy,
      createdAt: now,
      updatedAt: now,
    );
    await docRef.set(model.toFirestore());
    return model;
  }

  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  }) async {
    await _expensesRef(shopId).doc(expenseId).delete();
  }
}
