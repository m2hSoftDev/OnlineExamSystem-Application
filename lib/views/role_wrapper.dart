import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:online_exam_app/views/exam_list_screen.dart';

import 'login_screen.dart';
import 'teacher_dashboard.dart' show TeacherDashboard;

class RoleWrapper extends StatelessWidget {
  const RoleWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        
        if (snapshot.hasData && snapshot.data!.exists) {
          String role = snapshot.data!['role'];
          return role == 'teacher' ? const TeacherDashboard() : const ExamListScreen();
        }

        return const LoginScreen(); // Fallback
      },
    );
  }
}