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
}
