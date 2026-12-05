// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Suken Beje';

  @override
  String get appNameAmharic => 'ሱቄን በእጄ';

  @override
  String get appTagline => 'My Shop. In My Hand.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signInTitle => 'Sign in to manage your shop';

  @override
  String get signInSubtitle =>
      'Enter your Ethiopian phone number or continue with Google';

  @override
  String get phoneNumberLabel => 'Phone Number';

  @override
  String get email => 'Email';

  @override
  String get phoneNumberHint => '911 234 567';

  @override
  String get phoneValidationEmpty => 'Please enter your phone number';

  @override
  String get phoneValidationInvalid =>
      'Enter a valid Ethiopian phone number (9XXXXXXXX or 7XXXXXXXX)';

  @override
  String get sendOtpButton => 'Send Verification Code';

  @override
  String get orDivider => 'OR';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get otpTitle => 'Verify Phone Number';

  @override
  String otpSubtitle(String phone) {
    return 'Enter the 6-digit code sent to $phone';
  }

  @override
  String get verifyOtpButton => 'Verify & Continue';

  @override
  String get resendOtpButton => 'Resend Code';

  @override
  String resendOtpCountdown(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get otpInvalid => 'Please enter the 6-digit verification code';

  @override
  String get areYouInvited => 'Are you invited?';

  @override
  String get invitationJoinTitle => 'Join a shop';

  @override
  String get invitationJoinSubtitle =>
      'Enter the email address or phone number that received the invitation, then enter its code.';

  @override
  String get invitationEmailLabel => 'Invited email address';

  @override
  String get invitationPhoneLabel => 'Invited phone number';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get invitationCodeInvalid => 'Enter the 6-digit invitation code.';

  @override
  String get invalidEmailAddress => 'Enter a valid email address.';

  @override
  String get joinShopButton => 'Verify code and join shop';

  @override
  String get onboardingProfileTitle => 'Tell us about yourself';

  @override
  String get onboardingProfileSubtitle =>
      'Let\'s set up your owner profile to get started';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'e.g. Abebe Kebede';

  @override
  String get fullNameValidation =>
      'Please enter your full name (at least 2 characters)';

  @override
  String get continueButton => 'Continue';

  @override
  String get onboardingShopTitle => 'Tell us about your shop';

  @override
  String get onboardingShopSubtitle =>
      'Select your business type to customize categories, units, and dashboard';

  @override
  String get shopNameLabel => 'Shop Name';

  @override
  String get shopNameHint => 'e.g. Abebe Cosmetics & Beauty';

  @override
  String get shopNameValidation => 'Please enter your shop name';

  @override
  String get shopAddressLabel => 'Shop Address (Optional)';

  @override
  String get shopAddressHint => 'e.g. Bole Medhanialem, Addis Ababa';

  @override
  String get createShopButton => 'Create My Shop';

  @override
  String get shopTypeCosmetics => 'Cosmetics';

  @override
  String get shopTypeClothing => 'Clothing';

  @override
  String get shopTypeGrocery => 'Grocery';

  @override
  String get shopTypeElectronics => 'Electronics';

  @override
  String get shopTypeHardware => 'Hardware';

  @override
  String get shopTypePharmacy => 'Pharmacy';

  @override
  String get shopTypeFurniture => 'Furniture';

  @override
  String get shopTypeOther => 'Other';

  @override
  String helloGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get sampleDataBanner =>
      'Sample Data Mode — Connect inventory & sales in upcoming milestones';

  @override
  String get todaysSales => 'Today\'s Sales';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get productsSold => 'Products Sold';

  @override
  String get stockValue => 'Stock Value';

  @override
  String get weeklySalesTrend => 'Weekly Sales Trend';

  @override
  String get lowStockAlertTitle => 'Low Stock Alert';

  @override
  String lowStockAlertSubtitle(int count) {
    return '$count products are running low on stock';
  }

  @override
  String get bestSellingProducts => 'Best-Selling Products';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get newSale => 'New Sale';

  @override
  String get addProduct => 'Add Product';

  @override
  String get reports => 'Reports';

  @override
  String get navHome => 'Home';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navSales => 'Sales';

  @override
  String get navTeam => 'Team';

  @override
  String get navMore => 'More';

  @override
  String get switchShop => 'Switch Shop';

  @override
  String get addNewShop => 'Add New Shop';

  @override
  String get signOut => 'Sign Out';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get amharic => 'አማርኛ (Amharic)';

  @override
  String get comingSoonMilestone => 'Coming in next milestone';

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get linkAccountTitle => 'Account Linking';

  @override
  String get linkGoogleAccount => 'Link Google Account';

  @override
  String get linkPhoneAccount => 'Link Phone Number';

  @override
  String get linkedStatus => 'Linked';

  @override
  String get notLinkedStatus => 'Not linked';

  @override
  String get currencyEtb => 'ETB';

  @override
  String get welcomeBackTitle => 'Welcome Back!';

  @override
  String get changePhoneNumber => 'Change phone number';

  @override
  String get viewDetails => 'View Details';

  @override
  String get viewReports => 'View Reports';

  @override
  String get optionalShopLogo => 'Shop Logo (Optional)';

  @override
  String get uploadLogoHint => 'Tap to add your shop logo';

  @override
  String get thisWeek => 'This Week';

  @override
  String get lastWeek => 'Last Week';

  @override
  String get newHereHint =>
      'New to Suken Beje? Your shop account is created automatically after verification.';

  @override
  String get searchProductsHint =>
      'Search products by name, SKU, or barcode...';

  @override
  String get allCategories => 'All';

  @override
  String get lowStockOnly => 'Low Stock';

  @override
  String get manageCategories => 'Categories';

  @override
  String get addCategory => 'Add Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get noProductsTitle => 'No products yet';

  @override
  String get noProductsSubtitle =>
      'Tap + to add your first product to this shop';

  @override
  String get productNameLabel => 'Product Name';

  @override
  String get productNameValidation => 'Please enter a product name';

  @override
  String get skuLabel => 'SKU (Optional)';

  @override
  String get brandLabel => 'Brand (Optional)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get costPriceLabel => 'Purchase / Cost Price (ETB)';

  @override
  String get sellingPriceLabel => 'Selling Price (ETB)';

  @override
  String get priceValidation => 'Enter a valid price';

  @override
  String get quantityLabel => 'Quantity in Stock';

  @override
  String get minStockLabel => 'Minimum Stock Alert';

  @override
  String get quantityValidation => 'Enter a valid quantity (0 or more)';

  @override
  String get unitLabel => 'Unit';

  @override
  String get barcodeLabel => 'Barcode (Optional)';

  @override
  String get expiryDateLabel => 'Expiry Date (Optional)';

  @override
  String get variantsLabel => 'Product Variants';

  @override
  String get addVariant => 'Add Variant';

  @override
  String get saveProduct => 'Save Product';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get deleteProduct => 'Delete Product';

  @override
  String get deleteProductConfirm =>
      'Are you sure you want to delete this product?';

  @override
  String get adjustStock => 'Adjust Stock';

  @override
  String get restock => 'Restock (+)';

  @override
  String get reduceStock => 'Reduce (-)';

  @override
  String get stockMovements => 'Stock Movement History';

  @override
  String get noStockMovements => 'No stock movements recorded yet';

  @override
  String get reasonLabel => 'Reason / Note (Optional)';

  @override
  String get inStockLabel => 'In Stock';

  @override
  String get outOfStockLabel => 'Out of Stock';

  @override
  String get lowStockBadge => 'Low Stock';

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String get cancel => 'Cancel';

  @override
  String get lockConfirmationTitle => 'Lock Suken Beje?';

  @override
  String get lockConfirmationMessage =>
      'Your shop session stays signed in. When you return, unlock with biometrics or choose email sign-in.';

  @override
  String get lockAndExit => 'Lock & Exit';

  @override
  String get biometricUnavailable =>
      'Biometric lock is unavailable on this device.';

  @override
  String get biometricLockTitle => 'Suken Beje Locked';

  @override
  String get biometricLockMessage =>
      'Use your fingerprint or face lock to access your shop.';

  @override
  String get biometricVerifying => 'Verifying...';

  @override
  String get biometricUnlockNow => 'Unlock Now';

  @override
  String get biometricEmailFallback => 'Use email instead';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get productImageLabel => 'Product Image (Optional)';

  @override
  String get tapToUploadImage => 'Tap to upload product photo';

  @override
  String get posTitle => 'Point of Sale';

  @override
  String get cartTitle => 'Cart';

  @override
  String get emptyCartTitle => 'Your cart is empty';

  @override
  String get emptyCartSubtitle => 'Tap products or scan a barcode to add items';

  @override
  String get subtotalLabel => 'Subtotal';

  @override
  String get discountLabel => 'Discount (ETB)';

  @override
  String get totalLabel => 'Total';

  @override
  String get paymentMethodLabel => 'Payment Method';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentTelebirr => 'Telebirr';

  @override
  String get paymentBankTransfer => 'Bank Transfer';

  @override
  String get paymentOther => 'Other';

  @override
  String get customerNameLabel => 'Customer Name (Optional)';

  @override
  String get completeSale => 'Complete Sale';

  @override
  String get saleCompleted => 'Sale Completed!';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptNumberLabel => 'Receipt #';

  @override
  String get salesHistory => 'Sales History';

  @override
  String get noSalesYet => 'No sales recorded yet';

  @override
  String get refundSale => 'Refund Sale';

  @override
  String get refundConfirm => 'Refund this sale and restore stock quantities?';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get grossProfitLabel => 'Gross Profit';

  @override
  String insufficientStockError(String name) {
    return 'Not enough stock available for $name';
  }

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get expenseTitleLabel => 'Expense Title';

  @override
  String get expenseCategoryLabel => 'Category';

  @override
  String get expenseAmountLabel => 'Amount (ETB)';

  @override
  String get expenseDateLabel => 'Date';

  @override
  String get noExpensesYet => 'No expenses recorded yet';

  @override
  String get deleteExpenseConfirm => 'Delete this expense?';

  @override
  String get reportsTitle => 'Reports & Analytics';

  @override
  String get thisMonth => 'This Month';

  @override
  String get thisYear => 'This Year';

  @override
  String get customRange => 'Custom';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get cogsLabel => 'Cost of Goods Sold';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get totalTransactions => 'Transactions';

  @override
  String get fastMovingProducts => 'Fast-Moving Products';

  @override
  String get slowMovingProducts => 'Slow-Moving Products';

  @override
  String get stockValuation => 'Stock Valuation';

  @override
  String get accessDeniedReports =>
      'Financial reports are restricted to Shop Owners.';
}
