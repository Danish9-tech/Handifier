import 'package:flutter_test/flutter_test.dart';

import 'package:handifier/config/app_config.dart';
import 'package:handifier/models/user_model.dart';
import 'package:handifier/services/chat_service.dart';

void main() {
  test('UserModel round-trips through JSON', () {
    const user = UserModel(
      id: 'user-1',
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@example.com',
      preferredLanguage: 'en',
      saveHistory: false,
    );

    final restored = UserModel.fromJson(user.toJson());

    expect(restored.id, user.id);
    expect(restored.firstName, user.firstName);
    expect(restored.lastName, user.lastName);
    expect(restored.email, user.email);
    expect(restored.preferredLanguage, user.preferredLanguage);
    expect(restored.saveHistory, isFalse);
  });

  test('production API configuration rejects an empty endpoint', () {
    if (!AppConfig.hasApiBaseUrl) {
      expect(
        () => AppConfig.endpoint('/auth/login'),
        throwsA(isA<AppConfigurationException>()),
      );
    }
  });

  test('chat service rejects unauthenticated requests', () async {
    final service = ChatService();

    expect(
      service.sendMessage('Hello', token: ''),
      throwsA(isA<ChatException>()),
    );
  });
}
