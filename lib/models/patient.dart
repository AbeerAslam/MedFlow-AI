// class Patient {
//   final String id;
//   final String name;
//   final int age;
//   final String gender;
//   final String contact;
//   final String condition;
//   final String status;
//
//   Patient({
//     required this.id,
//     required this.name,
//     required this.age,
//     required this.gender,
//     required this.contact,
//     required this.condition,
//     required this.status,
//   });
//
//   factory Patient.fromJson(Map<String, dynamic> json) {
//     return Patient(
//       id: json['id'] ?? json['_id'],
//       name: json['name'],
//       age: json['age'],
//       gender: json['gender'],
//       contact: json['contact'],
//       condition: json['condition'],
//       status: json['status'],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     "name": name,
//     "age": age,
//     "gender": gender,
//     "contact": contact,
//     "condition": condition,
//     "status": status,
//   };
// }
