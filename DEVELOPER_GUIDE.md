# Developer Guide - MySpendAtlas

This guide provides step-by-step instructions for developers to customize, reskin, and prepare the MySpendAtlas application for production.

## 1. Project Structure

The project follows a clean architecture using Riverpod for state management:

- `lib/main.dart`: Entry point. By default, it uses `ProviderScope`.
- `lib/screens/`: Contains all UI screens (Dashboard, Expenses, Reports, etc.).
- `lib/providers/`: State management logic (Riverpod providers).
- `lib/services/`: External services (PDF, Gemini, Database, etc.).
- `lib/models/`: Data models (Hive objects).
- `lib/l10n/`: Localization files (`app_localizations.dart`).
- `lib/widgets/`: Reusable UI components.
- `lib/utils/`: Theme and helper functions.

## 2. Dependencies & Setup

Ensure you have Flutter installed.

1.  **Install Dependencies**:
    ```bash
    flutter pub get
    ```
2.  **Generate Code** (Required for Hive/Riverpod):
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
    *Run this command whenever you modify models or providers.*

## 3. Reskinning the App

### Changing Colors & Theme
Navigate to `lib/utils/app_theme.dart`.
- Modify `seedColor` in `ColorScheme.fromSeed` to change the primary brand color.
- Customize `lightTheme` and `darkTheme` properties (e.g., `scaffoldBackgroundColor`, `cardColor`).

### Changing App Name
1.  **Android**: Edit `android/app/src/main/AndroidManifest.xml`:
    ```xml
    <application android:label="Your App Name" ...>
    ```
2.  **iOS**: Edit `ios/Runner/Info.plist`:
    ```xml
    <key>CFBundleDisplayName</key>
    <string>Your App Name</string>
    ```

### Changing Icons
1.  Replace the icon files in `android/app/src/main/res/can_launcher` folders.
2.  **Recommended**: Use the `flutter_launcher_icons` package.
    - Add to `pubspec.yaml`.
    - Configure `flutter_icons` section.
    - Run `dart run flutter_launcher_icons`.

## 4. Renaming the Package
The current package is `com.monapp.monapp`. To change it:

1.  **Android**:
    - Update `namespace` and `applicationId` in `android/app/build.gradle.kts`.
    - Update `package` in `android/app/src/main/AndroidManifest.xml`.
    - Move/Rename the directory structure in `android/app/src/main/kotlin/com/monapp/monapp` to match new package.
2.  **Flutter**:
    - Consider using the `change_app_package_name` package for automation:
      ```bash
      flutter pub add change_app_package_name --dev
      dart run change_app_package_name:main com.new.package.name
      ```

## 5. Configuring APIs (Gemini AI)
The app uses Google Gemini for the AI Advisor.

1.  Open `lib/services/gemini_service.dart`.
2.  Locate the API Key constant (or environment variable logic).
3.  Replace with your own API Key from Google AI Studio.
    ```dart
    // In gemini_service.dart
    final apiKey = 'YOUR_NEW_API_KEY';
    ```

## 6. Building for Production

### Android (APK & App Bundle)
We have configured a `release` signing config using `key.properties`.

1.  **Generate Keystore** (if not already done):
    ```bash
    keytool -genkey -v -keystore android/app/upload-keystore.jks ...
    ```
2.  **Configure `android/key.properties`**:
    ```properties
    storePassword=your_password
    keyPassword=your_password
    keyAlias=upload
    storeFile=upload-keystore.jks
    ```
3.  **Build**:
    - APK: `flutter build apk --release`
    - Bundle (Play Store): `flutter build appbundle --release`

The output files will be in `build/app/outputs/flutter-apk/` or `bundle/release/`.

## 7. Localization
To add a new language:
1.  Open `lib/l10n/app_localizations.dart`.
2.  Add a new key to the `_localizedValues` map (e.g., `'es': { ... }`).
3.  Update logic in `SettingsScreen` to allow selecting the new language.

## 8. Data Storage (Hive)
The app uses Hive for local storage.
- Boxes are opened in `main.dart`.
- Adapters are registered in `main.dart`.
- To clear data during dev: `Hive.deleteBoxFromDisk('box_name')`.
