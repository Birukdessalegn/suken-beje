import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suken_beje/config/firebase/firebase_config.dart';
import 'package:suken_beje/core/constants/app_constants.dart';
import 'package:suken_beje/core/utils/date_time_utils.dart';
import 'package:suken_beje/features/expenses/data/models/expense_model.dart';
import 'package:suken_beje/features/expenses/data/models/expense_reminder_model.dart';
import 'package:suken_beje/features/expenses/domain/entities/expense_reminder.dart';
import 'package:uuid/uuid.dart';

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

  CollectionReference<Map<String, dynamic>> _remindersRef(String shopId) =>
      _firestore
          .collection(AppConstants.shopsCollection)
          .doc(shopId)
          .collection(AppConstants.expenseRemindersSubcollection);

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

  Future<ExpenseModel> createExpense(ExpenseModel model) async {
    await _expensesRef(model.shopId).doc(model.id).set(model.toFirestore());
    return model;
  }

  Future<void> updateExpense(ExpenseModel model) async {
    await _expensesRef(model.shopId).doc(model.id).update(model.toFirestore());
  }

  Future<void> deleteExpense({
    required String shopId,
    required String expenseId,
  }) async {
    await _expensesRef(shopId).doc(expenseId).delete();
  }

  Stream<List<ExpenseReminderModel>> watchExpenseReminders(String shopId) {
    if (!FirebaseConfig.isInitialized && _firestoreOverride == null) {
      return Stream.value(const []);
    }
    return _remindersRef(shopId).snapshots().map(
          (snap) => snap.docs
              .map(
                (doc) =>
                    ExpenseReminderModel.fromFirestore(doc, shopId: shopId),
              )
              .toList()
            ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate)),
        );
  }

  Future<ExpenseReminderModel> saveExpenseReminder(
    ExpenseReminderModel model,
  ) async {
    await _remindersRef(model.shopId)
        .doc(model.id)
        .set(model.toFirestore(), SetOptions(merge: true));
    return model;
  }

  Future<void> deleteExpenseReminder({
    required String shopId,
    required String reminderId,
  }) async {
    await _remindersRef(shopId).doc(reminderId).delete();
  }

  Future<void> markReminderPaid({
    required ExpenseReminder reminder,
    required String recordedBy,
  }) async {
    final nowUtc = DateTimeUtils.nowUtc();
    final nowAddis = DateTimeUtils.toAddisAbaba(nowUtc);
    final yearMonth = ExpenseReminder.yearMonthKey(nowAddis);
    final expenseId = const Uuid().v4();

    final expense = ExpenseModel(
      id: expenseId,
      shopId: reminder.shopId,
      title: reminder.title,
      category: reminder.category,
      amountMinor: reminder.amountMinor,
      notes: 'Monthly bill ($yearMonth)',
      incurredAt: nowUtc,
      recordedBy: recordedBy,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    final nextDue = ExpenseReminder.addOneMonth(
      reminder.nextDueDate,
      preferredDay: reminder.dayOfMonth,
    );

    final batch = _firestore.batch();
    batch.set(_expensesRef(reminder.shopId).doc(expenseId), expense.toFirestore());
    batch.update(_remindersRef(reminder.shopId).doc(reminder.id), {
      'lastPaidYearMonth': yearMonth,
      'nextDueDate': Timestamp.fromDate(nextDue),
      'updatedAt': Timestamp.fromDate(nowUtc),
    });
    await batch.commit();
  }
}
