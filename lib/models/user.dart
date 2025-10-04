class User {
  final String id;
  final String contact;
  final String role;
  final bool isActive;

  User({
    required this.id,
    required this.contact,
    required this.role,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    contact: json['contact'],
    role: json['role'],
    isActive: json['is_active'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'contact': contact,
    'role': role,
    'is_active': isActive,
  };
}
