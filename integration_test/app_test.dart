import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:handifier/main.dart';

const _testEmail = String.fromEnvironment('E2E_TEST_EMAIL');
const _testPassword = String.fromEnvironment('E2E_TEST_PASSWORD');

Future<void> _launchFreshApp(WidgetTester tester) async {
  await const FlutterSecureStorage().deleteAll();
  await tester.pumpWidget(createApp());
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> _enterLoginCredentials(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  final emailField = find.byKey(const Key('login_email_field'));
  final passwordField = find.byKey(const Key('login_password_field'));
  expect(emailField, findsOneWidget);
  expect(passwordField, findsOneWidget);
  await tester.enterText(emailField, email);
  await tester.enterText(passwordField, password);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Handifier critical journeys', () {
    testWidgets('cold start reaches login and validates empty credentials',
        (tester) async {
      await _launchFreshApp(tester);

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('guest journey reaches all core tabs', (tester) async {
      await _launchFreshApp(tester);

      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();

      expect(find.text('Gesture'), findsOneWidget);
      expect(find.text('Speech'), findsOneWidget);
      expect(find.text('Chat'), findsOneWidget);

      await tester.tap(find.text('Speech'));
      await tester.pumpAndSettle();
      expect(find.text('Speech Conversion'), findsOneWidget);

      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      expect(find.text('AI Chat Assistant'), findsOneWidget);
    });

    testWidgets(
      'authenticated journey reaches profile, speech, gesture, and chat',
      (tester) async {
        await _launchFreshApp(tester);
        await _enterLoginCredentials(
          tester,
          email: _testEmail,
          password: _testPassword,
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pump(const Duration(seconds: 30));
        await tester.pumpAndSettle();

        expect(find.text('Gesture'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget);

        await tester.tap(find.byIcon(Icons.person));
        await tester.pumpAndSettle();
        expect(find.text('Your Profile'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Speech'));
        await tester.pumpAndSettle();
        expect(find.text('Speech Conversion'), findsOneWidget);

        await tester.tap(find.text('Gesture'));
        await tester.pumpAndSettle();
        expect(find.text('Gesture Detection'), findsOneWidget);
        expect(find.text('Upload & Detect Gesture'), findsOneWidget);

        await tester.tap(find.text('Chat'));
        await tester.pumpAndSettle();
        expect(find.text('AI Chat Assistant'), findsOneWidget);
      },
      skip: _testEmail.isEmpty || _testPassword.isEmpty
          ? 'Provide E2E_TEST_EMAIL and E2E_TEST_PASSWORD for staging authentication.'
          : null,
    );

    testWidgets(
      'authenticated chat journey submits a message',
      (tester) async {
        await _launchFreshApp(tester);
        await _enterLoginCredentials(
          tester,
          email: _testEmail,
          password: _testPassword,
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pump(const Duration(seconds: 30));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chat'));
        await tester.pumpAndSettle();

        final messageField = find.byType(TextField);
        expect(messageField, findsOneWidget);
        await tester.enterText(messageField, 'Hello from the E2E test.');
        await tester.tap(find.text('Send'));
        await tester.pump(const Duration(seconds: 35));
        await tester.pumpAndSettle();

        expect(find.text('Hello from the E2E test.'), findsOneWidget);
      },
      skip: _testEmail.isEmpty || _testPassword.isEmpty
          ? 'Provide E2E_TEST_EMAIL and E2E_TEST_PASSWORD for staging authentication.'
          : null,
    );
  });
}
