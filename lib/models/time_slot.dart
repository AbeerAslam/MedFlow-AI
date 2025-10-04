class TimeSlot {
  final String id;
  final String doctorId;
  final String doctorName;
  final String date;
  final String startTime;
  final String endTime;
  final String status;

  TimeSlot({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      id: json['id'] ?? json['_id'],
      doctorId: json['doctorId'],           // MUST be present
      doctorName: json['doctorName'],
      date: json['date'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() => {
    "doctorId": doctorId,
    "doctorName": doctorName,
    "date": date,
    "startTime": startTime,
    "endTime": endTime,
    "status": status,
  };
}
