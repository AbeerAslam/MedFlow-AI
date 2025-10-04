
class Appointment {
  final String id;
  final String patientName;
  final String doctorName;
  final String date;
  final String time;
  final String status;
  final String type;
  final String? notes;
  final String? audioFileId;

  Appointment({
    required this.id,
    required this.patientName,
    required this.doctorName,
    required this.date,
    required this.time,
    required this.status,
    required this.type,
    this.notes,
    this.audioFileId,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? json['_id'],
      patientName: json['patientName'],
      doctorName: json['doctorName'],
      date: json['date'],
      time: json['time'],
      status: json['status'],
      type: json['type'],
      notes: json['notes'],
      audioFileId: json['audio_file_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    "patientName": patientName,
    "doctorName": doctorName,
    "date": date,
    "time": time,
    "status": status,
    "type": type,
    "notes": notes,
  };
}
