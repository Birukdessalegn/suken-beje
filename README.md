# Suken Beje (ሱቄን በእጄ)

**"My Shop. In My Hand."** — An all-in-one inventory, POS, finance, team, and business management system designed for Ethiopian shop owners.

## Tech Stack
- **Frontend:** Flutter (Material 3), Dart, Riverpod, GoRouter, `fl_chart`, `flutter_localizations` (English & Amharic), Google Fonts (`Manrope` & `Noto Sans Ethiopic`)
- **Backend:** Firebase Authentication (Phone OTP `+251` & Google Sign-In), Cloud Firestore, Firebase Storage, Cloud Functions (`firebase/functions`), Firebase Crashlytics
- **Offline & Sync:** Firestore offline persistence + Outbox transaction queue (`connectivity_plus` & `OfflineSyncService`)
- **Currency & Time:** Ethiopian Birr (ETB) stored in integer minor units (`100 cents = 1 ETB`), UTC timestamps displayed in `Africa/Addis_Ababa`.

## Completed Milestones (1–7)
- **Milestone 1:** Project foundation, Royal Purple / Champagne Gold / White design system, Riverpod + GoRouter, English & Amharic localization, Phone OTP & Google Sign-In with account linking, Owner onboarding & 8 Shop Type templates.
- **Milestone 2:** Multi-shop switching, dynamic Categories CRUD, Inventory & Product CRUD (variants, decimal quantities, barcode scanner, Firebase Storage images, stock movements, low-stock alerts).
- **Milestone 3:** Point of Sale (`PosScreen`), Cart & Discounts, Payment Methods (`Cash`, `Telebirr`, `Bank Transfer`, `Other`), atomic checkout with cost-price snapshots, digital receipts, sales history, and refunds.
- **Milestone 4:** Team Management (`Owner`, `Sales Person`, `Inventory Manager`), in-app invitations & acceptance, role-based access control, member activation/deactivation, and audit logs.
- **Milestone 5:** Expenses management, minor-unit `FinancialCalculator` (Revenue, COGS, Gross Profit, Net Profit), Reports & Analytics with date filters and `fl_chart` breakdown, and Dashboard Net Profit integration.
- **Milestone 6:** Offline transaction outbox (`OutboxRepository`), automatic connectivity sync (`OfflineSyncService`), sync status banner, and queue inspection sheet.
- **Milestone 7:** Production readiness — Firebase Crashlytics error monitoring, `firebase.json` Rules/Indexes/Functions configuration, Android release keystore support (`android/key.properties.example`), and full automated test verification.

## Firebase Deployment
1. Deploy Firestore Security Rules & Composite Indexes:
   ```cmd
   firebase deploy --only firestore --project=signup-1bdf7
   ```
2. Install dependencies & deploy Cloud Functions:
   ```cmd
   cd firebase/functions && npm install && cd ../..
   firebase deploy --only functions --project=signup-1bdf7
   ```

## Production Release Builds
- **Android Release Keystore:**
  1. Generate a keystore (`keytool -genkey -v -keystore android/suken-beje-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias sukenbeje`).
  2. Copy `android/key.properties.example` to `android/key.properties` and fill in your passwords.
  3. Build APK or Play Store App Bundle:
     ```cmd
     flutter build apk --release --android-skip-build-dependency-validation
     flutter build appbundle --release --android-skip-build-dependency-validation
     ```
- **iOS Release:** Open `ios/Runner.xcworkspace` in Xcode on macOS, configure your Team/Bundle ID (`com.sukenbeje.app`), add `GoogleService-Info.plist`, and run `flutter build ipa --release`.

## Running Tests & Analysis
```cmd
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```
