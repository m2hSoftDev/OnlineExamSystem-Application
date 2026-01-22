// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:online_exam_app/views/leaderboard.dart';
// import 'manage_exam_page.dart';
// import 'create_exam_page.dart';
// import 'student_list_page.dart'; // Create this file or placeholder

// class TeacherDashboard extends StatelessWidget {
//   const TeacherDashboard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FD),
//       appBar: AppBar(
//         title: const Text('Teacher Portal', style: TextStyle(fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout_rounded),
//             onPressed: () => FirebaseAuth.instance.signOut(),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildHeader(),
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Quick Insights",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildStatsRow(),
//                   const SizedBox(height: 24),
//                   const Text(
//                     "Management Tools",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildMenuGrid(context),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const CreateExamPage())),
//         label: const Text('NEW EXAM', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
//         icon: const Icon(Icons.add, color: Colors.white),
//         backgroundColor: Colors.deepPurple,
//       ),
//     );
//   }

//   // --- 1. DYNAMIC HEADER ---
//   Widget _buildHeader() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
//       decoration: const BoxDecoration(
//         color: Colors.deepPurple,
//         borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
//       ),
//       child: const Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 16)),
//           Text('Professor Admin', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   // --- 2. LIVE DATA INSIGHTS ---
//   Widget _buildStatsRow() {
//     return Row(
//       children: [
//         _statCard("Active Exams", "exams", Colors.blue),
//         const SizedBox(width: 12),
//         _statCard("Participants", "users", Colors.orange),
//       ],
//     );
//   }

//   Widget _statCard(String title, String collection, Color color) {
//     return Expanded(
//       child: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection(collection).snapshots(),
//         builder: (context, snapshot) {
//           int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
//           return Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
//                 const SizedBox(height: 4),
//                 Text("$count", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // --- 3. OPTIMIZED MENU GRID ---
//   Widget _buildMenuGrid(BuildContext context) {
//     return GridView.count(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisCount: 2,
//       crossAxisSpacing: 16,
//       mainAxisSpacing: 16,
//       children: [
//         _dashboardCard(context, 'Create Exam', Icons.add_task, Colors.blue, 
//           () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateExamPage()))),
        
//         // This now points to ManageExamsPage where teachers can select an exam to view its specific leaderboard
//         _dashboardCard(context, 'View Results', Icons.analytics_outlined, Colors.green, 
//           () => Navigator.push(context, MaterialPageRoute(builder: (context) =>  ManageExamsPage()))),
        
//         _dashboardCard(context, 'Student List', Icons.people_alt_outlined, Colors.orange, 
//           () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentListPage()))), // Replace with StudentListPage()
        
//         _dashboardCard(context, 'Manage Exams', Icons.inventory_2_outlined, Colors.purple, 
//           () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageExamsPage()))),
//       ],
//     );
//   }

//   Widget _dashboardCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
//     return Material(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(20),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(20),
//         child: Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: Colors.grey.shade100),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
//                 child: Icon(icon, size: 32, color: color),
//               ),
//               const SizedBox(height: 12),
//               Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _showComingSoon(BuildContext context) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Student directory feature coming soon!")),
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'manage_exam_page.dart';
import 'create_exam_page.dart';
import 'student_list_page.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // Get current teacher info
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9), // Professional light grey/blue background
      appBar: AppBar(
        title: const Text('Teacher Portal', 
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8)),
        backgroundColor: Colors.indigo.shade800, 
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
    // 1. Sign out from Firebase
    await FirebaseAuth.instance.signOut();

    // 2. Navigate to Login Screen and remove all previous screens from the stack
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()), // Ensure LoginScreen is imported
        (route) => false,
      );
    }
  },
            
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(user), 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20), 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "QUICK INSIGHTS",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.indigo, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 16),
                  _buildStatsRow(user?.email), 
                  const SizedBox(height: 32),
                  const Text(
                    "MANAGEMENT TOOLS",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.indigo, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 16),
                  _buildMenuGrid(context),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const CreateExamPage())),
        label: const Text('NEW EXAM', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        backgroundColor: Colors.indigo.shade800,
        elevation: 6,
      ),
    );
  }

  // --- 1. DYNAMIC HEADER ---
  Widget _buildHeader(User? user) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
      decoration: BoxDecoration(
        color: Colors.indigo.shade800,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(50), 
          bottomRight: Radius.circular(50)
        ),
      ),
      child: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
        builder: (context, snapshot) {
          String name = "Professor";
          String desig = "Academic Head";

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            name = data['name'] ?? "Professor";
            desig = data['designation'] ?? "Faculty Member";
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome back,', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 8),
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(desig.toUpperCase(), 
                style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ],
          );
        },
      ),
    );
  }

  // --- 2. LIVE DATA INSIGHTS ---
  Widget _buildStatsRow(String? teacherEmail) {
    return Row(
      children: [
        _statCard("My Exams", "exams", Colors.indigo.shade600, Icons.assignment_outlined,
          FirebaseFirestore.instance.collection('exams')
          .where('creatorEmail', isEqualTo: teacherEmail).snapshots()),
        
        const SizedBox(width: 16),
        
        _statCard("Students", "users", Colors.orange.shade800, Icons.people_outline,
          FirebaseFirestore.instance.collection('users')
          .where('role', isEqualTo: 'student').snapshots()),
      ],
    );
  }

  Widget _statCard(String title, String coll, Color color, IconData icon, Stream<QuerySnapshot> stream) {
    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white, 
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  radius: 20,
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 16),
                Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 4),
                Text("$count", style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- 3. OPTIMIZED MENU GRID ---
  Widget _buildMenuGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 18,
      mainAxisSpacing: 18,
      childAspectRatio: 1.05,
      children: [
        _dashboardCard(context, 'Create Exam', Icons.add_task_rounded, Colors.indigo.shade700, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateExamPage()))),
        
        _dashboardCard(context, 'View Results', Icons.analytics_rounded, Colors.teal.shade600, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageExamsPage()))),
        
        _dashboardCard(context, 'Student List', Icons.supervised_user_circle_rounded, Colors.orange.shade800, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StudentListPage()))),
        
        _dashboardCard(context, 'Manage Exams', Icons.settings_applications_rounded, Colors.purple.shade600, 
          () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageExamsPage()))),
      ],
    );
  }

  Widget _dashboardCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: color.withOpacity(0.08), shape: BoxShape.circle),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 14),
              Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade900)),
            ],
          ),
        ),
      ),
    );
  }
}