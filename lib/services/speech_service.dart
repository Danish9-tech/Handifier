import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpeechResult {
  final String text;
  final double confidence;
  final bool isFinal;

  SpeechResult({
    required this.text,
    required this.confidence,
    required this.isFinal,
  });
}

class SpeechService {
  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speechToText = stt.SpeechToText();

  bool _isListening = false;
  StreamController<SpeechResult>? _speechResultController;

  Stream<SpeechResult>? get speechResultStream => _speechResultController?.stream;

  SpeechService() {
    _initTts();
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
    }
  }

  Future<bool> initSpeechRecognition() async {
    try {
      bool available = await _speechToText.initialize(
        onError: (error) => debugPrint('Speech recognition error: $error'),
        onStatus: (status) => debugPrint('Speech recognition status: $status'),
      );
      
      return available;
    } catch (e) {
      debugPrint('Error initializing speech recognition: $e');
      return false;
    }
  }

  Future<void> startListening() async {
    if (!_isListening) {
      _speechResultController = StreamController<SpeechResult>.broadcast();
      
      bool available = await _speechToText.initialize();
      if (available) {
        _isListening = true;
        
        await _speechToText.listen(
          onResult: (result) {
            if (_speechResultController == null || _speechResultController!.isClosed) return;
            
            _speechResultController!.add(SpeechResult(
              text: result.recognizedWords,
              confidence: result.confidence,
              isFinal: result.finalResult,
            ));
          },
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          localeId: 'en_US',
          onSoundLevelChange: (level) => debugPrint('Sound level: $level'),
          cancelOnError: true,
        );
      }
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
      
      await _speechResultController?.close();
      _speechResultController = null;
    }
  }

  Future<void> speak(String text) async {
    try {
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint('Error speaking text: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }

  Future<void> dispose() async {
    await stopListening();
    await _flutterTts.stop();
    await _speechResultController?.close();
  }

  bool isSupported() {
    return _speechToText.isAvailable;
  }
}

