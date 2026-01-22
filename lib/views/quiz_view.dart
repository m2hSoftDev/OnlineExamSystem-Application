import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class QuizView extends StatefulWidget {
  final Map<String, dynamic> examData;

  const QuizView({super.key, required this.examData});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  bool _isFinished = false;

  late Timer _timer;
  int _totalTime = 60; 
  int _timeLeft = 60;

  @override
  void initState() {
    super.initState();
    // Safety check: ensure duration is treated as a number
    _totalTime = int.tryParse(widget.examData['duration'].toString()) ?? 60;
    _timeLeft = _totalTime;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        if (mounted) setState(() => _timeLeft--);
      } else {
        _timer.cancel();
        _finishQuiz();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

 Future<void> _saveResults() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  try {
    final List questions = widget.examData['questions'] as List;

    await FirebaseFirestore.instance.collection('results').add({
      'studentEmail': user.email,
      'name': user.displayName?? "Anonymous",
      'studentUid': user.uid,
      'examTitle': widget.examData['title']?.toString() ?? "Exam",
      'score': _score, // Number
      'totalQuestions': questions.length, // Number
      'timestamp': FieldValue.serverTimestamp(),
    });
  } catch (e) {
    debugPrint("Error saving results: $e");
  }
}

  void _finishQuiz() {
    if (_isFinished) return;
    setState(() => _isFinished = true);
    _saveResults();
  }

  void _nextQuestion() {
  final List questions = widget.examData['questions'] as List;
  final currentQuestion = questions[_currentQuestionIndex];

  // Since your DB 'answer' is a number, we ensure it's treated as an int.
  // We use .toInt() or int.parse depending on how Firestore returns it.
  int correctAnswer = 0;
  if (currentQuestion['answer'] is int) {
    correctAnswer = currentQuestion['answer'];
  } else {
    correctAnswer = int.tryParse(currentQuestion['answer'].toString()) ?? 0;
  }

  // Compare the user's selected index (int) with the correct answer (int)
  if (_selectedOptionIndex == correctAnswer) {
    _score++;
  }

  if (_currentQuestionIndex < questions.length - 1) {
    setState(() {
      _currentQuestionIndex++;
      _selectedOptionIndex = null;
    });
  } else {
    _timer.cancel();
    _finishQuiz();
  }
}

  @override
  Widget build(BuildContext context) {
    if (_isFinished) return _buildResultScreen();

    final List questions = widget.examData['questions'] as List? ?? [];
    if (questions.isEmpty) return const Scaffold(body: Center(child: Text("No questions found.")));
    
    final currentQuestion = questions[_currentQuestionIndex];
    double timerProgress = (_totalTime > 0) ? (_timeLeft / _totalTime) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.examData['title']?.toString() ?? "Quiz"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, 
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text("$_timeLeft s", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: timerProgress,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(_timeLeft < 15 ? Colors.red : Colors.green),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Question ${_currentQuestionIndex + 1} of ${questions.length}",
                    style: const TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Text(currentQuestion['question']?.toString() ?? "",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 30),
                  ...List.generate(4, (index) {
                    bool isSelected = _selectedOptionIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: InkWell(
                        onTap: () => setState(() => _selectedOptionIndex = index),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? Colors.blueAccent : Colors.grey[300]!, width: 2),
                            color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.white,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: isSelected ? Colors.blueAccent : Colors.grey[200],
                                child: Text("${index + 1}", style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 12)),
                              ),
                              const SizedBox(width: 15),
                              Expanded(child: Text(currentQuestion['options'][index].toString())),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _selectedOptionIndex == null ? null : _nextQuestion,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                child: Text(_currentQuestionIndex == questions.length - 1 ? "FINISH EXAM" : "NEXT QUESTION"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars, size: 100, color: Colors.amber),
            Text("Score: $_score / ${(widget.examData['questions'] as List).length}",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Go Back")),
          ],
        ),
      ),
    );
  }
}