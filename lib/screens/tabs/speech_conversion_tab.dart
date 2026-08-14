import 'dart:async';

import 'package:flutter/material.dart';
import 'package:handifier/services/speech_service.dart';
import 'package:handifier/widgets/custom_button.dart';

class SpeechConversionTab extends StatefulWidget {
  const SpeechConversionTab({super.key});

  @override
  State<SpeechConversionTab> createState() => _SpeechConversionTabState();
}

class _SpeechConversionTabState extends State<SpeechConversionTab> with AutomaticKeepAliveClientMixin {
  final SpeechService _speechService = SpeechService();
  final TextEditingController _textToSpeechController = TextEditingController();
  bool _isListening = false;
  String _speechToTextResult = 'Your speech will appear here...';
  bool _isSpeechAvailable = false;
  StreamSubscription<SpeechResult>? _speechSubscription;

  @override
  void initState() {
    super.initState();
    _checkSpeechAvailability();
  }

  @override
  void dispose() {
    _speechSubscription?.cancel();
    _textToSpeechController.dispose();
    _speechService.dispose();
    super.dispose();
  }

  Future<void> _checkSpeechAvailability() async {
    final available = await _speechService.initSpeechRecognition();
    if (!mounted) return;
    setState(() {
      _isSpeechAvailable = available;
    });
  }

  Future<void> _startListening() async {
    if (!_isSpeechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Speech recognition is not available on this device'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final started = await _speechService.startListening();
    if (!mounted) return;
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to start speech recognition. Check microphone permissions.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
    });

    await _speechSubscription?.cancel();
    _speechSubscription = _speechService.speechResultStream?.listen((result) {
      if (!mounted) return;
      setState(() {
        if (result.isFinal) {
          _speechToTextResult = result.text;
        } else {
          _speechToTextResult = '${result.text} (processing...)';
        }
      });
    });
  }

  Future<void> _stopListening() async {
    await _speechService.stopListening();
    await _speechSubscription?.cancel();
    _speechSubscription = null;
    if (!mounted) return;

    setState(() {
      _isListening = false;
    });
  }

  Future<void> _speakText() async {
    final text = _textToSpeechController.text.trim();
    if (text.isNotEmpty) {
      await _speechService.speak(text);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter text to speak'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Speech Conversion',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Convert speech to text or text to speech',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Speech to Text',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    // Responsive button layout
                    screenWidth > 360
                        ? _buildWideButtonLayout()
                        : _buildNarrowButtonLayout(),
                    const SizedBox(height: 16),
                    Container(
                      height: 150,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                      ),
                      child: SingleChildScrollView(
                        child: Text(_speechToTextResult),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Text to Speech',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _textToSpeechController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Type text to convert to speech...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _speakText,
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Speak Text'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // For wider screens, show buttons side by side
  Widget _buildWideButtonLayout() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isListening ? null : _startListening,
            icon: const Icon(Icons.mic, size: 18),
            label: const Text('Start Listening'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _isListening ? _stopListening : null,
            icon: const Icon(Icons.stop, size: 18),
            label: const Text('Stop'),
          ),
        ),
      ],
    );
  }

  // For narrower screens, stack buttons vertically
  Widget _buildNarrowButtonLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: _isListening ? null : _startListening,
          icon: const Icon(Icons.mic),
          label: const Text('Start Listening'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _isListening ? _stopListening : null,
          icon: const Icon(Icons.stop),
          label: const Text('Stop'),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}