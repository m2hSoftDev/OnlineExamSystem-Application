// import 'package:dio/dio.dart';
// import 'package:online_exam_app/models/question_model.dart';
// import '../models/exam_model.dart';

// class ExamService {
//   // Use 192.168.1.3 for real devices/web on the same network
//   final String _baseUrl = 'http://192.168.1.9:8080/api/exams';
//   final Dio _dio = Dio();

//   /// Fetches all exams from the Java Backend
//   Future<List<ExamModel>> getAllExams() async {
//     try {
//       final response = await _dio.get(_baseUrl);
//       if (response.statusCode == 200) {
//         List data = response.data;
//         return data.map((json) => ExamModel.fromJson(json)).toList();
//       }
//       throw Exception('Failed to load exams');
//     } catch (e) {
//   if (e is DioException) {
//     // This prints the specific error message from Java
//     print("Java Server Error: ${e.response?.data}"); 
//     print("Status Code: ${e.response?.statusCode}");
//   }
//   print("Connect Error: $e");
//   throw Exception('Error connecting to Java API. Check terminal for details.');
// }
//   }

//   /// Fetches questions for a specific exam
//   Future<List<QuestionModel>> getQuestionsForExam(String examId) async {
//     try {
//       final response = await _dio.get('$_baseUrl/$examId/questions');

//       if (response.statusCode == 200) {
//         List<dynamic> data = response.data;
//         return data.map((json) => QuestionModel.fromJson(json)).toList();
//       } else {
//         throw Exception("Failed to load questions from server");
//       }
//     } on DioException catch (e) {
//       print("Dio Error: ${e.message}");
//       throw Exception("Network error: Java backend unreachable at $_baseUrl");
//     }
//   }

//   /// Sends a new exam to the Java Backend (Teacher Feature)
//   Future<String> createExam(ExamModel exam) async {
//     try {
//       final response = await _dio.post(
//         '$_baseUrl/create',
//         data: exam.toJson(),
//       );
//       return response.data.toString(); 
//     } on DioException catch (e) {
//       print("Error detail: ${e.response?.data}");
//       throw Exception('Java Backend Error: ${e.message}');
//     }
//   }
// } // <--- Only one closing brace at the very end

import 'package:dio/dio.dart';
import 'package:online_exam_app/models/question_model.dart';
import '../models/exam_model.dart';

class ExamService {
  // Use 10.0.2.2 for Android Emulator, or your IP for real devices
  final String _baseUrl = 'http://192.168.1.8:8080/api/exams';
  final Dio _dio = Dio();

  /// Fetches all exams from the Java Backend
  Future<List<ExamModel>> getAllExams() async {
    try {
      final response = await _dio.get(_baseUrl);
      if (response.statusCode == 200) {
        // Dio automatically parses JSON into a List/Map
        List data = response.data;
        return data.map((json) => ExamModel.fromJson(json)).toList();
      }
      throw Exception('Failed to load exams');
    } catch (e) {
      if (e is DioException) {
        print("Java Server Error: ${e.response?.data}"); 
        print("Status Code: ${e.response?.statusCode}");
      }
      print("Connect Error: $e");
      throw Exception('Error connecting to Java API. Check terminal.');
    }
  }

  /// Fetches questions for a specific exam
  Future<List<QuestionModel>> getQuestionsForExam(String examId) async {
    try {
      final response = await _dio.get('$_baseUrl/$examId/questions');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((json) => QuestionModel.fromJson(json)).toList();
      } 
      throw Exception("Failed to load questions");
    } on DioException catch (e) {
      print("Dio Error: ${e.message}");
      throw Exception("Network error: Java backend unreachable");
    }
  }

  /// Sends a new exam to the Java Backend (Teacher Feature)
  Future<String> createExam(ExamModel exam) async {
    try {
      // We use exam.toJson() which now includes durationMinutes and expiryDate
      final response = await _dio.post(
        '$_baseUrl/create',
        data: exam.toJson(), 
      );
      return response.data.toString(); 
    } on DioException catch (e) {
      // If Java validation fails (e.g., 400 Bad Request), this helps debug
      print("Java Validation Error: ${e.response?.data}");
      throw Exception('Java Backend Error: ${e.message}');
    }
  }
}