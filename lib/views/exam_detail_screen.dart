import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import '../models/exam_model.dart';
import '../models/question_model.dart';
import '../service/exam_api_service.dart';

class ExamDetailScreen extends StatefulWidget {
  final ExamModel exam;
  const ExamDetailScreen({super.key, required this.exam});

  @override
  State<ExamDetailScreen> createState() => _ExamDetailScreenState();
}

class _ExamDetailScreenState extends State<ExamDetailScreen> {
  final ExamService _apiService = ExamService();
  late Timer _timer;
  
  // FIXED: Use int properly
  int _remainingSeconds = 0; 
  bool _isSubmitted = false;

  List<QuestionModel> _questions = [];
  Map<String, int> _userAnswers = {};

  @override
  void initState() {
    super.initState();
    // FIXED: Convert to int safely
    _remainingSeconds = int.tryParse(widget.exam.durationMinutes) != null
    ? int.parse(widget.exam.durationMinutes) * 60
    : 60 * 60; // fallback to 1 hour if parsing fails

    _startCountdown();
    _fetchQuestions(); 

    WidgetsBinding.instance.addPostFrameCallback((_) => _initExamSecurity());
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
      } else {
        _timer.cancel();
        _autoSubmit();
      }
    });
  }

  void _initExamSecurity() async {
    if (kIsWeb) {
      html.window.onBlur.listen((event) {
        if (!_isSubmitted) {
          debugPrint("Cheat Warning: User switched tabs!");
        }
      });
      html.document.onContextMenu.listen((event) => event.preventDefault());
    } else {
      if (Theme.of(context).platform == TargetPlatform.android) {
        try {
          await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
        } catch (e) {
          debugPrint("Security Error: $e");
        }
      }
    }
  }

  Future<void> _fetchQuestions() async {
    try {
      final questions = await _apiService.getQuestionsForExam(widget.exam.id);
      if (mounted) {
        setState(() => _questions = questions);
      }
    } catch (e) {
      debugPrint("Error loading questions: $e");
    }
  }

Future<void> _autoSubmit() async {
    if (_isSubmitted) return;
    _timer.cancel();
    setState(() => _isSubmitted = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("No user logged in");

      // 1. Fetch student name from 'users' collection
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      
      String studentName = userDoc.data()?['name'] ?? "Anonymous";

      // 2. Calculate Score
      int score = 0;
      for (var q in _questions) {
        if (_userAnswers[q.id] == q.correctAnswerIndex) {
          score++;
        }
      }

      // 3. Save to 'exam_results' for Leaderboard & Directory
      await FirebaseFirestore.instance.collection('exam_results').add({
        'examId': widget.exam.id,
        'examTitle': widget.exam.title,
        'studentId': user.uid,        // For Student Directory
        'studentName': studentName,    // For Leaderboard
        'score': score,
        'totalQuestions': _questions.length,
        'cheatCount': 0,               // You can link this to your onBlur logic
        'submittedAt': FieldValue.serverTimestamp(),
        'disqualified': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Exam submitted! You scored $score/${_questions.length}")),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Submission Error: $e");
      if (mounted) {
        setState(() => _isSubmitted = false); // Re-enable if failed
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error submitting: $e")),
        );
      }
    }
  }

  // Future<void> _autoSubmit() async {
  //   if (_isSubmitted) return;
  //   _timer.cancel();
  //   setState(() => _isSubmitted = true);

  //   try {
  //     // Logic for your Java backend submission here
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("Exam submitted successfully.")),
  //       );
  //       Navigator.pop(context);
  //     }
  //   } catch (e) {
  //     debugPrint("Submission Error: $e");
  //   }
  // }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remaining = seconds % 60;
    return "$minutes:${remaining.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer.cancel();
    _disableSecurity();
    super.dispose();
  }

  void _disableSecurity() async {
    if (!kIsWeb) {
      try {
        await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      } catch (e) {
        debugPrint("Failed to clear security: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, 
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.exam.title.toString()), // FIXED: ensure String
          automaticallyImplyLeading: false,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(
                  _formatTime(_remainingSeconds),
                  style: const TextStyle(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold, 
                    color: Colors.red
                  ),
                ),
              ),
            )
          ],
        ),
        body: _questions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  final q = _questions[index];
                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            "Q${index + 1}: ${q.text.toString()}", // FIXED: ensure String
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...List.generate(q.options.length, (optIndex) {
                          return RadioListTile<int>(
                            title: Text(q.options[optIndex].toString()), // FIXED: ensure String
                            value: optIndex,
                            groupValue: _userAnswers[q.id],
                            onChanged: (val) {
                              setState(() {
                                _userAnswers[q.id] = val!;
                              });
                            },
                          );
                        }),
                      ],
                    ),
                  );
                },
              ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: _isSubmitted ? null : _autoSubmit,
            child: const Text("Finish and Submit"),
          ),
        ),
      ),
    );
  }
}
