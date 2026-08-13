import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:handifier/models/gesture_model.dart';

class GestureService {
  final StreamController<GestureModel> _gestureController = StreamController<GestureModel>.broadcast();
  CameraController? _cameraController;
  bool _isRunning = false;
  Timer? _simulationTimer;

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
      // We're not actually processing the image here
      // Just using the camera stream to simulate gesture detection
    });
    
    _isRunning = true;
    
    // Simulate gesture detection
    _startGestureSimulation();
  }

  void _startGestureSimulation() {
    // Simulate gesture detection every 3 seconds
    _simulationTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_isRunning) return;
      
      final gestures = getSupportedGestures();
      final randomIndex = DateTime.now().millisecond % gestures.length;
      final gesture = gestures[randomIndex];
      
      _gestureController.add(GestureModel(
        gesture: gesture,
        confidence: 0.8 + (DateTime.now().millisecond % 20) / 100, // Random confidence between 0.8 and 1.0
        text: gesture,
      ));
    });
  }

  Future<void> stopCamera() async {
    _isRunning = false;
    _simulationTimer?.cancel();
    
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

