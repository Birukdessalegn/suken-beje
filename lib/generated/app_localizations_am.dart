// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'ሱቄን በእጄ';

  @override
  String get appNameAmharic => 'ሱቄን በእጄ';

  @override
  String get appTagline => 'ሱቄ በእጄ ውስጥ።';

  @override
  String get welcomeBack => 'እንኳን ደህና መጡ';

  @override
  String get signInTitle => 'ሱቅዎን ለማስተዳደር ይግቡ';

  @override
  String get signInSubtitle => 'የኢትዮጵያ ስልክ ቁጥርዎን ያስገቡ ወይም በGoogle ይቀጥሉ';

  @override
  String get phoneNumberLabel => 'ስልክ ቁጥር';

  @override
  String get email => 'ኢሜይል';

  @override
  String get phoneNumberHint => '911 234 567';

  @override
  String get phoneValidationEmpty => 'እባክዎ ስልክ ቁጥርዎን ያስገቡ';

  @override
  String get phoneValidationInvalid =>
      'ትክክለኛ የኢትዮጵያ ስልክ ቁጥር ያስገቡ (9XXXXXXXX ወይም 7XXXXXXXX)';

  @override
  String get sendOtpButton => 'የማረጋገጫ ኮድ ላክ';

  @override
  String get orDivider => 'ወይም';

  @override
  String get continueWithGoogle => 'በGoogle ይቀጥሉ';

  @override
  String get otpTitle => 'ስልክ ቁጥር ያረጋግጡ';

  @override
  String otpSubtitle(String phone) {
    return 'ወደ $phone የተላከውን ባለ 6 አሃዝ ኮድ ያስገቡ';
  }

  @override
  String get verifyOtpButton => 'አረጋግጥና ቀጥል';

  @override
  String get resendOtpButton => 'ኮዱን እንደገና ላክ';

  @override
  String resendOtpCountdown(int seconds) {
    return 'ኮዱን በ $seconds ሰከንድ ውስጥ እንደገና ይላኩ';
  }

  @override
  String get otpInvalid => 'እባክዎ ባለ 6 አሃዝ የማረጋገጫ ኮድ ያስገቡ';

  @override
  String get areYouInvited => 'ግብዣ ደርሶዎታል?';

  @override
  String get invitationJoinTitle => 'ወደ ሱቅ ይቀላቀሉ';

  @override
  String get invitationJoinSubtitle =>
      'ግብዣው የደረሰበትን ኢሜይል ወይም ስልክ ቁጥር እና የተላከልዎትን ኮድ ያስገቡ።';

  @override
  String get invitationEmailLabel => 'የግብዣው ኢሜይል';

  @override
  String get invitationPhoneLabel => 'የግብዣው ስልክ ቁጥር';

  @override
  String get invitationCodeLabel => 'የግብዣ ኮድ';

  @override
  String get invitationCodeInvalid => 'ባለ 6 አሃዝ የግብዣ ኮድ ያስገቡ።';

  @override
  String get invalidEmailAddress => 'ትክክለኛ ኢሜይል ያስገቡ።';

  @override
  String get joinShopButton => 'ኮዱን አረጋግጥና ሱቁን ተቀላቀል';

  @override
  String get onboardingProfileTitle => 'ስለ እርስዎ ይንገሩን';

  @override
  String get onboardingProfileSubtitle => 'ለመጀመር የባለቤት መገለጫዎን እናዘጋጅ';

  @override
  String get fullNameLabel => 'ሙሉ ስም';

  @override
  String get fullNameHint => 'ለምሳሌ፡ አበበ ከበደ';

  @override
  String get fullNameValidation => 'እባክዎ ሙሉ ስምዎን ያስገቡ (ቢያንስ 2 ፊደላት)';

  @override
  String get continueButton => 'ቀጥል';

  @override
  String get onboardingShopTitle => 'ስለ ሱቅዎ ይንገሩን';

  @override
  String get onboardingShopSubtitle =>
      'ምድቦችን፣ መለኪያዎችን እና ዳሽቦርዱን ለማስተካከል የንግድ ዓይነትዎን ይምረጡ';

  @override
  String get shopNameLabel => 'የሱቅ ስም';

  @override
  String get shopNameHint => 'ለምሳሌ፡ አበበ ኮስሞቲክስ';

  @override
  String get shopNameValidation => 'እባክዎ የሱቅዎን ስም ያስገቡ';

  @override
  String get shopAddressLabel => 'የሱቅ አድራሻ (አማራጭ)';

  @override
  String get shopAddressHint => 'ለምሳሌ፡ ቦሌ መድኃኔዓለም፣ አዲስ አበባ';

  @override
  String get createShopButton => 'ሱቄን ፍጠር';

  @override
  String get shopTypeCosmetics => 'ኮስሞቲክስ';

  @override
  String get shopTypeClothing => 'ልብስ ቤት';

  @override
  String get shopTypeGrocery => 'ግሮሰሪ / ሸቀጣሸቀጥ';

  @override
  String get shopTypeElectronics => 'ኤሌክትሮኒክስ';

  @override
  String get shopTypeHardware => 'ሃርድዌር';

  @override
  String get shopTypePharmacy => 'ፋርማሲ';

  @override
  String get shopTypeFurniture => 'የቤት ዕቃዎች';

  @override
  String get shopTypeOther => 'ሌላ';

  @override
  String helloGreeting(String name) {
    return 'ሰላም፣ $name';
  }

  @override
  String get sampleDataBanner =>
      'የናሙና መረጃ — በቀጣይ ደረጃዎች ከእውነተኛ ዕቃዎችና ሽያጭ ጋር ይገናኛል';

  @override
  String get todaysSales => 'የዛሬ ሽያጭ';

  @override
  String get netProfit => 'የተጣራ ትርፍ';

  @override
  String get productsSold => 'የተሸጡ ዕቃዎች';

  @override
  String get stockValue => 'የዕቃ ዋጋ';

  @override
  String get weeklySalesTrend => 'ሳምንታዊ የሽያጭ ሁኔታ';

  @override
  String get lowStockAlertTitle => 'የዕቃ እጥረት ማስጠንቀቂያ';

  @override
  String lowStockAlertSubtitle(int count) {
    return '$count ዕቃዎች እያለቁ ነው';
  }

  @override
  String get bestSellingProducts => 'በብዛት የተሸጡ ዕቃዎች';

  @override
  String get recentTransactions => 'የቅርብ ጊዜ ግብይቶች';

  @override
  String get quickActions => 'ፈጣን እርምጃዎች';

  @override
  String get newSale => 'አዲስ ሽያጭ';

  @override
  String get addProduct => 'ዕቃ ጨምር';

  @override
  String get reports => 'ሪፖርቶች';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navInventory => 'ዕቃዎች';

  @override
  String get navSales => 'ሽያጭ';

  @override
  String get navTeam => 'ቡድን';

  @override
  String get navMore => 'ተጨማሪ';

  @override
  String get switchShop => 'ሱቅ ቀይር';

  @override
  String get addNewShop => 'አዲስ ሱቅ ጨምር';

  @override
  String get signOut => 'ውጣ';

  @override
  String get language => 'ቋንቋ';

  @override
  String get english => 'English';

  @override
  String get amharic => 'አማርኛ';

  @override
  String get comingSoonMilestone => 'በቀጣይ ደረጃ ይመጣል';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get errorGeneric => 'ችግር ተፈጥሯል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get linkAccountTitle => 'መለያ ማገናኘት';

  @override
  String get linkGoogleAccount => 'የGoogle መለያ ያገናኙ';

  @override
  String get linkPhoneAccount => 'ስልክ ቁጥር ያገናኙ';

  @override
  String get linkedStatus => 'ተገናኝቷል';

  @override
  String get notLinkedStatus => 'አልተገናኘም';

  @override
  String get currencyEtb => 'ብር';

  @override
  String get welcomeBackTitle => 'እንኳን ደህና መጡ!';

  @override
  String get changePhoneNumber => 'ስልክ ቁጥር ቀይር';

  @override
  String get viewDetails => 'ዝርዝር ይመልከቱ';

  @override
  String get viewReports => 'ሪፖርቶችን ይመልከቱ';

  @override
  String get optionalShopLogo => 'የሱቅ አርማ (አማራጭ)';

  @override
  String get uploadLogoHint => 'የሱቅዎን አርማ ለመጨመር ይንኩ';

  @override
  String get thisWeek => 'ይህ ሳምንት';

  @override
  String get lastWeek => 'ያለፈው ሳምንት';

  @override
  String get newHereHint => 'ለሱቄን በእጄ አዲስ ነዎት? ከማረጋገጫ በኋላ መለያዎ በራስ-ሰር ይፈጠራል።';

  @override
  String get searchProductsHint => 'ዕቃዎችን በስም፣ በSKU ወይም በባርኮድ ይፈልጉ...';

  @override
  String get allCategories => 'ሁሉም';

  @override
  String get lowStockOnly => 'ያለቁ / ዝቅተኛ';

  @override
  String get manageCategories => 'ምድቦች';

  @override
  String get addCategory => 'ምድብ ጨምር';

  @override
  String get categoryNameLabel => 'የምድብ ስም';

  @override
  String get noProductsTitle => 'ምንም ዕቃ የለም';

  @override
  String get noProductsSubtitle => 'የመጀመሪያውን ዕቃ ለመጨመር + ይንኩ';

  @override
  String get productNameLabel => 'የዕቃ ስም';

  @override
  String get productNameValidation => 'እባክዎ የዕቃውን ስም ያስገቡ';

  @override
  String get skuLabel => 'SKU (አማራጭ)';

  @override
  String get brandLabel => 'ብራንድ (አማራጭ)';

  @override
  String get categoryLabel => 'ምድብ';

  @override
  String get costPriceLabel => 'የግዢ ዋጋ (ብር)';

  @override
  String get sellingPriceLabel => 'የመሸጫ ዋጋ (ብር)';

  @override
  String get priceValidation => 'ትክክለኛ ዋጋ ያስገቡ';

  @override
  String get quantityLabel => 'በመጋዘን ያለ ብዛት';

  @override
  String get minStockLabel => 'ዝቅተኛ የማስጠንቀቂያ መጠን';

  @override
  String get quantityValidation => 'ትክክለኛ መጠን ያስገቡ (0 ወይም ከዚያ በላይ)';

  @override
  String get unitLabel => 'መለኪያ';

  @override
  String get barcodeLabel => 'ባርኮድ (አማራጭ)';

  @override
  String get expiryDateLabel => 'የማብቂያ ቀን (አማራጭ)';

  @override
  String get variantsLabel => 'የዕቃ ዓይነቶች (Variants)';

  @override
  String get addVariant => 'ዓይነት ጨምር';

  @override
  String get saveProduct => 'ዕቃ አስቀምጥ';

  @override
  String get editProduct => 'ዕቃ አስተካክል';

  @override
  String get deleteProduct => 'ዕቃ ሰርዝ';

  @override
  String get deleteProductConfirm => 'ይህን ዕቃ መሰረዝ ይፈልጋሉ?';

  @override
  String get adjustStock => 'መጠን አስተካክል';

  @override
  String get restock => 'ጨምር (+)';

  @override
  String get reduceStock => 'ቀንስ (-)';

  @override
  String get stockMovements => 'የዕቃ እንቅስቃሴ ታሪክ';

  @override
  String get noStockMovements => 'እስካሁን የዕቃ እንቅስቃሴ የለም';

  @override
  String get reasonLabel => 'ምክንያት / ማስታወሻ (አማራጭ)';

  @override
  String get inStockLabel => 'አለ';

  @override
  String get outOfStockLabel => 'አልቋል';

  @override
  String get lowStockBadge => 'እያለቀ ነው';

  @override
  String get scanBarcode => 'ባርኮድ ስካን';

  @override
  String get cancel => 'ተው';

  @override
  String get lockConfirmationTitle => 'ሱቄን በእጄን ቆልፈው ይውጡ?';

  @override
  String get lockConfirmationMessage =>
      'የሱቅ መለያዎ ክፍት ሆኖ ይቆያል። በሚቀጥለው ጊዜ ሲመለሱ ባዮሜትሪክስን በመጠቀም ይክፈቱት ወይም በኢሜይል ለመግባት ይምረጡ።';

  @override
  String get lockAndExit => 'ቆልፈው ይውጡ';

  @override
  String get biometricUnavailable => 'በዚህ መሣሪያ ላይ ባዮሜትሪክ መቆለፊያ አይገኝም።';

  @override
  String get biometricLockTitle => 'ሱቄን በእጄ ተቆልፏል';

  @override
  String get biometricLockMessage => 'ሱቅዎን ለመክፈት የጣት አሻራዎን ወይም የፊት መለያዎን ይጠቀሙ።';

  @override
  String get biometricVerifying => 'በማረጋገጥ ላይ...';

  @override
  String get biometricUnlockNow => 'አሁን ክፈት';

  @override
  String get biometricEmailFallback => 'በኢሜይል ይግቡ';

  @override
  String get save => 'አስቀምጥ';

  @override
  String get delete => 'ሰርዝ';

  @override
  String get productImageLabel => 'የዕቃ ፎቶ (አማራጭ)';

  @override
  String get tapToUploadImage => 'የዕቃ ፎቶ ለመጫን ይንኩ';

  @override
  String get posTitle => 'የሽያጭ መመዝገቢያ (POS)';

  @override
  String get cartTitle => 'ቅርጫት';

  @override
  String get emptyCartTitle => 'ቅርጫቱ ባዶ ነው';

  @override
  String get emptyCartSubtitle => 'ለመጨመር ዕቃዎችን ይንኩ ወይም ባርኮድ ስካን ያድርጉ';

  @override
  String get subtotalLabel => 'ንዑስ ድምር';

  @override
  String get discountLabel => 'ቅናሽ (ብር)';

  @override
  String get totalLabel => 'ጠቅላላ ድምር';

  @override
  String get paymentMethodLabel => 'የክፍያ ዘዴ';

  @override
  String get paymentCash => 'ጥሬ ገንዘብ';

  @override
  String get paymentTelebirr => 'ቴሌብር (Telebirr)';

  @override
  String get paymentBankTransfer => 'የባንክ ዝውውር';

  @override
  String get paymentOther => 'ሌላ';

  @override
  String get customerNameLabel => 'የደንበኛ ስም (አማራጭ)';

  @override
  String get completeSale => 'ሽያጭ አጠናቅቅ';

  @override
  String get saleCompleted => 'ሽያጩ ተጠናቋል!';

  @override
  String get receiptTitle => 'ደረሰኝ';

  @override
  String get receiptNumberLabel => 'የደረሰኝ ቁጥር';

  @override
  String get salesHistory => 'የሽያጭ ታሪክ';

  @override
  String get noSalesYet => 'እስካሁን ምንም ሽያጭ አልተመዘገበም';

  @override
  String get refundSale => 'ተመላሽ አድርግ';

  @override
  String get refundConfirm => 'ይህን ሽያጭ መመለስ እና የዕቃውን ብዛት ወደ መጋዘን መመለስ ይፈልጋሉ?';

  @override
  String get statusCompleted => 'ተጠናቋል';

  @override
  String get statusRefunded => 'ተመላሽ ሆኗል';

  @override
  String get grossProfitLabel => 'ጠቅላላ ትርፍ';

  @override
  String insufficientStockError(String name) {
    return 'ለ $name በቂ ዕቃ በመጋዘን የለም';
  }

  @override
  String itemsCount(int count) {
    return '$count ዕቃዎች';
  }

  @override
  String get expensesTitle => 'ወጪዎች';

  @override
  String get addExpense => 'ወጪ መዝግብ';

  @override
  String get expenseTitleLabel => 'የወጪው ርዕስ';

  @override
  String get expenseCategoryLabel => 'ምድብ';

  @override
  String get expenseAmountLabel => 'መጠን (ብር)';

  @override
  String get expenseDateLabel => 'ቀን';

  @override
  String get noExpensesYet => 'እስካሁን ምንም ወጪ አልተመዘገበም';

  @override
  String get deleteExpenseConfirm => 'ይህን ወጪ መሰረዝ ይፈልጋሉ?';

  @override
  String get reportsTitle => 'ሪፖርቶች እና ትንተና';

  @override
  String get thisMonth => 'ይህ ወር';

  @override
  String get thisYear => 'ይህ ዓመት';

  @override
  String get customRange => 'የተወሰነ ጊዜ';

  @override
  String get totalRevenue => 'ጠቅላላ ገቢ';

  @override
  String get cogsLabel => 'የተሸጡ ዕቃዎች ዋጋ (COGS)';

  @override
  String get totalExpenses => 'ጠቅላላ ወጪ';

  @override
  String get totalTransactions => 'ግብይቶች';

  @override
  String get fastMovingProducts => 'በፍጥነት የሚሸጡ ዕቃዎች';

  @override
  String get slowMovingProducts => 'በዝግታ የሚሸጡ ዕቃዎች';

  @override
  String get stockValuation => 'የመጋዘን ዕቃ ዋጋ';

  @override
  String get accessDeniedReports => 'የፋይናንስ ሪፖርቶች ለሱቅ ባለቤቶች ብቻ የተፈቀዱ ናቸው።';
}
