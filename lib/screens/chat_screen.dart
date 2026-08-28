import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import '../widgets/message_bubble.dart';

/// Brief, original explanation of the concept this app is built around,
/// shown as the assistant's opening message. Written in our own words,
/// not quoted from the book.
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
  final List<ChatMessage> _messages = [
    ChatMessage(role: ChatRole.assistant, text: _welcomeMessage),
  ];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isWaitingForReply = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isWaitingForReply) return;

    setState(() {
      _messages.add(ChatMessage(role: ChatRole.user, text: text));
      _isWaitingForReply = true;
      _controller.clear();
    });
    _scrollToBottom();

    // ---------------------------------------------------------------
    // TODO: this is the hook point for the real AI backend.
    // Replace _getStubReply(text) with a call to your API of choice —
    // send `_messages` as conversation history plus a system prompt
    // built from `_welcomeMessage`'s concept, and use the returned
    // text below instead of the stub.
    // ---------------------------------------------------------------
    final reply = await _getStubReply(text);

    if (!mounted) return;
    setState(() {
      _messages.add(ChatMessage(role: ChatRole.assistant, text: reply));
      _isWaitingForReply = false;
    });
    _scrollToBottom();
  }

  /// Placeholder reply so the UI is fully demoable without a backend.
  /// Swap this out once the API is wired up.
  Future<String> _getStubReply(String userText) async {
    await Future.delayed(const Duration(milliseconds: 900));
    return "That's a placeholder reply — wire up your API in "
        "`_sendMessage()` in `chat_screen.dart` to get real responses "
        "about whether this sounds like being in the box or out of it.";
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: _messages.length + (_isWaitingForReply ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const TypingIndicator();
                  }
                  return MessageBubble(message: _messages[index]);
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
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Describe a situation on your mind…',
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
              onTap: _isWaitingForReply ? null : _sendMessage,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(
                  Icons.arrow_upward_rounded,
                  size: 20,
                  color: _isWaitingForReply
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
