// class UserModel {
//   final String uid;
//   final String email;
//   final String role; // "student" or "teacher"

//   UserModel({required this.uid, required this.email, required this.role});

//   Map<String, dynamic> toMap() {
//     return {'uid': uid, 'email': email, 'role': role};
//   }
// }
class UserModel {
  final String uid;
  final String email;
  final String role;
  final String? name;        // For Student/Teacher Name
  final String? studentId;   // For Student
  final String? designation; // For Teacher

  UserModel({
    required this.uid, 
    required this.email, 
    required this.role,
    this.name,
    this.studentId,
    this.designation,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'name': name,
      'studentId': studentId,
      'designation': designation,
    };
  }
}