import 'dart:convert';

import 'package:http/http.dart' as http;
import 'base_api_service.dart';
import '../models/appointment.dart';

class AppointmentService extends BaseApiService<Appointment> {
  AppointmentService()
      : super(
    baseUrl: 'http://10.0.2.2:8005/appointments',
    fromJson: (json) => Appointment.fromJson(json),
  );

  Future<void> uploadAudio(String id, String filePath) async {
    final headers = await getHeaders(); // Get auth headers

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/$id/upload-audio'),
    );

    request.files.add(await http.MultipartFile.fromPath('audio_file', filePath));
    request.headers.addAll(headers); // 🔐 Add auth headers here

    final res = await request.send();

    if (res.statusCode != 200) {
      throw Exception('Audio upload failed: ${res.statusCode}');
    }
  }


  Future<List<Appointment>> getMyAppointments() async {
    final headers = await getHeaders(); // provided by BaseApiService
    final res = await http.get(Uri.parse('$baseUrl/my-appointments'), headers: headers);

    if (res.statusCode == 200) {
      final data = json.decode(res.body) as List;
      return data.map((item) => fromJson(item)).toList();
    } else {
      throw Exception('Failed to fetch your appointments: ${res.statusCode}');
    }
  }

}
