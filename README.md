# Handifier

Handifier is a Flutter Android/iOS communication assistant prototype that combines gesture recognition, speech conversion, text-to-speech, and an AI chat assistant.

This repository is being prepared for a production beta. The mobile application is designed to keep camera and gesture processing on-device where possible, while using a secure backend for authentication, profile data, and AI chat.

## Current production foundation

The Flutter app now uses a centralized build-time API configuration, secure token storage through `flutter_secure_storage`, real HTTPS service boundaries for authentication/profile/chat, mobile permission declarations, iOS CocoaPods configuration, and non-starter foundation tests. External accounts and credentials are intentionally not committed to this repository.

The following areas still require external setup and validation before release: the production backend, database/authentication provider, AI provider, email delivery, trained gesture model, Android signing, Apple signing, store metadata, and physical-device testing.

## Requirements

Install and pin compatible versions of Flutter/Dart, Android Studio with Android SDK 35 and a JDK compatible with the project’s Java 17 settings, Xcode 15.3 or newer for iOS, CocoaPods, and the iOS 15.5 SDK. The Google ML Kit pose-detection dependency is mobile-only and requires current Android/iOS native configuration.

Create or obtain the following external resources before a production deployment:

| Resource | Purpose |
|---|---|
| HTTPS backend URL | Authentication, profile, chat, and optional gesture prediction |
| User database/authentication | Account creation, sessions, password reset, authorization |
| AI provider account | Real chat responses through the backend |
| Email provider | Password reset and email verification |
| Google Play Console account | Android distribution and Play App Signing |
| Apple Developer and App Store Connect accounts | iOS signing, TestFlight, and App Store release |
| Validated gesture model/dataset | Reliable sign-language or gesture classification |

## Configure the API endpoint

The application does not contain API keys or environment-specific URLs. Supply the backend URL at build time:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

For a release build:

```bash
flutter build appbundle \
  --release \
  --dart-define=API_BASE_URL=https://api.example.com \
  --dart-define=ENABLE_REMOTE_CHAT=true

flutter build ipa \
  --release \
  --dart-define=API_BASE_URL=https://api.example.com \
  --dart-define=ENABLE_REMOTE_CHAT=true
```

Do not put AI provider keys, database passwords, email-provider keys, or signing secrets in Dart code, `--dart-define` values shipped to the client, or the mobile repository. AI and email credentials belong on the backend.

## Backend contract

The mobile services expect these authenticated endpoints:

| Method | Endpoint | Expected purpose |
|---|---|---|
| `POST` | `/auth/login` | Returns `{ "user": {...}, "token": "..." }` |
| `POST` | `/auth/register` | Creates an account and returns a session |
| `POST` | `/auth/forgot-password` | Starts password recovery |
| `PATCH` | `/profile` | Updates the authenticated user profile |
| `POST` | `/api/chat` | Accepts a message and conversation, returns `{ "response": "..." }` |
| `POST` | `/gesture/predict` | Optional image-based prediction endpoint used by the upload flow |

The backend must enforce authentication and authorization, validate request sizes and content, rate-limit chat and prediction endpoints, use HTTPS, and return safe structured errors. The mobile client must be treated as untrusted.

## Android and iOS configuration

Android permissions for camera, microphone, network access, speech recognition, text-to-speech, Bluetooth headset support, and image selection are declared in `android/app/src/main/AndroidManifest.xml`. The Android project targets SDK 35 and has a minimum SDK of 21.

The iOS project declares camera, microphone, speech-recognition, and photo-library usage descriptions in `ios/Runner/Info.plist`. The deployment target is iOS 15.5 to match the ML Kit dependency, and `ios/Podfile` configures CocoaPods accordingly.

Before publishing, replace the placeholder identifiers `com.example.handifier`, configure Android release signing and Play App Signing, configure the Apple bundle identifier and provisioning profiles, add production icons/splash assets, and test permissions on physical devices.

## Testing

Run the analyzer and tests locally:

```bash
flutter analyze
flutter test
```

Run the application with a development backend:

```bash
flutter run \
  --dart-define=API_BASE_URL=https://staging-api.example.com \
  --dart-define=ENABLE_DEBUG_LOGGING=true
```

The repository currently cannot verify mobile builds in this sandbox because the Flutter and Xcode toolchains are not installed here. Android Studio/Xcode or CI must complete the native build, CocoaPods installation, device tests, and store archive checks.

## Privacy and safety

The app handles camera frames, microphone input, speech transcripts, selected images, authentication data, and potentially sensitive conversations. The final product needs a privacy policy, explicit permission explanations, data-retention rules, deletion behavior, secure backend logging, and a clear statement about whether camera images or gesture data leave the device.

Random or simulated gesture results must not be enabled in production. A missing or low-confidence model should report that recognition is unavailable rather than produce a fabricated communication result.

## Release checklist

Before release, complete backend deployment and authentication, email verification and password reset, AI provider configuration, gesture-model validation, Android and iOS signing, physical camera/microphone tests, crash reporting, privacy documentation, store data declarations, accessibility checks, and staging-to-production smoke tests.
