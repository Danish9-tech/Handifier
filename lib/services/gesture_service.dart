import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:handifier/models/gesture_model.dart';

class GestureService {
  final StreamController<GestureModel> _gestureController = StreamController<GestureModel>.broadcast();
  CameraController? _cameraController;
  bool _isRunning = false;

  Stream<GestureModel> get gestureStream => _gestureController.stream;

  Future<void> startCamera(List<CameraDescription> cameras) async {
    if (cameras.isEmpty) {
      throw Exception('No cameras available');
    }
    
    // Use the front camera for better gesture detection
    final camera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    
    _cameraController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    
    await _cameraController!.initialize();
    await _cameraController!.startImageStream((_) {
      // Image processing is intentionally not reported until a validated
      // gesture model is configured. Never emit fabricated detections.
    });

    _isRunning = true;
  }

  Future<void> stopCamera() async {
    _isRunning = false;
    if (_cameraController != null) {
      await _cameraController!.stopImageStream();
      await _cameraController!.dispose();
      _cameraController = null;
    }
  }

  List<String> getSupportedGestures() {
    return [
      'Hello',
      'Thank you',
      'Yes',
      'No',
      'Help',
      'I love you',
      'Please',
      'Water',
      'Food',
      'Medicine',
    ];
  }

  void dispose() {
    stopCamera();
    _gestureController.close();
  }
}

