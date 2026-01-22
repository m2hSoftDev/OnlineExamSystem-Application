import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentPerformancePage extends StatelessWidget {
  final String studentId;
  final String studentName;

  const StudentPerformancePage({super.key, required this.studentId, required this.studentName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text("$studentName's Scores"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // CRITICAL: Ensure the field name in Firestore 'exam_results' matches 'studentId'
        stream: FirebaseFirestore.instance
            .collection('exam_results')
            .where('studentId', isEqualTo: studentId) 
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          final results = snapshot.data?.docs ?? [];

          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.assignment_late_outlined, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text("No exams taken by $studentName yet."),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final scoreData = results[index].data() as Map<String, dynamic>;
              bool disqualified = scoreData['disqualified'] ?? false;

              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  title: Text(scoreData['examTitle'] ?? "Exam ${index + 1}"),
                  subtitle: Text("Strikes: ${scoreData['cheatCount'] ?? 0}"),
                  trailing: Text(
                    "${scoreData['finalScore']}",
                    style: TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.bold,
                      color: disqualified ? Colors.red : Colors.deepPurple
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}