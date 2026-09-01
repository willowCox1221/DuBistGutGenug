import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import '../widgets/message_bubble.dart';

const String _welcomeMessage = '''
Hi — I'm here to help you notice when you might be "in the box."

**In the box** means you're mainly focused on justifying yourself — seeing the other person as an obstacle, a problem, or less important than your own needs and feelings.

**Out of the box** means you're seeing them as a real person, with needs, worries, and pressures just as legitimate as your own — and acting accordingly.

Tell me about a situation or a relationship that's been on your mind, and I'll help you think through which one you might be in.
''';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Used to identify this conversation in MongoDB.
  final String _conversationId = 'demo-conversation-1';

  bool _isWaitingForReply = false;

  // Android emulator uses 10.0.2.2 to reach your computer's localhost.
  static const String _apiUrl = 'http://10.0.2.2:3000';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // Load messages from MongoDB
  // ---------------------------------------------------------
  Future<void> _loadMessages() async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_apiUrl/messages/$_conversationId',
        ),
      );

      if (response.statusCode != 200) {
        debugPrint(
          'Failed to load messages: ${response.statusCode}',
        );
        _showWelcomeMessage();
        return;
      }

      final List<dynamic> data = jsonDecode(response.body);

      final loadedMessages = data
          .map(
            (json) => ChatMessage.fromJson(
              json as Map<String, dynamic>,
            ),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _messages.clear();

        if (loadedMessages.isEmpty) {
          _messages.add(
            ChatMessage(
              role: ChatRole.assistant,
              text: _welcomeMessage,
            ),
          );
        } else {
          _messages.addAll(loadedMessages);
        }
      });

      _scrollToBottom();
    } catch (e) {
      debugPrint('Failed to connect to backend: $e');

      if (!mounted) return;

      _showWelcomeMessage();
    }
  }

  void _showWelcomeMessage() {
    if (!mounted) return;

    setState(() {
      if (_messages.isEmpty) {
        _messages.add(
          ChatMessage(
            role: ChatRole.assistant,
            text: _welcomeMessage,
          ),
        );
      }
    });
  }

  // ---------------------------------------------------------
  // Save a message to MongoDB
  // ---------------------------------------------------------
  Future<void> _saveMessage(ChatMessage message) async {
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl/messages'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'conversationId': _conversationId,
          'role': message.role.name,
          'text': message.text,
          'timestamp': message.timestamp.toIso8601String(),
        }),
      );

      if (response.statusCode != 201) {
        debugPrint(
          'Failed to save message: ${response.statusCode}',
        );
        debugPrint(response.body);
      }
    } catch (e) {
      debugPrint('Failed to save message: $e');
    }
  }

  // ---------------------------------------------------------
  // Send a message
  // ---------------------------------------------------------
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();

    if (text.isEmpty || _isWaitingForReply) {
      return;
    }

    final userMessage = ChatMessage(
      role: ChatRole.user,
      text: text,
    );

    setState(() {
      _messages.add(userMessage);
      _isWaitingForReply = true;
      _controller.clear();
    });

    _scrollToBottom();

    // Save user's message to MongoDB.
    await _saveMessage(userMessage);

    // Get AI response.
    final reply = await _getStubReply(text);

    if (!mounted) return;

    final assistantMessage = ChatMessage(
      role: ChatRole.assistant,
      text: reply,
    );

    setState(() {
      _messages.add(assistantMessage);
      _isWaitingForReply = false;
    });

    // Save assistant's response to MongoDB.
    await _saveMessage(assistantMessage);

    _scrollToBottom();
  }

  // ---------------------------------------------------------
  // Temporary AI response
  // ---------------------------------------------------------
  Future<String> _getStubReply(String userText) async {
    await Future.delayed(
      const Duration(milliseconds: 900),
    );

    return "That's a placeholder reply — your MongoDB connection is "
        "saving this conversation, but the real AI backend still needs "
        "to be connected.";
  }

  // ---------------------------------------------------------
  // Scroll chat to bottom
  // ---------------------------------------------------------
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Out of the Box'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount:
                    _messages.length +
                    (_isWaitingForReply ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const TypingIndicator();
                  }

                  return MessageBubble(
                    message: _messages[index],
                  );
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        12,
        8,
        12,
        12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 5,
              textCapitalization:
                  TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText:
                    'Describe a situation on your mind…',
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.accent,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap:
                  _isWaitingForReply
                      ? null
                      : _sendMessage,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  size: 20,
                  color:
                      _isWaitingForReply
                          ? Colors.white.withOpacity(0.5)
                          : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}