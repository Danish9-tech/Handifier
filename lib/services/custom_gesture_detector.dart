import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:handifier/models/gesture_model.dart';

class CustomGestureDetector {
  CameraController? _cameraController;
  final PoseDetector _poseDetector = PoseDetector(
    options: PoseDetectorOptions(
      mode: PoseDetectionMode.stream,
      model: PoseDetectionModel.base,
    ),
  );
  
  bool _isRunning = false;
  StreamController<GestureModel>? _gestureStreamController;

  // Store recent detections for stability
  final List<String> _recentGestures = [];
  final int _historySize = 5;

  Stream<GestureModel>? get gestureStream => _gestureStreamController?.stream;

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
    
    _gestureStreamController = StreamController<GestureModel>.broadcast();
    _isRunning = true;
    _recentGestures.clear();
    
    _cameraController!.startImageStream(_processImage);
  }

  Future<void> stopCamera() async {
    _isRunning = false;
    
    if (_cameraController != null) {
      await _cameraController!.stopImageStream();
      await _cameraController!.dispose();
      _cameraController = null;
    }
    
    await _gestureStreamController?.close();
    _gestureStreamController = null;
    
    _poseDetector.close();
  }

  Future<void> _processImage(CameraImage image) async {
    if (!_isRunning) return;
    
    try {
      final inputImage = _convertCameraImageToInputImage(image);
      if (inputImage == null) return;
      
      final poses = await _poseDetector.processImage(inputImage);
      
      if (poses.isNotEmpty) {
        // Analyze the pose to detect gestures
        _analyzeGesture(poses.first);
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error processing image: $e');
      }
    }
  }

  void _analyzeGesture(Pose pose) {
    if (_gestureStreamController == null || _gestureStreamController!.isClosed) return;
    
    // Simple gesture detection based on pose landmarks
    String detectedGesture = _detectGestureFromPose(pose);
    
    // Add to history for stability
    _recentGestures.add(detectedGesture);
    if (_recentGestures.length > _historySize) {
      _recentGestures.removeAt(0);
    }
    
    // Only report a gesture if it's stable (appears multiple times in history)
    final stableGesture = _getMostFrequentGesture();
    if (stableGesture != null) {
      _gestureStreamController!.add(GestureModel(
        gesture: stableGesture,
        confidence: 0.8, // Simplified confidence value
        text: stableGesture,
      ));
    }
  }

  String _detectGestureFromPose(Pose pose) {
    // This is a simplified gesture detection algorithm
    // In a real app, you would implement more sophisticated gesture recognition
    
    // For demo purposes, we'll use a simple approach based on arm positions
    
    // Get wrist and elbow positions
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    
    // Check for "Hello" gesture (hand raised above shoulder)
    if (leftWrist != null && leftShoulder != null && leftWrist.y < leftShoulder.y) {
      return "Hello";
    }
    
    if (rightWrist != null && rightShoulder != null && rightWrist.y < rightShoulder.y) {
      return "Hello";
    }
    
    // Check for "Yes" gesture (nodding motion - simplified as right hand near head)
    if (rightWrist != null && rightShoulder != null && 
        rightWrist.y < rightShoulder.y && 
        (rightWrist.x - rightShoulder.x).abs() < 100) {
      return "Yes";
    }
    
    // Check for "No" gesture (arms crossed)
    if (leftWrist != null && rightWrist != null && 
        leftElbow != null && rightElbow != null) {
      // If left wrist is on right side and right wrist is on left side
      if (leftWrist.x > rightWrist.x) {
        return "No";
      }
    }
    
    // Check for "Thank you" gesture (hands together in front)
    if (leftWrist != null && rightWrist != null) {
      final distance = math.sqrt(
        math.pow(leftWrist.x - rightWrist.x, 2) + 
        math.pow(leftWrist.y - rightWrist.y, 2)
      );
      
      if (distance < 100) {
        return "Thank you";
      }
    }
    
    // Default to a random gesture for demo purposes
    final gestures = getSupportedGestures();
    final randomIndex = DateTime.now().millisecond % gestures.length;
    return gestures[randomIndex];
  }

  String? _getMostFrequentGesture() {
    if (_recentGestures.isEmpty) return null;
    
    // Count occurrences of each gesture
    final counts = <String, int>{};
    for (final gesture in _recentGestures) {
      counts[gesture] = (counts[gesture] ?? 0) + 1;
    }
    
    // Find the most frequent gesture
    String? mostFrequent;
    int maxCount = 0;
    
    counts.forEach((gesture, count) {
      if (count > maxCount) {
        maxCount = count;
        mostFrequent = gesture;
      }
    });
    
    // Only return if it appears at least twice
    return maxCount >= 2 ? mostFrequent : null;
  }

  InputImage? _convertCameraImageToInputImage(CameraImage image) {
    final camera = _cameraController?.description;
    if (camera == null) return null;
    
    // Get image rotation
    final rotation = InputImageRotationValue.fromRawValue(
      camera.sensorOrientation,
    ) ?? InputImageRotation.rotation0deg;
    
    // Get image format
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ?? 
        InputImageFormat.nv21;
    
    // Create InputImage
    return InputImage.fromBytes(
      bytes: _concatenatePlanes(image.planes),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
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
}

