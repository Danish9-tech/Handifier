import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:handifier/config/app_config.dart';
import 'package:handifier/providers/auth_provider.dart';


class GestureDetectionTab extends StatefulWidget {
  const GestureDetectionTab({super.key});

  @override
  State<GestureDetectionTab> createState() => _GestureDetectionTabState();
}

class _GestureDetectionTabState extends State<GestureDetectionTab>
    with AutomaticKeepAliveClientMixin {
  String _gesture = "No gesture detected";
  Uint8List? _imageBytes;
  bool _isLoading = false;
  String? _error;

  Future<void> pickImageAndSend() async {
    final permission = await Permission.photos.request();
    if (!permission.isGranted && !permission.isLimited) {
      setState(() => _error = 'Photo access is required to select an image.');
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final imageBytes = await picked.readAsBytes();
      setState(() => _imageBytes = imageBytes);

      setState(() {
        _isLoading = true;
        _error = null;
      });

      try {
        final result = await sendImageToBackend(imageBytes);
        if (!mounted) return;
        setState(() => _gesture = result);
      } catch (e) {
        if (!mounted) return;
        setState(() => _error = e.toString());
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<String> sendImageToBackend(Uint8List imageBytes) async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) {
      throw Exception('Your session has expired. Please sign in again.');
    }

    final request = http.MultipartRequest(
      'POST',
      AppConfig.endpoint('/gesture/predict'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(
      http.MultipartFile.fromBytes('image', imageBytes, filename: 'frame.jpg'),
    );

    final response = await request.send().timeout(const Duration(seconds: 30));
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final decoded = jsonDecode(respStr);
      return decoded['gesture'] ?? 'Unknown';
    } else {
      throw Exception('Failed to get gesture: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Title card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gesture Detection',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload a hand gesture image from your gallery. The model will predict the sign.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Gesture preview + result
          AspectRatio(
            aspectRatio: 3 / 4,
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              clipBehavior: Clip.antiAlias,
              child: Container(
                color: Colors.grey.shade100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_imageBytes != null)
                      Image.memory(_imageBytes!, fit: BoxFit.cover)
                    else
                      Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 80,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        color: Colors.black.withOpacity(0.6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Detected Gesture:',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _gesture,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (_error != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : pickImageAndSend,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file),
              label: Text(_isLoading ? 'Detecting...' : 'Upload & Detect Gesture'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

// class GestureDetectionTab extends StatefulWidget {
//   final List<CameraDescription>? cameras;

//   const GestureDetectionTab({
//     super.key,
//     this.cameras,
//   });

//   @override
//   State<GestureDetectionTab> createState() => _GestureDetectionTabState();
// }

// class _GestureDetectionTabState extends State<GestureDetectionTab> with AutomaticKeepAliveClientMixin {
//   final GestureService _gestureService = GestureService();
//   bool _isDetecting = false;
//   String _detectedText = 'Gesture detection will appear here...';
//   String _currentGesture = 'No gesture detected';
//   bool _showGestureInfo = false;
//   List<String> _supportedGestures = [];
//   CameraController? _cameraController;

//   @override
//   void initState() {
//     super.initState();
//     _supportedGestures = _gestureService.getSupportedGestures();
//   }

//   @override
//   void dispose() {
//     _stopDetection();
//     super.dispose();
//   }

//   Future<void> _requestCameraPermission() async {
//     final status = await Permission.camera.request();
//     print('Camera permission status: $status');
//     if (status != PermissionStatus.granted) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Camera permission is required to use this feature'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//       return;
//     }
//   }

//   Future<void> _startDetection() async {
//     await _requestCameraPermission();
    
//     if (widget.cameras == null || widget.cameras!.isEmpty) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('No cameras available'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//       return;
//     }

//     try {
//       // Use front camera
//       final frontCamera = widget.cameras!.firstWhere(
//         (camera) => camera.lensDirection == CameraLensDirection.front,
//         orElse: () => widget.cameras!.first,
//       );
      
//       print('Initializing camera...');
//       _cameraController = CameraController(
//         frontCamera,
//         ResolutionPreset.medium,
//         enableAudio: false,
//       );
      
//       await _cameraController!.initialize();
//       print('Camera initialized.');

//       if (!mounted) return;
      
//       setState(() {
//         _isDetecting = true;
//       });
      
//       // Start the gesture service
//       await _gestureService.startCamera(widget.cameras!);
      
//       _gestureService.gestureStream.listen((gesture) {
//         if (mounted) {
//           setState(() {
//             _currentGesture = '${gesture.gesture} (${(gesture.confidence * 100).round()}%)';
            
//             if (_detectedText == 'Gesture detection will appear here...') {
//               _detectedText = gesture.text;
//             } else {
//               _detectedText = '$_detectedText ${gesture.text}';
//             }
//           });
//         }
//       });
//     } catch (e) {
//       print('Error starting camera: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error starting camera: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _stopDetection() async {
//     if (_isDetecting) {
//       await _gestureService.stopCamera();
      
//       if (_cameraController != null) {
//         await _cameraController!.dispose();
//         _cameraController = null;
//       }
      
//       if (mounted) {
//         setState(() {
//           _isDetecting = false;
//           _currentGesture = 'No gesture detected';
//         });
//       }
//     }
//   }

//   void _clearText() {
//     setState(() {
//       _detectedText = 'Gesture detection will appear here...';
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
//     final screenWidth = MediaQuery.of(context).size.width;
    
//     return SingleChildScrollView(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             'Gesture Detection',
//                             style: Theme.of(context).textTheme.titleLarge,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         TextButton.icon(
//                           onPressed: () {
//                             setState(() {
//                               _showGestureInfo = !_showGestureInfo;
//                             });
//                           },
//                           icon: const Icon(Icons.info_outline, size: 18),
//                           label: const Text('Supported Gestures', 
//                             style: TextStyle(fontSize: 12),
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (_showGestureInfo)
//                       Container(
//                         margin: const EdgeInsets.only(top: 8),
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Theme.of(context).colorScheme.surfaceVariant,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               'Supported Gestures:',
//                               style: TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                             const SizedBox(height: 8),
//                             Wrap(
//                               spacing: 8,
//                               runSpacing: 8,
//                               children: _supportedGestures.map((gesture) {
//                                 return Chip(
//                                   label: Text(gesture),
//                                   backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
//                                 );
//                               }).toList(),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(
//                               'Position your hand clearly in front of the camera with good lighting for best results.',
//                               style: Theme.of(context).textTheme.bodySmall,
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     AspectRatio(
//                       aspectRatio: 3/4,
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Container(
//                           color: Colors.black,
//                           child: Stack(
//                             fit: StackFit.expand,
//                             children: [
//                               if (_isDetecting && _cameraController != null && _cameraController!.value.isInitialized)
//                                 CameraPreview(_cameraController!)
//                               else
//                                 Center(
//                                   child: Icon(
//                                     Icons.videocam_off,
//                                     size: 64,
//                                     color: Colors.white.withOpacity(0.5),
//                                   ),
//                                 ),
//                               Positioned(
//                                 bottom: 16,
//                                 left: 16,
//                                 right: 16,
//                                 child: Container(
//                                   padding: const EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: Colors.black.withOpacity(0.7),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Text(
//                                     'Detected: $_currentGesture',
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     // Fix for the overflowing row - use responsive layout
//                     screenWidth > 360
//                         ? _buildWideButtonLayout()
//                         : _buildNarrowButtonLayout(),
//                     const SizedBox(height: 16),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             'Converted Text:',
//                             style: Theme.of(context).textTheme.titleMedium,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         TextButton(
//                           onPressed: _detectedText == 'Gesture detection will appear here...' ? null : _clearText,
//                           child: const Text('Clear'),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Container(
//                       height: 150,
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade300),
//                         borderRadius: BorderRadius.circular(8),
//                         color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
//                       ),
//                       child: SingleChildScrollView(
//                         child: Text(_detectedText),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // For wider screens, show buttons side by side
//   Widget _buildWideButtonLayout() {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton.icon(
//             onPressed: _isDetecting ? null : _startDetection,
//             icon: const Icon(Icons.videocam, size: 18),
//             label: const Text('Start Camera'),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: OutlinedButton.icon(
//             onPressed: _isDetecting ? _stopDetection : null,
//             icon: const Icon(Icons.stop, size: 18),
//             label: const Text('Stop Camera'),
//           ),
//         ),
//       ],
//     );
//   }

//   // For narrow screens, show buttons stacked vertically
//   Widget _buildNarrowButtonLayout() {
//     return Column(
//       children: [
//         ElevatedButton.icon(
//           onPressed: _isDetecting ? null : _startDetection,
//           icon: const Icon(Icons.videocam, size: 18),
//           label: const Text('Start Camera'),
//         ),
//         const SizedBox(height: 8),
//         OutlinedButton.icon(
//           onPressed: _isDetecting ? _stopDetection : null,
//           icon: const Icon(Icons.stop, size: 18),
//           label: const Text('Stop Camera'),
//         ),
//       ],
//     );
//   }

//   @override
//   bool get wantKeepAlive => true;
// }
