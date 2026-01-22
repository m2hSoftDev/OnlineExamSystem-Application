// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:online_exam_app/views/leaderboard.dart'; 
// import 'question_manager.dart';

// class ManageExamsPage extends StatelessWidget {
//   const ManageExamsPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FD),
//       appBar: AppBar(
//         title: const Text("Exam Management"),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('exams').snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
//           if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
//           final exams = snapshot.data?.docs ?? [];

//           if (exams.isEmpty) return const Center(child: Text("No exams found."));

//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: exams.length,
//             itemBuilder: (context, index) {
//               final doc = exams[index];
//               final data = doc.data() as Map<String, dynamic>;
//               final String examId = doc.id; // Correctly capturing the ID

//               return Card(
//                 elevation: 0,
//                 margin: const EdgeInsets.only(bottom: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15),
//                   side: BorderSide(color: Colors.grey.shade200),
//                 ),
//                 child: ListTile(
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//                   // Action 1: Manage Questions (Tap the main card)
//                   onTap: () => Navigator.push(context, MaterialPageRoute(
//                     builder: (c) => QuestionManagerScreen(
//                       examId: examId, 
//                       examTitle: data['title'] ?? 'Untitled'
//                     )
//                   )),
//                   leading: const Icon(Icons.description_outlined, color: Colors.deepPurple),
//                   title: Text(
//                     data['title'] ?? "Untitled Exam", 
//                     style: const TextStyle(fontWeight: FontWeight.bold)
//                   ),
//                   subtitle: Text("Duration: ${data['durationMinutes'] ?? '0'} mins"),
//                   // Action 2: View Results (Click the icon on the right)
//                   trailing: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.orange.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: IconButton(
//                       icon: const Icon(Icons.leaderboard_rounded, color: Colors.orange),
//                       tooltip: "View Results",
//                       onPressed: () {
//                         Navigator.push(context, MaterialPageRoute(
//                           builder: (c) => LeaderboardScreen(
//                             examId: examId, // Passing the real ID to fix the '' error
//                             isTeacher: true,
//                           ),
//                         ));
//                       },
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:online_exam_app/views/leaderboard.dart'; 
import 'question_manager.dart';

class ManageExamsPage extends StatelessWidget {
  const ManageExamsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9), // Match your dashboard theme
      appBar: AppBar(
        title: const Text("Exam Management", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('exams').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.indigo));
          }
          
          final exams = snapshot.data?.docs ?? [];

          if (exams.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 70, color: Colors.indigo.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  const Text("No exams found.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            itemCount: exams.length,
            itemBuilder: (context, index) {
              final doc = exams[index];
              final data = doc.data() as Map<String, dynamic>;
              final String examId = doc.id;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (c) => QuestionManagerScreen(
                      examId: examId, 
                      examTitle: data['title'] ?? 'Untitled'
                    )
                  )),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.note_alt_rounded, color: Colors.indigo.shade700),
                  ),
                  title: Text(
                    data['title'] ?? "Untitled Exam", 
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.timer_outlined, size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text("${data['durationMinutes'] ?? '0'} mins", 
                          style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  trailing: Container(
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.leaderboard_rounded, color: Colors.amber, size: 22),
                      tooltip: "View Results",
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (c) => LeaderboardScreen(
                            examId: examId,
                            isTeacher: true,
                          ),
                        ));
                      },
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