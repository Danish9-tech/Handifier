import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:handifier/models/message_model.dart';

class ChatService {
  final String baseUrl = 'https://api.handifier.com'; // Replace with your actual API URL
  final List<MessageModel> _messages = [];

  ChatService() {
    // Initialize with a welcome message
    _messages.add(MessageModel(
      id: _generateId(),
      sender: 'ai',
      text: "Hello! I'm your Handifier assistant. How can I help you today?",
      timestamp: DateTime.now(),
    ));
  }

  List<MessageModel> getMessages() {
    return List.from(_messages);
  }

  Future<MessageModel> sendMessage(String text) async {
    // Add user message to the list
    final userMessage = MessageModel(
      id: _generateId(),
      sender: 'user',
      text: text,
      timestamp: DateTime.now(),
    );
    
    _messages.add(userMessage);
    
    try {
      // In a real app, you would make an API call here
      // For demo purposes, we'll simulate a response
      final aiResponse = await _simulateApiCall(text);
      
      final aiMessage = MessageModel(
        id: _generateId(),
        sender: 'ai',
        text: aiResponse,
        timestamp: DateTime.now(),
      );
      
      _messages.add(aiMessage);
      
      return aiMessage;
    } catch (e) {
      debugPrint('Error sending message: $e');
      
      final errorMessage = MessageModel(
        id: _generateId(),
        sender: 'ai',
        text: 'Sorry, I encountered an error. Please try again.',
        timestamp: DateTime.now(),
      );
      
      _messages.add(errorMessage);
      
      return errorMessage;
    }
  }

  Future<String> _simulateApiCall(String text) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    // Simple responses based on keywords
    if (text.toLowerCase().contains('hello') || text.toLowerCase().contains('hi')) {
      return 'Hello there! How can I assist you today?';
    } else if (text.toLowerCase().contains('help')) {
      return 'I can help you with gesture recognition, speech conversion, and answering questions. What would you like to do?';
    } else if (text.toLowerCase().contains('thank')) {
      return "You're welcome! Is there anything else I can help with?";
    } else {
      return 'I understand you said: "$text". How can I help with that?';
    }
    
    // Real implementation would make an API call
    /*
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': text}),
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['response'];
    } else {
      throw Exception('Failed to get response');
    }
    */
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}

