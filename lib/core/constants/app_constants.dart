/// Application-wide constants for Suken Beje.
abstract final class AppConstants {
  static const String appName = 'Suken Beje';
  static const String appNameAmharic = 'ሱቄን በእጄ';
  static const String appTagline = 'My Shop. In My Hand.';

  // Currency
  static const String currencyCode = 'ETB';
  static const int minorUnitsPerEtb = 100;

  // Timezone
  static const String displayTimezone = 'Africa/Addis_Ababa';

  // Ethiopia Country Code
  static const String ethiopiaCountryCode = '+251';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String shopsCollection = 'shops';
  static const String membersSubcollection = 'members';
  static const String categoriesSubcollection = 'categories';
  static const String productsSubcollection = 'products';
  static const String salesSubcollection = 'sales';
  static const String expensesSubcollection = 'expenses';
  static const String expenseRemindersSubcollection = 'expense_reminders';
  static const String suppliersSubcollection = 'suppliers';
  static const String purchasesSubcollection = 'purchases';
  static const String invitationsSubcollection = 'invitations';
  static const String stockMovementsSubcollection = 'stock_movements';
  static const String loansSubcollection = 'loans';
  static const String auditLogsSubcollection = 'audit_logs';

  // Local Preferences Keys
  static const String prefSelectedShopId = 'selected_shop_id';
  static const String prefLocaleCode = 'preferred_locale_code';
}
