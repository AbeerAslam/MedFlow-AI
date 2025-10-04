// lib/models/chat_message.dart
class RagChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  RagChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
  factory RagChatMessage.fromJson(Map<String, dynamic> json) {
    return RagChatMessage(
      id: json['id'].toString(),
      text: json['message'] ?? '',
      isUser: json['sender'] == 'user',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson(String appointmentId) {
    return {
      'appointment_id': appointmentId,
      'sender': isUser ? 'user' : 'assistant',
      'message': text,
    };
  }
}


