enum ChatRole { user, assistant }

class ChatMessage {
  final ChatRole role;
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.text,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  
  Map<String, dynamic> toJson() {
    return {
      'role': role.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
    };
  }


  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      role: json['role'] == 'user'
          ? ChatRole.user
          : ChatRole.assistant,
      text: json['text'] ?? '',
      timestamp: DateTime.parse(
        json['timestamp'],
      ),
    );
  }
}