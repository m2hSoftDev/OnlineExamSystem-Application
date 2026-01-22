// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';
// // ignore: avoid_web_libraries_in_flutter
// import 'dart:html' as html; 
// import 'package:online_exam_app/service/exam_api_service.dart';
// import 'package:online_exam_app/views/exam_detail_screen.dart';
// import '../models/exam_model.dart';

// // IMPORTANT: We use Theme.of(context).platform instead of Platform.isAndroid 
// // because 'Platform' from dart:io crashes on the Web.

// class ExamListScreen extends StatefulWidget {
//   const ExamListScreen({super.key});

//   @override
//   State<ExamListScreen> createState() => _ExamListScreenState();
// }

// class _ExamListScreenState extends State<ExamListScreen> {
//   final ExamService _examService = ExamService();
//   late Future<List<ExamModel>> _examFuture;

//   @override
//   void initState() {
//     super.initState();
//     // We delay the security check slightly to ensure the context is ready
//     WidgetsBinding.instance.addPostFrameCallback((_) => _initSecurity());
//     _examFuture = _examService.getAllExams();
//   }

//   @override
//   void dispose() {
//     _disableSecurity(); 
//     super.dispose();
//   }

//   Future<void> _initSecurity() async {
//     if (kIsWeb) {
//       _initWebSecurity();
//       return;
//     }

//     // Safer platform check that won't crash the Web Server
//     final isAndroid = Theme.of(context).platform == TargetPlatform.android;
    
//     if (isAndroid) {
//       try {
//         await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
//       } catch (e) {
//         print("Android Security Error: $e");
//       }
//     }
//   }

//   void _initWebSecurity() {
//     // Only works on Web
//     html.window.onBlur.listen((event) {
//       print("ALERT: Student left the exam tab!");
//     });

//     html.document.onContextMenu.listen((event) => event.preventDefault());
//   }

//   Future<void> _disableSecurity() async {
//     if (kIsWeb) return; 
    
//     try {
//       // Re-check platform safely
//       if (Theme.of(context).platform == TargetPlatform.android) {
//         await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
//       }
//     } catch (e) {
//       print("Failed to clear security flags: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Upcoming Exams")),
//       body: FutureBuilder<List<ExamModel>>(
//         future: _examFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error_outline, color: Colors.red, size: 60),
//                   const SizedBox(height: 16),
//                   Text("Connection Error: ${snapshot.error}"),
//                   ElevatedButton(
//                     onPressed: () => setState(() { _examFuture = _examService.getAllExams(); }),
//                     child: const Text("Retry"),
//                   )
//                 ],
//               ),
//             );
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(child: Text("No exams available."));
//           }

//           final exams = snapshot.data!;
//           return RefreshIndicator(
//             onRefresh: () async {
//               setState(() { _examFuture = _examService.getAllExams(); });
//             },
//             child: ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: exams.length,
//               itemBuilder: (context, index) {
//                 final exam = exams[index];
//                 return Card(
//                   elevation: 4,
//                   margin: const EdgeInsets.only(bottom: 16),
//                   child: ListTile(
//                     contentPadding: const EdgeInsets.all(16),
//                     title: Text(exam.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//                     subtitle: Text("${exam.description}\nDuration: ${exam.durationMinutes} mins"),
//                     trailing: ElevatedButton(
//                       onPressed: () => _startExam(exam),
//                       child: const Text("START"),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }

//   void _startExam(ExamModel exam) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => ExamDetailScreen(exam: exam)),
//     );
//   }
// }