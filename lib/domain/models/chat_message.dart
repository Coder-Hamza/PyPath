/// Who wrote a chat message.
enum ChatRole { user, assistant }

/// One message in the PyPath AI chat.
class ChatMessage {
  final ChatRole role;
  final String content;
  final DateTime time;

  const ChatMessage({
    required this.role,
    required this.content,
    required this.time,
  });

  bool get isUser => role == ChatRole.user;

  Map<String, dynamic> toJson() => {
    'role': role.name,
    'content': content,
    'time': time.toIso8601String(),
  };

  static ChatMessage? fromJson(Object? json) {
    if (json is! Map) return null;
    final content = json['content'];
    if (content is! String) return null;
    return ChatMessage(
      role: json['role'] == 'user' ? ChatRole.user : ChatRole.assistant,
      content: content,
      time: DateTime.tryParse('${json['time']}') ?? DateTime.now(),
    );
  }
}
