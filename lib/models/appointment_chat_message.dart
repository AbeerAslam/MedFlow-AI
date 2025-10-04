import 'doctor_recommendation.dart';

class AppointmentChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<DoctorRecommendation>? doctorRecommendations;

  AppointmentChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.doctorRecommendations,
  });

  factory AppointmentChatMessage.fromJson(Map<String, dynamic> json) {
    return AppointmentChatMessage(
      text: json['text'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp']),
      doctorRecommendations: json['doctorRecommendations'] != null
          ? (json['doctorRecommendations'] as List)
          .map((e) => DoctorRecommendation.fromJson(e))
          .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
    'doctorRecommendations': doctorRecommendations?.map((e) => e.toJson()).toList(),
  };
}
