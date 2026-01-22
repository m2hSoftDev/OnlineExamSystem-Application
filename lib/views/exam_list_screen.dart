// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';
// import '../models/exam_model.dart';
// import '../models/question_model.dart';
// import '../service/exam_api_service.dart';
// import 'quiz_screen.dart';
// import 'login_screen.dart';
// import 'dart:async';



// class ExamListScreen extends StatefulWidget {
//   const ExamListScreen({super.key});

//   @override
//   State<ExamListScreen> createState() => _ExamListScreenState();
// }

// class _ExamListScreenState extends State<ExamListScreen> {
//   final ExamService _examService = ExamService();
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   List<ExamModel> _allExams = [];
//   List<ExamModel> _filteredExams = [];
//   bool _isLoading = true;
//   final TextEditingController _searchController = TextEditingController();


// Timer? _timer;

// @override
// void initState() {
//   super.initState();
//   _loadExams();
//   // Refresh UI every second to update countdowns
//   _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//     if (mounted) setState(() {});
//   });
//   _searchController.addListener(_filterExams);
// }



 

//   Future<void> _loadExams() async {
//     if (!mounted) return;
//     setState(() => _isLoading = true);
//     try {
//       final exams = await _examService.getAllExams();
//       if (mounted) {
//         setState(() {
//           _allExams = exams;
//           _filteredExams = exams;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   void _filterExams() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredExams = _allExams
//           .where((exam) => exam.title.toLowerCase().contains(query))
//           .toList();
//     });
//   }

//   Future<void> _logout() async {
//     await _auth.signOut();
//     if (mounted) {
//       Navigator.pushAndRemoveUntil(
//         context,
//         MaterialPageRoute(builder: (context) => const LoginScreen()),
//         (route) => false,
//       );
//     }
//   }

//   Future<void> _startExam(ExamModel exam) async {
//     final bool isExpired = exam.expiryDate != null && DateTime.now().isAfter(exam.expiryDate!);
    
//     if (isExpired) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Access Denied: This exam has expired."), backgroundColor: Colors.red),
//       );
//       return;
//     }

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const Center(child: CircularProgressIndicator()),
//     );

//     try {
//       final List<QuestionModel> questions = await _examService.getQuestionsForExam(exam.id);
//       if (mounted) Navigator.pop(context); // Close loader

//       if (questions.isEmpty) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("No questions found for this exam.")),
//           );
//         }
//         return;
//       }

//       if (mounted) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => QuizScreen(exam: exam, questions: questions)),
//         );
//       }
//     } catch (e) {
//       if (mounted) Navigator.pop(context);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FD),
//       appBar: AppBar(
//         title: const Text("Available Exams", style: TextStyle(fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout, color: Colors.redAccent),
//             onPressed: _logout,
//           )
//         ],
//       ),
//       body: Column(
//         children: [
//           _buildSearchBar(),
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _filteredExams.isEmpty 
//                     ? const Center(child: Text("No exams found."))
//                     : RefreshIndicator(
//                         onRefresh: _loadExams,
//                         child: ListView.builder(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           itemCount: _filteredExams.length,
//                           itemBuilder: (context, index) => _buildExamCard(_filteredExams[index]),
//                         ),
//                       ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: TextField(
//         controller: _searchController,
//         decoration: InputDecoration(
//           hintText: "Search exams...",
//           prefixIcon: const Icon(Icons.search),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(vertical: 0),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }

//  Widget _buildExamCard(ExamModel exam) {
//   final DateTime now = DateTime.now();
  
//   // Status Checks
//   final bool hasStarted = exam.startDate == null || now.isAfter(exam.startDate!);
//   final bool isExpired = exam.expiryDate != null && now.isAfter(exam.expiryDate!);
//   final bool canStart = hasStarted && !isExpired;

//   // Countdown Logic
//   String statusText = "";
//   if (isExpired) {
//     statusText = "EXPIRED";
//   } else if (!hasStarted) {
//     final difference = exam.startDate!.difference(now);
//     if (difference.inDays > 0) {
//       statusText = "Starts in ${difference.inDays} days";
//     } else {
//       statusText = "Starts in ${difference.inHours}:${(difference.inMinutes % 60).toString().padLeft(2, '0')}:${(difference.inSeconds % 60).toString().padLeft(2, '0')}";
//     }
//   } else {
//     statusText = "Live Now";
//   }

//   return Card(
//     margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//     child: Padding(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(exam.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 8),
                
//                 // Status Badge
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: canStart ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     statusText,
//                     style: TextStyle(
//                       color: canStart ? Colors.green : Colors.orange,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
                
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     const Icon(Icons.calendar_month, size: 14, color: Colors.grey),
//                     const SizedBox(width: 4),
//                     Text(
//                       exam.startDate != null 
//                         ? DateFormat('dd MMM, HH:mm').format(exam.startDate!) 
//                         : "No Start Date",
//                       style: const TextStyle(fontSize: 12, color: Colors.black54),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
          
//           // ACTION BUTTON
//           ElevatedButton(
//             onPressed: canStart ? () => _startExam(exam) : null,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF8A6ABF),
//               disabledBackgroundColor: Colors.grey.shade300,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//             ),
//             child: Text(
//               !hasStarted ? "UPCOMING" : (isExpired ? "CLOSED" : "START"),
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }


//  @override
// void dispose() {
//   _timer?.cancel(); // Important: Stop the timer when leaving the screen
//   _searchController.dispose();
//   super.dispose();
// }
// }
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import '../models/exam_model.dart';
import '../models/question_model.dart';
import '../service/exam_api_service.dart';
import 'quiz_screen.dart';
import 'login_screen.dart';

class ExamListScreen extends StatefulWidget {
  const ExamListScreen({super.key});

  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  final ExamService _examService = ExamService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<ExamModel> _allExams = [];
  List<ExamModel> _filteredExams = [];
  bool _isLoading = true;
  String? _connectionError; // Track if Java server is unreachable
  
  final TextEditingController _searchController = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadExams();
    // Refresh UI every second for the countdown timers
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() {});
    });
    _searchController.addListener(_filterExams);
  }

  /// FIXED: Now calls the Java API Service
  Future<void> _loadExams() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _connectionError = null;
    });

    try {
      // Fetching from your Java Backend via ExamService
      final exams = await _examService.getAllExams();
      
      if (mounted) {
        setState(() {
          _allExams = exams;
          _filteredExams = exams;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Java API Error: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _connectionError = "Cannot reach Java Server. Check your IP/Connection.";
        });
      }
    }
  }

  void _filterExams() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredExams = _allExams
          .where((exam) => exam.title.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _startExam(ExamModel exam) async {
    final now = DateTime.now();
    final bool isExpired = exam.expiryDate != null && now.isAfter(exam.expiryDate!);
    final bool notStarted = exam.startDate != null && now.isBefore(exam.startDate!);

    if (isExpired) {
      _showError("This exam has already closed.");
      return;
    }
    if (notStarted) {
      _showError("This exam has not started yet.");
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.indigo)),
    );

    try {
      final List<QuestionModel> questions = await _examService.getQuestionsForExam(exam.id);
      if (mounted) Navigator.pop(context);

      if (questions.isEmpty) {
        _showError("No questions found for this exam.");
        return;
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => QuizScreen(exam: exam, questions: questions)),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError("Failed to load questions from server.");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        title: const Text("Student Portal", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          _buildHeaderSection(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.indigo))
                : _connectionError != null
                    ? _buildErrorState(_connectionError!)
                    : _filteredExams.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _loadExams,
                            color: Colors.indigo,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              itemCount: _filteredExams.length,
                              itemBuilder: (context, index) => _buildExamCard(_filteredExams[index]),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      decoration: BoxDecoration(
        color: Colors.indigo.shade800,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Search your exams...",
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildExamCard(ExamModel exam) {
    final DateTime now = DateTime.now();
    final bool hasStarted = exam.startDate == null || now.isAfter(exam.startDate!);
    final bool isExpired = exam.expiryDate != null && now.isAfter(exam.expiryDate!);
    final bool canStart = hasStarted && !isExpired;

    String statusText = "";
    Color statusColor = Colors.orange;

    if (isExpired) {
      statusText = "CLOSED";
      statusColor = Colors.red;
    } else if (!hasStarted) {
      final diff = exam.startDate!.difference(now);
      statusText = "Starts in: ${diff.inHours}:${(diff.inMinutes % 60).toString().padLeft(2, '0')}:${(diff.inSeconds % 60).toString().padLeft(2, '0')}";
      statusColor = Colors.blue;
    } else {
      statusText = "LIVE NOW";
      statusColor = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exam.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Deadline: ${exam.expiryDate != null ? DateFormat('dd MMM, HH:mm').format(exam.expiryDate!) : 'N/A'}",
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: canStart ? () => _startExam(exam) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade700,
                disabledBackgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(canStart ? "START" : (isExpired ? "CLOSED" : "LOCKED")),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 50, color: Colors.redAccent),
          const SizedBox(height: 10),
          Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          TextButton(onPressed: _loadExams, child: const Text("Try Again")),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_late_rounded, size: 60, color: Colors.indigo.withOpacity(0.2)),
          const SizedBox(height: 10),
          const Text("No exams found in Java database.", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}