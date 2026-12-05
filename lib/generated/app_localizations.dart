import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Suken Beje'**
  String get appName;

  /// No description provided for @appNameAmharic.
  ///
  /// In en, this message translates to:
  /// **'ሱቄን በእጄ'**
  String get appNameAmharic;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'My Shop. In My Hand.'**
  String get appTagline;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your shop'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Ethiopian phone number or continue with Google'**
  String get signInSubtitle;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'911 234 567'**
  String get phoneNumberHint;

  /// No description provided for @phoneValidationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get phoneValidationEmpty;

  /// No description provided for @phoneValidationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian phone number (9XXXXXXXX or 7XXXXXXXX)'**
  String get phoneValidationInvalid;

  /// No description provided for @sendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendOtpButton;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Phone Number'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @verifyOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyOtpButton;

  /// No description provided for @resendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendOtpButton;

  /// No description provided for @resendOtpCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendOtpCountdown(int seconds);

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code'**
  String get otpInvalid;

  /// No description provided for @areYouInvited.
  ///
  /// In en, this message translates to:
  /// **'Are you invited?'**
  String get areYouInvited;

  /// No description provided for @invitationJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a shop'**
  String get invitationJoinTitle;

  /// No description provided for @invitationJoinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address or phone number that received the invitation, then enter its code.'**
  String get invitationJoinSubtitle;

  /// No description provided for @invitationEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Invited email address'**
  String get invitationEmailLabel;

  /// No description provided for @invitationPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Invited phone number'**
  String get invitationPhoneLabel;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationCodeLabel;

  /// No description provided for @invitationCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit invitation code.'**
  String get invitationCodeInvalid;

  /// No description provided for @invalidEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmailAddress;

  /// No description provided for @joinShopButton.
  ///
  /// In en, this message translates to:
  /// **'Verify code and join shop'**
  String get joinShopButton;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up your owner profile to get started'**
  String get onboardingProfileSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Abebe Kebede'**
  String get fullNameHint;

  /// No description provided for @fullNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name (at least 2 characters)'**
  String get fullNameValidation;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @onboardingShopTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your shop'**
  String get onboardingShopTitle;

  /// No description provided for @onboardingShopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select your business type to customize categories, units, and dashboard'**
  String get onboardingShopSubtitle;

  /// No description provided for @shopNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopNameLabel;

  /// No description provided for @shopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Abebe Cosmetics & Beauty'**
  String get shopNameHint;

  /// No description provided for @shopNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter your shop name'**
  String get shopNameValidation;

  /// No description provided for @shopAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Shop Address (Optional)'**
  String get shopAddressLabel;

  /// No description provided for @shopAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bole Medhanialem, Addis Ababa'**
  String get shopAddressHint;

  /// No description provided for @createShopButton.
  ///
  /// In en, this message translates to:
  /// **'Create My Shop'**
  String get createShopButton;

  /// No description provided for @shopTypeCosmetics.
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get shopTypeCosmetics;

  /// No description provided for @shopTypeClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get shopTypeClothing;

  /// No description provided for @shopTypeGrocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get shopTypeGrocery;

  /// No description provided for @shopTypeElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get shopTypeElectronics;

  /// No description provided for @shopTypeHardware.
  ///
  /// In en, this message translates to:
  /// **'Hardware'**
  String get shopTypeHardware;

  /// No description provided for @shopTypePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get shopTypePharmacy;

  /// No description provided for @shopTypeFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get shopTypeFurniture;

  /// No description provided for @shopTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shopTypeOther;

  /// No description provided for @helloGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloGreeting(String name);

  /// No description provided for @sampleDataBanner.
  ///
  /// In en, this message translates to:
  /// **'Sample Data Mode — Connect inventory & sales in upcoming milestones'**
  String get sampleDataBanner;

  /// No description provided for @todaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get todaysSales;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @productsSold.
  ///
  /// In en, this message translates to:
  /// **'Products Sold'**
  String get productsSold;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Value'**
  String get stockValue;

  /// No description provided for @weeklySalesTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly Sales Trend'**
  String get weeklySalesTrend;

  /// No description provided for @lowStockAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get lowStockAlertTitle;

  /// No description provided for @lowStockAlertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} products are running low on stock'**
  String lowStockAlertSubtitle(int count);

  /// No description provided for @bestSellingProducts.
  ///
  /// In en, this message translates to:
  /// **'Best-Selling Products'**
  String get bestSellingProducts;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New Sale'**
  String get newSale;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get navSales;

  /// No description provided for @navTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @switchShop.
  ///
  /// In en, this message translates to:
  /// **'Switch Shop'**
  String get switchShop;

  /// No description provided for @addNewShop.
  ///
  /// In en, this message translates to:
  /// **'Add New Shop'**
  String get addNewShop;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @amharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ (Amharic)'**
  String get amharic;

  /// No description provided for @comingSoonMilestone.
  ///
  /// In en, this message translates to:
  /// **'Coming in next milestone'**
  String get comingSoonMilestone;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @linkAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Linking'**
  String get linkAccountTitle;

  /// No description provided for @linkGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Link Google Account'**
  String get linkGoogleAccount;

  /// No description provided for @linkPhoneAccount.
  ///
  /// In en, this message translates to:
  /// **'Link Phone Number'**
  String get linkPhoneAccount;

  /// No description provided for @linkedStatus.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get linkedStatus;

  /// No description provided for @notLinkedStatus.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get notLinkedStatus;

  /// No description provided for @currencyEtb.
  ///
  /// In en, this message translates to:
  /// **'ETB'**
  String get currencyEtb;

  /// No description provided for @welcomeBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBackTitle;

  /// No description provided for @changePhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Change phone number'**
  String get changePhoneNumber;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @viewReports.
  ///
  /// In en, this message translates to:
  /// **'View Reports'**
  String get viewReports;

  /// No description provided for @optionalShopLogo.
  ///
  /// In en, this message translates to:
  /// **'Shop Logo (Optional)'**
  String get optionalShopLogo;

  /// No description provided for @uploadLogoHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add your shop logo'**
  String get uploadLogoHint;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last Week'**
  String get lastWeek;

  /// No description provided for @newHereHint.
  ///
  /// In en, this message translates to:
  /// **'New to Suken Beje? Your shop account is created automatically after verification.'**
  String get newHereHint;

  /// No description provided for @searchProductsHint.
  ///
  /// In en, this message translates to:
  /// **'Search products by name, SKU, or barcode...'**
  String get searchProductsHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @lowStockOnly.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStockOnly;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get manageCategories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @noProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsTitle;

  /// No description provided for @noProductsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add your first product to this shop'**
  String get noProductsSubtitle;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productNameLabel;

  /// No description provided for @productNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a product name'**
  String get productNameValidation;

  /// No description provided for @skuLabel.
  ///
  /// In en, this message translates to:
  /// **'SKU (Optional)'**
  String get skuLabel;

  /// No description provided for @brandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand (Optional)'**
  String get brandLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @costPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchase / Cost Price (ETB)'**
  String get costPriceLabel;

  /// No description provided for @sellingPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Selling Price (ETB)'**
  String get sellingPriceLabel;

  /// No description provided for @priceValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price'**
  String get priceValidation;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity in Stock'**
  String get quantityLabel;

  /// No description provided for @minStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum Stock Alert'**
  String get minStockLabel;

  /// No description provided for @quantityValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity (0 or more)'**
  String get quantityValidation;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @barcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode (Optional)'**
  String get barcodeLabel;

  /// No description provided for @expiryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date (Optional)'**
  String get expiryDateLabel;

  /// No description provided for @variantsLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Variants'**
  String get variantsLabel;

  /// No description provided for @addVariant.
  ///
  /// In en, this message translates to:
  /// **'Add Variant'**
  String get addVariant;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save Product'**
  String get saveProduct;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProduct;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this product?'**
  String get deleteProductConfirm;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock'**
  String get adjustStock;

  /// No description provided for @restock.
  ///
  /// In en, this message translates to:
  /// **'Restock (+)'**
  String get restock;

  /// No description provided for @reduceStock.
  ///
  /// In en, this message translates to:
  /// **'Reduce (-)'**
  String get reduceStock;

  /// No description provided for @stockMovements.
  ///
  /// In en, this message translates to:
  /// **'Stock Movement History'**
  String get stockMovements;

  /// No description provided for @noStockMovements.
  ///
  /// In en, this message translates to:
  /// **'No stock movements recorded yet'**
  String get noStockMovements;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason / Note (Optional)'**
  String get reasonLabel;

  /// No description provided for @inStockLabel.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStockLabel;

  /// No description provided for @outOfStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get outOfStockLabel;

  /// No description provided for @lowStockBadge.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStockBadge;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @lockConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock Suken Beje?'**
  String get lockConfirmationTitle;

  /// No description provided for @lockConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Your shop session stays signed in. When you return, unlock with biometrics or choose email sign-in.'**
  String get lockConfirmationMessage;

  /// No description provided for @lockAndExit.
  ///
  /// In en, this message translates to:
  /// **'Lock & Exit'**
  String get lockAndExit;

  /// No description provided for @biometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric lock is unavailable on this device.'**
  String get biometricUnavailable;

  /// No description provided for @biometricLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Suken Beje Locked'**
  String get biometricLockTitle;

  /// No description provided for @biometricLockMessage.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face lock to access your shop.'**
  String get biometricLockMessage;

  /// No description provided for @biometricVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying...'**
  String get biometricVerifying;

  /// No description provided for @biometricUnlockNow.
  ///
  /// In en, this message translates to:
  /// **'Unlock Now'**
  String get biometricUnlockNow;

  /// No description provided for @biometricEmailFallback.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get biometricEmailFallback;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @productImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Image (Optional)'**
  String get productImageLabel;

  /// No description provided for @tapToUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload product photo'**
  String get tapToUploadImage;

  /// No description provided for @posTitle.
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get posTitle;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @emptyCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get emptyCartTitle;

  /// No description provided for @emptyCartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap products or scan a barcode to add items'**
  String get emptyCartSubtitle;

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotalLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount (ETB)'**
  String get discountLabel;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentTelebirr.
  ///
  /// In en, this message translates to:
  /// **'Telebirr'**
  String get paymentTelebirr;

  /// No description provided for @paymentBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get paymentBankTransfer;

  /// No description provided for @paymentOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentOther;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer Name (Optional)'**
  String get customerNameLabel;

  /// No description provided for @completeSale.
  ///
  /// In en, this message translates to:
  /// **'Complete Sale'**
  String get completeSale;

  /// No description provided for @saleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale Completed!'**
  String get saleCompleted;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @receiptNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Receipt #'**
  String get receiptNumberLabel;

  /// No description provided for @salesHistory.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get salesHistory;

  /// No description provided for @noSalesYet.
  ///
  /// In en, this message translates to:
  /// **'No sales recorded yet'**
  String get noSalesYet;

  /// No description provided for @refundSale.
  ///
  /// In en, this message translates to:
  /// **'Refund Sale'**
  String get refundSale;

  /// No description provided for @refundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Refund this sale and restore stock quantities?'**
  String get refundConfirm;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get statusRefunded;

  /// No description provided for @grossProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit'**
  String get grossProfitLabel;

  /// No description provided for @insufficientStockError.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock available for {name}'**
  String insufficientStockError(String name);

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @expenseTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Title'**
  String get expenseTitleLabel;

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategoryLabel;

  /// No description provided for @expenseAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (ETB)'**
  String get expenseAmountLabel;

  /// No description provided for @expenseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDateLabel;

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded yet'**
  String get noExpensesYet;

  /// No description provided for @deleteExpenseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get deleteExpenseConfirm;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports & Analytics'**
  String get reportsTitle;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customRange;

  /// No description provided for @totalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get totalRevenue;

  /// No description provided for @cogsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost of Goods Sold'**
  String get cogsLabel;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get totalTransactions;

  /// No description provided for @fastMovingProducts.
  ///
  /// In en, this message translates to:
  /// **'Fast-Moving Products'**
  String get fastMovingProducts;

  /// No description provided for @slowMovingProducts.
  ///
  /// In en, this message translates to:
  /// **'Slow-Moving Products'**
  String get slowMovingProducts;

  /// No description provided for @stockValuation.
  ///
  /// In en, this message translates to:
  /// **'Stock Valuation'**
  String get stockValuation;

  /// No description provided for @accessDeniedReports.
  ///
  /// In en, this message translates to:
  /// **'Financial reports are restricted to Shop Owners.'**
  String get accessDeniedReports;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
