class Doctor {
  final String id;
  final String name;
  final String specialization;
  final String location;
  final String contact;
  final int experience;
  final double rating;
  final String description;
  final String availability;

  Doctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.location,
    required this.contact,
    required this.experience,
    required this.rating,
    required this.description,
    required this.availability,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] ?? json['_id'],
      name: json['name'],
      specialization: json['specialization'],
      location: json['location'],
      contact: json['contact'],
      experience: json['experience'] ?? 0,
      rating: (json['rating'] as num).toDouble(),
      description: json['description'] ?? '',
      availability: json['availability'] ?? 'Available',
    );
  }

  Map<String, dynamic> toJson() => {
    "name": name,
    "specialization": specialization,
    "location": location,
    "contact": contact,
    "experience": experience,
    "rating": rating,
    "description": description,
    "availability": availability,
  };
}
