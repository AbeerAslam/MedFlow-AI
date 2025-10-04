import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_api_service.dart'; // 👈 for BaseApiService
import '../models/appointment_chat_message.dart';
import '../models/patient_info.dart';
import '../models/time_slot.dart';
import '../models/doctor_recommendation.dart';

class AppointmentChatService extends BaseApiService<void> {
  AppointmentChatService()
      : super(
    baseUrl: 'http://10.0.2.2:8005/api',
    fromJson: (_) => null,
  );

  Future<Map<String, dynamic>> sendMessage(String message,
      List<AppointmentChatMessage> history,) async {
    final headers = await getHeaders();
    final conversationHistory = history.map((e) =>
    {
      'role': e.isUser ? 'user' : 'assistant',
      'content': e.text,
      'isUser': e.isUser,
    }).toList();

    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: headers,
      body: jsonEncode({
        'message': message,
        'conversationHistory': conversationHistory,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to get AI response');
    }

    final data = json.decode(response.body);

    return {
      'message': data['message'],
      'conversationHistory': data['conversationHistory'],
      'patientInfo': data['appointmentInfo'] != null
          ? PatientInfo.fromJson(data['appointmentInfo'])
          : null,
      'doctorRecommendations': (data['doctorRecommendations'] as List)
          .map((e) => DoctorRecommendation.fromJson(e))
          .toList(),
      'hasEnoughInfo': data['hasEnoughInfo'],
      'isConfirming': data['isConfirming'],
    };
  }

  Future<void> clearSession() async {
    final headers = await getHeaders();
    final res = await http.post(
        Uri.parse('$baseUrl/clear-session'), headers: headers);

    if (res.statusCode != 200) {
      throw Exception('Failed to clear session');
    }
  }

  Future<List<TimeSlot>> getAvailability(String doctorId) async {
    final headers = await getHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/doctors/$doctorId/availability'),
      headers: headers,
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to get availability');
    }

    final data = json.decode(res.body) as List;
    return data.map((e) => TimeSlot.fromJson(e)).toList();
  }

  Future<void> bookAppointment({
    required String patientId,
    required String doctorId,
    required String date,
    required String time,
    String condition = "General consultation",
  }) async {
    final headers = await getHeaders();

    final response = await http.post(
      Uri.parse('$baseUrl/book-appointment-from-chat'),
      headers: headers,
      body: jsonEncode({
        'patientId': patientId,
        'doctorId': doctorId,
        'date': date,
        'time': time,
        'condition': condition,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Appointment booking failed');
    }
  }
}