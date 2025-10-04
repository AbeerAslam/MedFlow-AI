// lib/services/chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rag_chat_message.dart';
import 'base_api_service.dart';


class RagChatService extends BaseApiService<RagChatMessage> {
  RagChatService()
      : super(
    baseUrl: 'http://10.0.2.2:8005',
    fromJson: (json) => RagChatMessage.fromJson(json),
  );


  Future<List<RagChatMessage>> fetchMessages(String appointmentId) async {
    final res = await http.get(Uri.parse('$baseUrl/chat-messages/appointment/$appointmentId'));
    if (res.statusCode != 200) throw Exception('Failed to fetch messages');
    final data = json.decode(res.body) as List;
    final seen = <String>{};
    return data.map((msg) {
      final text = msg['message'] as String;
      final isUser = msg['sender'] == 'user';
      final key = '$isUser-$text';
      if (seen.contains(key)) return null;
      seen.add(key);
      return RagChatMessage(
        id: msg['id'].toString(),
        text: text,
        isUser: isUser,
        timestamp: DateTime.parse(msg['timestamp']),
      );
    }).whereType<RagChatMessage>().toList();
  }

  Future<void> saveMessage(String appointmentId, RagChatMessage msg) async {
    final res = await http.post(
      Uri.parse('$baseUrl/chat-messages/'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'appointment_id': appointmentId,
        'sender': msg.isUser ? 'user' : 'assistant',
        'message': msg.text,
      }),
    );
    if (res.statusCode != 201 && res.statusCode != 200) {
      print('⚠️ Failed to save message, status=${res.statusCode}');
    }
  }

  Future<String> chatWithAI({
    required String appointmentId,
    required List<RagChatMessage> history,
    required String userMsg,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/chatV?appointment_id=$appointmentId'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'message': userMsg,
        'conversationHistory': history.map((m) => {
          'role': m.isUser ? 'user' : 'assistant',
          'content': m.text,
          'isUser': m.isUser,
        }).toList(),
      }),
    );
    if (res.statusCode != 200) {
      throw Exception('AI chat failed: ${res.statusCode}, ${res.body}');
    }
    final decoded = json.decode(res.body);
    return decoded['message'] as String;
  }

  Future<List<String>> fetchSummary(String appointmentId) async {
    final res = await http.get(Uri.parse('$baseUrl/appointments/$appointmentId/summary'));
    if (res.statusCode != 200) return [];
    final decoded = json.decode(res.body);
    return (decoded['summary'] as String? ?? '').split('\n');
  }
}
