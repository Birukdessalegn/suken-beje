/// Named route path constants for Suken Beje.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String invitationJoin = '/join-invitation';
  static const String otpVerification = '/otp';
  static const String onboardingProfile = '/onboarding/profile';
  static const String onboardingShop = '/onboarding/shop';
  static const String addShop = '/shops/add';

  // Main bottom-navigation branches
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String sales = '/sales';
  static const String team = '/team';
  static const String more = '/more';

  // Inventory sub-routes
  static const String inventoryAdd = '/inventory/add';
  static const String inventoryCategories = '/inventory/categories';
  static const String inventoryScan = '/inventory/scan';
  static String inventoryDetail(String productId) => '/inventory/$productId';
  static String inventoryEdit(String productId) => '/inventory/$productId/edit';

  // Sales sub-routes
  static const String salesHistory = '/sales/history';
  static String saleReceipt(String saleId) => '/sales/receipt/$saleId';

  // Finance & Reports routes
  static const String expenses = '/more/expenses';
  static const String reports = '/reports';
  static const String loans = '/loans';
}
