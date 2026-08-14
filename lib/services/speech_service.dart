import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechResult {
  final String text;
  final double confidence;
  final bool isFinal;

  const SpeechResult({
    required this.text,
    required this.confidence,
    required this.isFinal,
  });
}

class SpeechService {
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speechToText = stt.SpeechToText();

  bool _isListening = false;
  bool _isInitialized = false;
  StreamController<SpeechResult>? _speechResultController;

  Stream<SpeechResult>? get speechResultStream => _speechResultController?.stream;
  bool get isListening => _isListening;

  SpeechService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
    } catch (error) {
      debugPrint('TTS initialization failed: $error');
    }
  }

  Future<bool> initSpeechRecognition() async {
    if (_isInitialized) return _speechToText.isAvailable;

    try {
      final available = await _speechToText.initialize(
        onError: (error) => debugPrint('Speech recognition error: $error'),
        onStatus: (status) => debugPrint('Speech recognition status: $status'),
      );
      _isInitialized = true;
      return available;
    } catch (error) {
      debugPrint('Speech recognition initialization failed: $error');
      _isInitialized = true;
      return false;
    }
  }

  Future<bool> startListening() async {
    if (_isListening) return true;

    final available = await initSpeechRecognition();
    if (!available) return false;

    await _speechResultController?.close();
    _speechResultController = StreamController<SpeechResult>.broadcast();
    _isListening = true;

    try {
      await _speechToText.listen(
        onResult: (result) {
          final controller = _speechResultController;
          if (controller == null || controller.isClosed) return;
          controller.add(
            SpeechResult(
              text: result.recognizedWords,
              confidence: result.confidence,
              isFinal: result.finalResult,
            ),
          );
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        localeId: 'en_US',
        cancelOnError: true,
      );
      return true;
    } catch (error) {
      debugPrint('Unable to start speech recognition: $error');
      await stopListening();
      return false;
    }
  }

  Future<void> stopListening() async {
    if (!_isListening && _speechResultController == null) return;

    try {
      await _speechToText.stop();
    } catch (error) {
      debugPrint('Unable to stop speech recognition: $error');
    } finally {
      _isListening = false;
      await _speechResultController?.close();
      _speechResultController = null;
    }
  }

  Future<void> speak(String text) async {
    final value = text.trim();
    if (value.isEmpty) return;

    try {
      await _flutterTts.speak(value);
    } catch (error) {
      debugPrint('Text-to-speech failed: $error');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (error) {
      debugPrint('Unable to stop text-to-speech: $error');
    }
  }

  Future<void> dispose() async {
    await stopListening();
    await stop();
  }

  bool isSupported() => _isInitialized && _speechToText.isAvailable;
}
