import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class ModelManager {
  /// Initialize the model - this ensures the model is ready to use
  static Future<bool> initializeModel() async {
    try {
      // The model is already included in google_mlkit_pose_detection
      if (kDebugMode) {
        print('Pose detection model initialized successfully');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing model: $e');
      }
      return false;
    }
  }
  
  /// Create the necessary directories for models
  static Future<void> ensureModelDirectories() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final modelDir = Directory('${appDir.path}/models');
      if (!await modelDir.exists()) {
        await modelDir.create(recursive: true);
      }
      
      if (kDebugMode) {
        print('Model directory created at: ${modelDir.path}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating model directories: $e');
      }
    }
  }
}

