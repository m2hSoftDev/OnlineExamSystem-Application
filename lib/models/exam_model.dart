// class ExamModel {
//   final String id;
//   final String title;
//   final String description;
//   final String durationMinutes;
//   final DateTime? expiryDate;
//   final DateTime? startDate; // Added for your timer logic

//   ExamModel({
//     required this.id,
//     required this.title,
//     required this.description,
//     required this.durationMinutes,
//     this.expiryDate,
//     this.startDate,
//   });

//   // This is the method you are missing
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'description': description,
//       'durationMinutes': durationMinutes,
//       // Convert DateTime to ISO8601 Strings so Java can parse them
//       'expiryDate': expiryDate?.toIso8601String(),
//       'startDate': startDate?.toIso8601String(),
//     };
//   }

//   factory ExamModel.fromJson(Map<String, dynamic> json) {
//     return ExamModel(
//       id: json['id']?.toString() ?? '',
//       title: json['title']?.toString() ?? 'No Title',
//       durationMinutes: json['durationMinutes']?.toString() ?? "0",
//       description: json['description']?.toString() ?? '',
//       expiryDate: json['expiryDate'] != null 
//           ? DateTime.tryParse(json['expiryDate'].toString()) 
//           : null,
//       startDate: json['startDate'] != null 
//           ? DateTime.tryParse(json['startDate'].toString()) 
//           : null,
//     );
//   }
// }

class ExamModel {
  final String id;
  final String title;
  final String description;
  final String durationMinutes;
  final DateTime? expiryDate;
  final DateTime? startDate;
  final String? creatorEmail; // Link to the teacher who created it
  final List<dynamic>? questions; // Store questions directly in the model

  ExamModel({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    this.expiryDate,
    this.startDate,
    this.creatorEmail,
    this.questions,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'durationMinutes': durationMinutes,
      'expiryDate': expiryDate?.toIso8601String(),
      'startDate': startDate?.toIso8601String(),
      'creatorEmail': creatorEmail,
      'questions': questions,
    };
  }

  // Update this factory in your ExamModel.dart
  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      // Java APIs usually return 'id' as an integer or string inside the JSON
      id: json['id']?.toString() ?? '', 
      title: json['title']?.toString() ?? 'No Title',
      description: json['description']?.toString() ?? '',
      durationMinutes: json['durationMinutes']?.toString() ?? "0",
      creatorEmail: json['creatorEmail']?.toString(),
      questions: json['questions'] as List<dynamic>?,
      expiryDate: json['expiryDate'] != null 
          ? DateTime.tryParse(json['expiryDate'].toString()) 
          : null,
      startDate: json['startDate'] != null 
          ? DateTime.tryParse(json['startDate'].toString()) 
          : null,
    );
  }
}