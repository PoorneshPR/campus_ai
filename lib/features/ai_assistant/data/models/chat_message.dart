/// Immutable value object representing a single message in a chat conversation.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  /// Convenience constructor for a message authored by the student.
  factory ChatMessage.user(String text) =>
      ChatMessage(text: text, isUser: true, timestamp: DateTime.now());

  /// Convenience constructor for a message returned by the AI model.
  factory ChatMessage.ai(String text) =>
      ChatMessage(text: text, isUser: false, timestamp: DateTime.now());

  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage copyWith({String? text, bool? isUser, DateTime? timestamp}) {
    return ChatMessage(
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
