class PatientInfo {
  final String id;
  final String name;
  final String contact;
  final String gender;
  final String dob;
  final String symptoms;
  final String location;
  final String medicalHistory;
  final String? notes;
  int get age {
    try {
      print('Parsing DOB: "$dob"');
      final date = DateTime.parse(dob);
      return _calculateAge(date);
    } catch (e) {
      print('DOB parse error: $e');
      return 0;
    }
  }


  // int get age => _calculateAge(DateTime.parse(dob));

  PatientInfo({
    required this.id,
    required this.name,
    required this.contact,
    required this.gender,
    required this.dob,
    required this.symptoms,
    required this.location,
    required this.medicalHistory,
    this.notes,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      id:json['id']??'',
      name: json['name'] ?? '',
      contact: json['contact'] ?? '',
      gender: json['gender'] ?? '',
      dob: json['date_of_birth'] ?? '',
      symptoms: json['symptoms'] ?? '',
      location: json['location'] ?? '',
      medicalHistory: json['medicalHistory'] ?? '',
      notes: json['notes'], // allow null here
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id':id,
      'name': name,
      'contact': contact,
      'gender': gender,
      'date_of_birth': dob,
      'symptoms': symptoms,
      'location': location,
      'medicalHistory': medicalHistory,
      if (notes != null) 'notes': notes,
    };
  }

  static int _calculateAge(DateTime dob) {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }
}
