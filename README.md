# Suken Beje (ሱቄን በእጄ)

**"My Shop. In My Hand."** — An all-in-one inventory, sales, and business management system designed for Ethiopian shop owners.

## Tech Stack
- **Frontend:** Flutter (Material 3), Dart, Riverpod, GoRouter, `fl_chart`, `flutter_localizations` (English & Amharic), Google Fonts
- **Backend:** Firebase Authentication (Phone OTP `+251` & Google Sign-In), Cloud Firestore, Firebase Storage, Cloud Functions (upcoming milestones)
- **Currency & Time:** Ethiopian Birr (ETB) stored in integer minor units (`100 cents = 1 ETB`), UTC timestamps displayed in `Africa/Addis_Ababa`.

## Current Progress
- **Milestone 1 (Complete):** Project foundation, Material 3 design system, Riverpod + GoRouter setup, English/Amharic localization, Splash screen, Phone + OTP & Google Sign-In with account linking, Owner onboarding & Shop Type configuration (8 business types), Multi-shop creation & switching, Initial Dashboard (clearly labeled sample metrics), and initial Firestore Security Rules.

## Firebase Setup (Required Before Live Run)
1. Create a Firebase project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** providers:
   - **Phone** (add test numbers for development if needed)
   - **Google** (add SHA-1 & SHA-256 fingerprints for Android)
3. Enable **Cloud Firestore** and deploy `firebase/firestore.rules` and `firebase/firestore.indexes.json`.
4. Run FlutterFire CLI to generate platform config files (`google-services.json` for Android, `GoogleService-Info.plist` for iOS, and `firebase_options.dart`):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   > **Note:** Never commit service account keys or Firebase Admin SDK credentials to this repository.

## Running the App
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
