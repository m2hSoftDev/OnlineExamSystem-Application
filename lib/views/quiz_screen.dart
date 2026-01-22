// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';
// import 'package:screen_protector/screen_protector.dart';
// import '../models/exam_model.dart';
// import '../models/question_model.dart';

// class QuizScreen extends StatefulWidget {
//   final ExamModel exam;
//   final List<QuestionModel> questions;

//   const QuizScreen({super.key, required this.exam, required this.questions});

//   @override
//   State<QuizScreen> createState() => _QuizScreenState();
// }

// class _QuizScreenState extends State<QuizScreen> with WidgetsBindingObserver {
//   int _currentIndex = 0;
//   Map<int, int> _selectedAnswers = {};

//   // Timer & Loading
//   late Timer _timer;
//   int _remainingSeconds = 0;
//   bool _isLoading = true;

//   // Anti-Cheat & Security Logic
//   int _cheatCount = 0;
//   double _penaltyPercentage = 0.0;
//   DateTime? _leaveTimestamp;
//   bool _isDisqualified = false;
//   List<Map<String, dynamic>> _cheatLog = [];

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);

//     _enableSecurity();
//     _loadProgress(); // Restores UI state and variables
//   }

//   @override
//   void dispose() {
//     _disableSecurity();
//     WidgetsBinding.instance.removeObserver(this);
//     _timer.cancel();
//     super.dispose();
//   }

//   // --- PERSISTENCE & FIREBASE ---

//   Future<void> _loadProgress() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String key = 'quiz_progress_${widget.exam.id}';
//     final String? savedData = prefs.getString(key);

//     if (savedData != null) {
//       final data = jsonDecode(savedData);
//       setState(() {
//         _selectedAnswers = (data['answers'] as Map).map(
//           (k, v) => MapEntry(int.parse(k), v as int),
//         );
//         _penaltyPercentage = data['penalty'] ?? 0.0;
//         _cheatCount = data['cheats'] ?? 0;
//         _remainingSeconds =
//             data['time'] ?? (int.parse(widget.exam.durationMinutes) * 60);
//         _currentIndex = data['index'] ?? 0;
//         _cheatLog = List<Map<String, dynamic>>.from(data['audit_log'] ?? []);
//       });
//     } else {
//       _remainingSeconds =
//           (int.tryParse(widget.exam.durationMinutes) ?? 10) * 60;
//     }
//     setState(() => _isLoading = false);
//     _startTimer();
//   }

//   Future<void> _saveProgress() async {
//     final prefs = await SharedPreferences.getInstance();
//     final data = {
//       'answers': _selectedAnswers.map((k, v) => MapEntry(k.toString(), v)),
//       'penalty': _penaltyPercentage,
//       'cheats': _cheatCount,
//       'time': _remainingSeconds,
//       'index': _currentIndex,
//       'audit_log': _cheatLog,
//     };
//     await prefs.setString('quiz_progress_${widget.exam.id}', jsonEncode(data));
//   }

//   // --- SECURITY FEATURES ---
//   Future<void> _enableSecurity() async {
//     try {
//       await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
//       await ScreenProtector.preventScreenshotOn();
//     } catch (e) {
//       debugPrint("Security activation failed: $e");
//     }
//   }

//   Future<void> _disableSecurity() async {
//     try {
//       await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
//       await ScreenProtector.preventScreenshotOff();
//     } catch (e) {
//       debugPrint("Security deactivation failed: $e");
//     }
//   }

//   // --- ANTI-CHEAT DETECTION ---
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (_isDisqualified) return;

//     if (state == AppLifecycleState.paused ||
//         state == AppLifecycleState.inactive) {
//       if (_leaveTimestamp == null) _leaveTimestamp = DateTime.now();
//     } else if (state == AppLifecycleState.resumed) {
//       if (_leaveTimestamp != null) {
//         final awayDuration = DateTime.now()
//             .difference(_leaveTimestamp!)
//             .inSeconds;
//         if (awayDuration >= 5) _processPenaltyLogic(awayDuration);
//         _leaveTimestamp = null;
//       }
//     }
//   }

//   void _processPenaltyLogic(int seconds) {
//     double sessionPenalty = 0.0;
//     if (seconds >= 5 && seconds < 10)
//       sessionPenalty = 0.02;
//     else if (seconds >= 10 && seconds < 30)
//       sessionPenalty = 0.04;
//     else if (seconds >= 30 && seconds < 60)
//       sessionPenalty = 0.05;
//     else if (seconds >= 60) {
//       int extraBlocks = (seconds - 60) ~/ 120;
//       sessionPenalty = 0.05 + (extraBlocks * 0.01);
//     }

//     setState(() {
//       _cheatCount++;
//       _penaltyPercentage = (_penaltyPercentage + sessionPenalty).clamp(
//         0.0,
//         0.20,
//       );
//       _cheatLog.add({
//         'at': DateTime.now().toIso8601String(),
//         'secondsAway': seconds,
//         'penaltyApplied': sessionPenalty,
//       });
//     });

//     _saveProgress();

//     if (_cheatCount >= 3) {
//       _forceSubmitDisqualified();
//     } else {
//       _showCheatPopup(seconds, sessionPenalty);
//     }
//   }

//   void _showCheatPopup(int secondsAway, double sessionPenalty) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Row(
//           children: [
//             Icon(Icons.warning_rounded, color: Colors.red),
//             SizedBox(width: 10),
//             Text("Security Alert"),
//           ],
//         ),
//         content: Text(
//           "You were away for $secondsAway seconds.\n\n"
//           "Penalty: ${(sessionPenalty * 100).toInt()}%\n"
//           "Attempts: $_cheatCount / 3\n\n"
//           "Note: If you reach 3 attempts, you will be disqualified.",
//         ),
//         actions: [
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               "RESUME EXAM",
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _forceSubmitDisqualified() {
//     _isDisqualified = true;
//     _timer.cancel();
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: const Text(
//           "EXAM TERMINATED",
//           style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//         ),
//         content: const Text(
//           "You have exceeded 3 cheating attempts. Your exam has been automatically submitted with current penalties.",
//         ),
//         actions: [
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _handleSubmit();
//             },
//             child: const Text("VIEW RESULTS"),
//           ),
//         ],
//       ),
//     );
//   }

//   // --- CORE LOGIC ---
//   void _startTimer() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_remainingSeconds > 0) {
//         if (mounted) setState(() => _remainingSeconds--);
//         if (_remainingSeconds % 10 == 0) _saveProgress(); // Save background
//       } else {
//         _handleSubmit();
//       }
//     });
//   }

//   Future<void> _handleSubmit() async {
//     _timer.cancel();
//     int rawScore = 0;

//     for (int i = 0; i < widget.questions.length; i++) {
//       if (_selectedAnswers[i] == widget.questions[i].correctAnswerIndex) {
//         rawScore++;
//       }
//     }

//     double deduction = rawScore * _penaltyPercentage;
//     double score = rawScore - deduction;

//     // SYNC TO FIREBASE
//     String uid = FirebaseAuth.instance.currentUser?.uid ?? "Guest";
//     await FirebaseFirestore.instance.collection('exam_results').add({
//       'examId': widget.exam.id,
//       'studentId': uid,
//       'score': double.parse(score.toStringAsFixed(2)),
//       'rawScore': rawScore,
//       'cheatCount': _cheatCount,
//       'auditLog': _cheatLog,
//       'disqualified': _isDisqualified,
//       'timestamp': FieldValue.serverTimestamp(),
//     });

//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('quiz_progress_${widget.exam.id}');

//     if (mounted) _showResultDialog(score, rawScore);
//   }

//   // --- UI BUILDING (YOUR ORIGINAL POLISHED UI) ---
//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading)
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));

//     final currentQuestion = widget.questions[_currentIndex];
//     bool isLastQuestion = _currentIndex == widget.questions.length - 1;

//     return PopScope(
//       canPop: false,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8F9FD),
//         appBar: _buildAppBar(),
//         body: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildProgressBar(),
//               const SizedBox(height: 24),
//               _buildQuestionHeader(),
//               const SizedBox(height: 12),
//               Text(
//                 currentQuestion.text,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   height: 1.4,
//                 ),
//               ),
//               const SizedBox(height: 30),
//               _buildOptionsList(currentQuestion),
//               _buildNavigationButtons(isLastQuestion),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       title: Text(
//         widget.exam.title,
//         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//       ),
//       automaticallyImplyLeading: false,
//       backgroundColor: Colors.white,
//       foregroundColor: Colors.black,
//       elevation: 0.5,
//       actions: [
//         Center(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             margin: const EdgeInsets.only(right: 16),
//             decoration: BoxDecoration(
//               color: _remainingSeconds < 60
//                   ? Colors.red.shade50
//                   : Colors.blue.shade50,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               _formatTime(_remainingSeconds),
//               style: TextStyle(
//                 color: _remainingSeconds < 60 ? Colors.red : Colors.blue,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildProgressBar() {
//     return LinearProgressIndicator(
//       value: (_currentIndex + 1) / widget.questions.length,
//       minHeight: 8,
//       borderRadius: BorderRadius.circular(10),
//       backgroundColor: Colors.grey.shade200,
//       color: const Color(0xFF8A6ABF),
//     );
//   }

//   Widget _buildQuestionHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           "QUESTION ${_currentIndex + 1} OF ${widget.questions.length}",
//           style: const TextStyle(
//             color: Colors.blueGrey,
//             fontWeight: FontWeight.bold,
//             fontSize: 12,
//           ),
//         ),
//         if (_penaltyPercentage > 0)
//           Text(
//             "Strike: $_cheatCount | Penalty: ${(_penaltyPercentage * 100).toInt()}%",
//             style: const TextStyle(
//               color: Colors.red,
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildOptionsList(QuestionModel currentQuestion) {
//     return Expanded(
//       child: ListView.builder(
//         itemCount: currentQuestion.options.length,
//         itemBuilder: (context, index) {
//           bool isSelected = _selectedAnswers[_currentIndex] == index;
//           return Padding(
//             padding: const EdgeInsets.only(bottom: 14),
//             child: InkWell(
//               onTap: () {
//                 setState(() => _selectedAnswers[_currentIndex] = index);
//                 _saveProgress();
//               },
//               borderRadius: BorderRadius.circular(15),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.all(18),
//                 decoration: BoxDecoration(
//                   color: isSelected
//                       ? const Color(0xFF8A6ABF).withOpacity(0.08)
//                       : Colors.white,
//                   borderRadius: BorderRadius.circular(15),
//                   border: Border.all(
//                     color: isSelected
//                         ? const Color(0xFF8A6ABF)
//                         : Colors.grey.shade300,
//                     width: isSelected ? 2.5 : 1,
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     CircleAvatar(
//                       radius: 12,
//                       backgroundColor: isSelected
//                           ? const Color(0xFF8A6ABF)
//                           : Colors.grey.shade200,
//                       child: Text(
//                         String.fromCharCode(65 + index),
//                         style: TextStyle(
//                           color: isSelected ? Colors.white : Colors.grey,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 15),
//                     Expanded(
//                       child: Text(
//                         currentQuestion.options[index],
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildNavigationButtons(bool isLastQuestion) {
//     return Row(
//       children: [
//         if (_currentIndex > 0)
//           IconButton(
//             onPressed: () => setState(() => _currentIndex--),
//             icon: const Icon(Icons.arrow_back_ios_new),
//           ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: ElevatedButton(
//             onPressed: isLastQuestion
//                 ? _handleSubmit
//                 : () {
//                     setState(() => _currentIndex++);
//                     _saveProgress();
//                   },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: isLastQuestion
//                   ? Colors.green
//                   : const Color(0xFF8A6ABF),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(vertical: 18),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//             ),
//             child: Text(isLastQuestion ? "SUBMIT FINAL EXAM" : "NEXT QUESTION"),
//           ),
//         ),
//       ],
//     );
//   }

//   void _showResultDialog(double finalScore, int rawScore) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.stars, color: Colors.amber, size: 80),
//             const Text(
//               "Quiz Completed!",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const Divider(height: 30),
//             _resultRow("Total Correct", "$rawScore"),
//             _resultRow(
//               "Deductions",
//               "-${(_penaltyPercentage * 100).toInt()}%",
//               isRed: true,
//             ),
//             const Divider(),
//             _resultRow(
//               "Final Grade",
//               finalScore.toStringAsFixed(1),
//               isBold: true,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: const Text(
//               "BACK TO HOME",
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _resultRow(
//     String label,
//     String val, {
//     bool isRed = false,
//     bool isBold = false,
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label, style: const TextStyle(color: Colors.grey)),
//         Text(
//           val,
//           style: TextStyle(
//             fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
//             color: isRed ? Colors.red : Colors.black,
//             fontSize: isBold ? 18 : 14,
//           ),
//         ),
//       ],
//     );
//   }

//   String _formatTime(int seconds) {
//     int mins = seconds ~/ 60;
//     int secs = seconds % 60;
//     return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:screen_protector/screen_protector.dart';
import '../models/exam_model.dart';
import '../models/question_model.dart';

class QuizScreen extends StatefulWidget {
  final ExamModel exam;
  final List<QuestionModel> questions;

  const QuizScreen({super.key, required this.exam, required this.questions});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  Map<int, int> _selectedAnswers = {};
  late List<QuestionModel> _shuffledQuestions; // For Randomization

  // Timer & Loading
  late Timer _timer;
  int _remainingSeconds = 0;
  bool _isLoading = true;

  // Anti-Cheat & Security Logic
  int _cheatCount = 0;
  double _penaltyPercentage = 0.0;
  DateTime? _leaveTimestamp;
  bool _isDisqualified = false;
  List<Map<String, dynamic>> _cheatLog = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // RANDOMIZE QUESTIONS: This ensures no two students see the same order
    _shuffledQuestions = List.from(widget.questions)..shuffle();
    
    _enableSecurity();
    _loadProgress();
  }

  @override
  void dispose() {
    _disableSecurity();
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    super.dispose();
  }

  // --- PERSISTENCE & FIREBASE ---

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final String key = 'quiz_progress_${widget.exam.id}';
    final String? savedData = prefs.getString(key);

    if (savedData != null) {
      final data = jsonDecode(savedData);
      setState(() {
        _selectedAnswers = (data['answers'] as Map).map(
          (k, v) => MapEntry(int.parse(k), v as int),
        );
        _penaltyPercentage = data['penalty'] ?? 0.0;
        _cheatCount = data['cheats'] ?? 0;
        _remainingSeconds = data['time'] ?? (int.parse(widget.exam.durationMinutes) * 60);
        _currentIndex = data['index'] ?? 0;
        _cheatLog = List<Map<String, dynamic>>.from(data['audit_log'] ?? []);
      });
    } else {
      _remainingSeconds = (int.tryParse(widget.exam.durationMinutes) ?? 10) * 60;
    }
    setState(() => _isLoading = false);
    _startTimer();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'answers': _selectedAnswers.map((k, v) => MapEntry(k.toString(), v)),
      'penalty': _penaltyPercentage,
      'cheats': _cheatCount,
      'time': _remainingSeconds,
      'index': _currentIndex,
      'audit_log': _cheatLog,
    };
    await prefs.setString('quiz_progress_${widget.exam.id}', jsonEncode(data));
  }

  // --- SECURITY FEATURES ---
  Future<void> _enableSecurity() async {
    try {
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
      await ScreenProtector.preventScreenshotOn();
    } catch (e) { debugPrint("Security error: $e"); }
  }

  Future<void> _disableSecurity() async {
    try {
      await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      await ScreenProtector.preventScreenshotOff();
    } catch (e) { debugPrint("Security error: $e"); }
  }

  // --- ANTI-CHEAT DETECTION (UNTOUCHED LOGIC) ---
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_isDisqualified) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_leaveTimestamp == null) _leaveTimestamp = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_leaveTimestamp != null) {
        final awayDuration = DateTime.now().difference(_leaveTimestamp!).inSeconds;
        if (awayDuration >= 5) _processPenaltyLogic(awayDuration);
        _leaveTimestamp = null;
      }
    }
  }

  void _processPenaltyLogic(int seconds) {
    double sessionPenalty = 0.0;
    if (seconds >= 5 && seconds < 10) sessionPenalty = 0.02;
    else if (seconds >= 10 && seconds < 30) sessionPenalty = 0.04;
    else if (seconds >= 30 && seconds < 60) sessionPenalty = 0.05;
    else if (seconds >= 60) {
      int extraBlocks = (seconds - 60) ~/ 120;
      sessionPenalty = 0.05 + (extraBlocks * 0.01);
    }

    setState(() {
      _cheatCount++;
      _penaltyPercentage = (_penaltyPercentage + sessionPenalty).clamp(0.0, 0.20);
      _cheatLog.add({
        'at': DateTime.now().toIso8601String(),
        'secondsAway': seconds,
        'penaltyApplied': sessionPenalty,
      });
    });

    _saveProgress();
    if (_cheatCount >= 3) _forceSubmitDisqualified();
    else _showCheatPopup(seconds, sessionPenalty);
  }

  void _showCheatPopup(int secondsAway, double sessionPenalty) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.gpp_maybe_rounded, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text("Security Alert"),
          ],
        ),
        content: Text("You were away for $secondsAway seconds.\n\nPenalty: ${(sessionPenalty * 100).toInt()}%\nAttempts: $_cheatCount / 3"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("RESUME EXAM", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _forceSubmitDisqualified() {
    _isDisqualified = true;
    _timer.cancel();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("DISQUALIFIED", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text("Exceeded 3 cheating attempts. Exam auto-submitted."),
        actions: [
          ElevatedButton(onPressed: () { Navigator.pop(context); _handleSubmit(); }, child: const Text("VIEW RESULTS")),
        ],
      ),
    );
  }

  // --- CORE LOGIC ---
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) setState(() => _remainingSeconds--);
        if (_remainingSeconds % 10 == 0) _saveProgress();
      } else {
        _handleSubmit();
      }
    });
  }

  Future<void> _handleSubmit() async {
    _timer.cancel();
    int rawScore = 0;

    // Use shuffled questions to check against chosen answers
    for (int i = 0; i < _shuffledQuestions.length; i++) {
      if (_selectedAnswers[i] == _shuffledQuestions[i].correctAnswerIndex) {
        rawScore++;
      }
    }

    double deduction = rawScore * _penaltyPercentage;
    double score = rawScore - deduction;

    String uid = FirebaseAuth.instance.currentUser?.uid ?? "Guest";
    await FirebaseFirestore.instance.collection('exam_results').add({
      'examId': widget.exam.id,
      'studentId': uid,
      'score': double.parse(score.toStringAsFixed(2)),
      'rawScore': rawScore,
      'totalQuestions': _shuffledQuestions.length,
      'cheatCount': _cheatCount,
      'disqualified': _isDisqualified,
      'timestamp': FieldValue.serverTimestamp(),
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('quiz_progress_${widget.exam.id}');
    if (mounted) _showResultDialog(score, rawScore);
  }

  // --- UI BUILDING (INDIGO THEME) ---
  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.indigo)));

    final currentQuestion = _shuffledQuestions[_currentIndex];
    bool isLastQuestion = _currentIndex == _shuffledQuestions.length - 1;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F5F9),
        appBar: AppBar(
          title: Text(widget.exam.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.indigo.shade800,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 15, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(_formatTime(_remainingSeconds), 
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.yellowAccent)),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Sub-header for Penalties
            if (_penaltyPercentage > 0)
              Container(
                width: double.infinity,
                color: Colors.red.shade600,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Center(
                  child: Text("WARNING: $_cheatCount Strikes | Penalty: ${(_penaltyPercentage * 100).toInt()}%",
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProgressBar(),
                    const SizedBox(height: 30),
                    Text("QUESTION ${_currentIndex + 1} OF ${_shuffledQuestions.length}",
                        style: TextStyle(color: Colors.indigo.shade400, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.2)),
                    const SizedBox(height: 12),
                    Text(currentQuestion.text,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E), height: 1.3)),
                    const SizedBox(height: 30),
                    Expanded(child: _buildOptionsList(currentQuestion)),
                    _buildNavigationButtons(isLastQuestion),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: (_currentIndex + 1) / _shuffledQuestions.length,
        minHeight: 10,
        backgroundColor: Colors.indigo.shade50,
        color: Colors.indigo.shade600,
      ),
    );
  }

  Widget _buildOptionsList(QuestionModel currentQuestion) {
    return ListView.builder(
      itemCount: currentQuestion.options.length,
      itemBuilder: (context, index) {
        bool isSelected = _selectedAnswers[_currentIndex] == index;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            onTap: () {
              setState(() => _selectedAnswers[_currentIndex] = index);
              _saveProgress();
            },
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isSelected ? Colors.indigo.shade700 : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
                border: Border.all(color: isSelected ? Colors.indigo.shade700 : Colors.transparent, width: 2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.2) : Colors.indigo.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(String.fromCharCode(65 + index),
                          style: TextStyle(color: isSelected ? Colors.white : Colors.indigo, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(currentQuestion.options[index],
                        style: TextStyle(fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : Colors.black87)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavigationButtons(bool isLastQuestion) {
    return Row(
      children: [
        if (_currentIndex > 0)
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
            child: IconButton(
              onPressed: () => setState(() => _currentIndex--),
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.indigo),
            ),
          ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isLastQuestion ? _handleSubmit : () { setState(() => _currentIndex++); _saveProgress(); },
            style: ElevatedButton.styleFrom(
              backgroundColor: isLastQuestion ? Colors.orangeAccent.shade700 : Colors.indigo.shade800,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: Text(isLastQuestion ? "COMPLETE EXAM" : "NEXT QUESTION", 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ],
    );
  }

  void _showResultDialog(double finalScore, int rawScore) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
            const SizedBox(height: 15),
            const Text("Submission Successful", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _resultRow("Correct Answers", "$rawScore / ${_shuffledQuestions.length}"),
            _resultRow("Penalties Applied", "${(_penaltyPercentage * 100).toInt()}%", isRed: true),
            const Divider(height: 30),
            _resultRow("Final Score", finalScore.toStringAsFixed(2), isBold: true),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              child: const Text("Return to Dashboard", style: TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String val, {bool isRed = false, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(val, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, 
              color: isRed ? Colors.red : Colors.black, fontSize: isBold ? 20 : 15)),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }
}