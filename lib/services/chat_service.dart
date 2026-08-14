import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:handifier/config/app_config.dart';
import 'package:handifier/models/message_model.dart';

class ChatService {
  static const _requestTimeout = Duration(seconds: 30);
  static const maxMessageLength = 2000;

  final http.Client _client;
  final List<MessageModel> _messages = [];

  ChatService({http.Client? client}) : _client = client ?? http.Client() {
    _messages.add(
      MessageModel(
        id: 'welcome',
        sender: 'ai',
        text: "Hello! I'm your Handifier assistant. How can I help you today?",
        timestamp: DateTime.now(),
      ),
    );
  }

  List<MessageModel> getMessages() => List.unmodifiable(_messages);

  Future<MessageModel> sendMessage(String text, {required String token}) async {
    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      throw const ChatException('Please enter a message.');
    }
    if (normalizedText.length > maxMessageLength) {
      throw const ChatException(
        'Your message is too long. Please keep it under 2,000 characters.',
      );
    }
    if (token.trim().isEmpty) {
      throw const ChatException('Your session has expired. Please sign in again.');
    }
    if (!AppConfig.enableRemoteChat) {
      throw const ChatException('The AI assistant is currently disabled.');
    }

    final userMessage = MessageModel(
      id: _newId(),
      sender: 'user',
      text: normalizedText,
      timestamp: DateTime.now(),
    );
    _messages.add(userMessage);

    try {
      final response = await _client
          .post(
            AppConfig.endpoint('/api/chat'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'message': normalizedText,
              'conversation': _messages
                  .takeLast(20)
                  .map((message) => {
                        'role': message.sender == 'user' ? 'user' : 'assistant',
                        'content': message.text,
                      })
                  .toList(),
            }),
          )
          .timeout(_requestTimeout);

      final data = _decode(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ChatException(
          data['error']?.toString() ?? 'The assistant could not respond.',
        );
      }

      final responseText = data['response']?.toString().trim();
      if (responseText == null || responseText.isEmpty) {
        throw const ChatException('The assistant returned an empty response.');
      }

      final aiMessage = MessageModel(
        id: _newId(),
        sender: 'ai',
        text: responseText,
        timestamp: DateTime.now(),
      );
      _messages.add(aiMessage);
      return aiMessage;
    } on AppConfigurationException {
      rethrow;
    } on ChatException {
      rethrow;
    } on http.ClientException {
      throw const ChatException(
        'The assistant service is unavailable. Please try again.',
      );
    } catch (error) {
      debugPrint('Chat request failed: $error');
      throw const ChatException('Unable to send your message. Please try again.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const ChatException('The assistant returned an invalid response.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}

class ChatException implements Exception {
  final String message;

  const ChatException(this.message);

  @override
  String toString() => message;
}

extension on Iterable<MessageModel> {
  Iterable<MessageModel> takeLast(int count) {
    final list = toList(growable: false);
    if (list.length <= count) return list;
    return list.sublist(list.length - count);
  }
}
