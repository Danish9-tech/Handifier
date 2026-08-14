import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:handifier/models/message_model.dart';
import 'package:handifier/providers/auth_provider.dart';
import 'package:handifier/services/chat_service.dart';
import 'package:handifier/services/speech_service.dart';
import 'package:handifier/widgets/chat_bubble.dart';

class ChatAssistantTab extends StatefulWidget {
  const ChatAssistantTab({super.key});

  @override
  State<ChatAssistantTab> createState() => _ChatAssistantTabState();
}

class _ChatAssistantTabState extends State<ChatAssistantTab> with AutomaticKeepAliveClientMixin {
  final ChatService _chatService = ChatService();
  final SpeechService _speechService = SpeechService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<MessageModel> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _speechService.dispose();
    super.dispose();
  }

  void _loadMessages() {
    setState(() {
      _messages = _chatService.getMessages();
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    
    _messageController.clear();
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final token = context.read<AuthProvider>().token;
      if (token == null || token.isEmpty) {
        throw const ChatException('Your session has expired. Please sign in again.');
      }
      final response = await _chatService.sendMessage(text, token: token);
      
      setState(() {
        _messages = _chatService.getMessages();
        _isLoading = false;
      });
      
      // Scroll to bottom
      _scrollToBottom();
      
      // Speak the response
      await _speechService.speak(response.text);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error sending message: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Padding(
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
                    'AI Chat Assistant',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chat with our AI assistant using text or gestures',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                        ),
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            return ChatBubble(
                              message: message,
                              isUser: message.sender == 'user',
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Responsive message input layout
                    screenWidth > 360
                        ? _buildWideChatInput()
                        : _buildNarrowChatInput(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // For wider screens, show input and button side by side
  Widget _buildWideChatInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _messageController,
            decoration: InputDecoration(
              hintText: 'Type your message...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              suffixIcon: IconButton(
                icon: const Icon(Icons.sign_language),
                onPressed: () {
                  // Implement gesture input
                },
              ),
            ),
            onSubmitted: (_) => _sendMessage(),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _sendMessage,
          icon: _isLoading 
              ? const SizedBox(
                  width: 16, 
                  height: 16, 
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                )
              : const Icon(Icons.send),
          label: const Text('Send'),
        ),
      ],
    );
  }

  // For narrower screens, stack input and button vertically
  Widget _buildNarrowChatInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _messageController,
          decoration: InputDecoration(
            hintText: 'Type your message...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            suffixIcon: IconButton(
              icon: const Icon(Icons.sign_language),
              onPressed: () {
                // Implement gesture input
              },
            ),
          ),
          onSubmitted: (_) => _sendMessage(),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _sendMessage,
          icon: _isLoading 
              ? const SizedBox(
                  width: 16, 
                  height: 16, 
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                )
              : const Icon(Icons.send),
          label: const Text('Send'),
        ),
      ],
    );
  }

  @override
  bool get wantKeepAlive => true;
}