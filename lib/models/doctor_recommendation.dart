class DoctorRecommendation {
  final String id;
  final String name;
  final String specialization;
  final String location;
  final String contact;
  final int experience;
  final double rating;
  final String availability;
  final String description;

  DoctorRecommendation({
    required this.id,
    required this.name,
    required this.specialization,
    required this.location,
    required this.contact,
    required this.experience,
    required this.rating,
    required this.availability,
    required this.description,
  });

  factory DoctorRecommendation.fromJson(Map<String, dynamic> json) {
    return DoctorRecommendation(
      id: json['id'],
      name: json['name'],
      specialization: json['specialization'],
      location: json['location'],
      contact: json['contact'],
      experience: json['experience'],
      rating: (json['rating'] as num).toDouble(),
      availability: json['availability'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'specialization': specialization,
    'location': location,
    'contact': contact,
    'experience': experience,
    'rating': rating,
    'availability': availability,
    'description': description,
  };
}
