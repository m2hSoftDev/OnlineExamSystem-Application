import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardScreen extends StatelessWidget {
  final String examId;
  final bool isTeacher;

  const LeaderboardScreen({
    super.key, 
    required this.examId, 
    this.isTeacher = false
  });

  @override
  Widget build(BuildContext context) {
    String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(isTeacher ? "Class Results" : "Leaderboard"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('exam_results')
            .where('examId', isEqualTo: examId)
            .orderBy('score', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _buildErrorUI(snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final results = snapshot.data!.docs;

          if (results.isEmpty) {
            return const Center(child: Text("No scores found for this Exam."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final data = results[index].data() as Map<String, dynamic>;

              // 1. SAFE DATA EXTRACTION (Matches your provided field list)
              final String studentId = data['studentId'] ?? "";
              final String name = data['studentName'] ?? "Anonymous";
              
              // Use .toInt() on num to prevent the "double is not a subtype of int" error
              final int score = (data['score'] as num? ?? 0).toInt();
              final int total = (data['rawScore'] as num? ?? 0).toInt(); // Using rawScore for total
              
              final bool disqualified = data['disqualified'] ?? false;
              final bool isMe = studentId == currentUserId;

              // 2. CALCULATE PERCENTAGE
              final double percentage = total > 0 ? (score / total) * 100 : 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                    color: isMe ? Colors.deepPurple : Colors.transparent, 
                    width: 2
                  ),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: index < 3 ? Colors.amber : Colors.grey.shade300,
                    child: Text("${index + 1}", style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(
                    name,
                    style: TextStyle(fontWeight: isMe ? FontWeight.bold : FontWeight.normal),
                  ),
                  // Updated to show score out of rawScore
                  subtitle: Text("Score: $score / $total (${percentage.toStringAsFixed(1)}%)"),
                  trailing: Icon(
                    disqualified ? Icons.block : (index < 3 ? Icons.emoji_events : Icons.check_circle_outline),
                    color: disqualified ? Colors.red : (index < 3 ? Colors.amber : Colors.green),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorUI(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 50),
            const SizedBox(height: 16),
            const Text("Index Building...", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            const Text(
              "Firestore is preparing the query index. Please wait 3-5 minutes.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(error, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}