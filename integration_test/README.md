# Handifier integration tests

These tests use Flutter’s `integration_test` package and are intended to run against a disposable staging backend on both physical Android and iOS devices. They cover cold start, login validation, guest navigation, authenticated navigation, profile access, speech/gesture screen availability, and authenticated chat submission.

## Required staging configuration

The authenticated journeys require a real staging account and the staging API URL:

```bash
E2E_TEST_EMAIL=qa-user@example.com
E2E_TEST_PASSWORD='use-a-disposable-test-password'
API_BASE_URL=https://staging-api.example.com
```

The test account must be disposable, contain no real personal information, and have permission to use the chat and gesture endpoints. The test suite clears secure storage before each app launch, so it must not be used with a personal account.

## Run on Android

Connect an Android device with USB debugging enabled and verify it appears in `flutter devices`. From the repository root, run:

```bash
flutter pub get
flutter test integration_test/app_test.dart \
  -d <ANDROID_DEVICE_ID> \
  --dart-define=API_BASE_URL=https://staging-api.example.com \
  --dart-define=E2E_TEST_EMAIL=qa-user@example.com \
  --dart-define=E2E_TEST_PASSWORD='use-a-disposable-test-password' \
  --dart-define=ENABLE_REMOTE_CHAT=true
```

If a shell interprets special characters in the password, pass the value using a CI secret or use a password containing only shell-safe characters for the disposable test account.

## Run on iOS

Use a Mac with Xcode, pair a physical iPhone, enable Developer Mode, run `pod install` in `ios/`, and verify the device appears in `flutter devices`. Then run:

```bash
flutter pub get
cd ios && pod install && cd ..
flutter test integration_test/app_test.dart \
  -d <IOS_DEVICE_ID> \
  --dart-define=API_BASE_URL=https://staging-api.example.com \
  --dart-define=E2E_TEST_EMAIL=qa-user@example.com \
  --dart-define=E2E_TEST_PASSWORD='use-a-disposable-test-password' \
  --dart-define=ENABLE_REMOTE_CHAT=true
```

## Test limitations

The current tests intentionally do not automate OS permission dialogs or image-picker selection because those flows require platform-specific driver support and controlled device fixtures. Use the manual QA checklist for camera, microphone, photo-library, speech-recognition, and gesture-model validation. Add platform-specific Appium, Maestro, or patrol coverage later if permission-dialog automation and gallery fixtures are required in CI.

The authenticated tests are skipped when `E2E_TEST_EMAIL` or `E2E_TEST_PASSWORD` is missing. The startup, validation, and guest-navigation tests remain available, but the guest flow is not a substitute for authenticated backend testing.

## Recommended CI strategy

Run unit/widget tests on every pull request. Run these integration tests nightly or before a release candidate on dedicated Android and iOS devices using protected CI secrets. Do not print the test password or backend token in CI logs, and do not run the suite against production accounts or production data.

## GitHub Actions secrets

Create these repository or protected-environment secrets under **Settings → Secrets and variables → Actions**:

| Secret | Value |
|---|---|
| `E2E_API_BASE_URL` | HTTPS staging backend URL, for example `https://staging-api.example.com` |
| `E2E_TEST_EMAIL` | Disposable staging QA account email |
| `E2E_TEST_PASSWORD` | Disposable staging QA account password |

The workflow passes these values to Flutter as build-time defines. The password and API URL are never hard-coded in the repository. Use a staging account with no real personal data and restrict the workflow’s backend permissions to test data.

The workflow runs on every pull request and on manual dispatch. Android runs on an Android 35 emulator through `reactivecircus/android-emulator-runner`; iOS runs on a GitHub-hosted macOS runner with an available iPhone simulator. iOS simulator jobs do not require Apple signing certificates, but they do require the macOS/Xcode runner. Physical-device coverage, OS permission dialogs, and camera/gallery fixtures still require a separate device lab or scheduled device-testing service.

For pull requests originating from forks, GitHub does not pass repository secrets to the workflow by default. The authenticated tests will therefore be unable to run with staging credentials for an untrusted fork; do not solve this by exposing secrets through `pull_request_target` or by printing secret values. Use the workflow’s non-authenticated checks for untrusted contributions, or run authenticated integration tests only after review in a trusted branch/environment. GitHub documents that secrets are not passed to workflows triggered from forked repositories [1].

## References

[1]: https://docs.github.com/actions/security-guides/using-secrets-in-github-actions "GitHub Actions: Using secrets in GitHub Actions"
