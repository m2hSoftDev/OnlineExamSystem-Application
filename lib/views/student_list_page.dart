// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'student_performance_page.dart'; // Ensure you import the second file

// class StudentListPage extends StatefulWidget {
//   const StudentListPage({super.key});

//   @override
//   State<StudentListPage> createState() => _StudentListPageState();
// }

// class _StudentListPageState extends State<StudentListPage> {
//   String searchQuery = "";
//   final TextEditingController _searchController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FD),
//       appBar: AppBar(
//         title: const Text("Student Directory", style: TextStyle(fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.deepPurple,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Column(
//         children: [
//           // SEARCH SECTION
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.deepPurple,
//             child: TextField(
//               controller: _searchController,
//               onChanged: (value) => setState(() => searchQuery = value),
//               style: const TextStyle(color: Colors.white),
//               decoration: InputDecoration(
//                 hintText: "Search name or email...",
//                 hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
//                 prefixIcon: const Icon(Icons.search, color: Colors.white),
//                 filled: true,
//                 fillColor: Colors.white.withOpacity(0.15),
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//               ),
//             ),
//           ),

//           // LIST SECTION
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('users')
//                   .where('role', isEqualTo: 'student')
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
//                 if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

//                 final docs = snapshot.data?.docs ?? [];
                
//                 // Client-side filtering
//                 final filtered = docs.where((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   final name = (data['name'] ?? "").toString().toLowerCase();
//                   final email = (data['email'] ?? "").toString().toLowerCase();
//                   return name.contains(searchQuery.toLowerCase()) || email.contains(searchQuery.toLowerCase());
//                 }).toList();

//                 if (filtered.isEmpty) return const Center(child: Text("No students found."));

//                 return ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: filtered.length,
//                   itemBuilder: (context, index) {
//                     final data = filtered[index].data() as Map<String, dynamic>;
//                     final String uid = data['uid'] ?? filtered[index].id;

//                     return Card(
//                       margin: const EdgeInsets.only(bottom: 12),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                       child: ListTile(
//                         leading: CircleAvatar(
//                           backgroundColor: Colors.deepPurple.shade50,
//                           child: Text((data['name'] ?? "S")[0].toUpperCase()),
//                         ),
//                         title: Text(data['name'] ?? "Unknown Student", style: const TextStyle(fontWeight: FontWeight.bold)),
//                         subtitle: Text(data['email'] ?? ""),
//                         trailing: const Icon(Icons.arrow_forward_ios, size: 14),
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => StudentPerformancePage(
//                                 studentId: uid,
//                                 studentName: data['name'] ?? "Student",
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'student_performance_page.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9), // Soft professional grey
      appBar: AppBar(
        title: const Text("Student Directory", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // POLISHED SEARCH SECTION
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
            decoration: BoxDecoration(
              color: Colors.indigo.shade800,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search name, email, or ID...",
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), 
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // LIST SECTION
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'student')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.indigo));
                }

                final docs = snapshot.data?.docs ?? [];
                
                // Client-side filtering including Student ID
                final filtered = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? "").toString().toLowerCase();
                  final email = (data['email'] ?? "").toString().toLowerCase();
                  final sId = (data['studentId'] ?? "").toString().toLowerCase();
                  final query = searchQuery.toLowerCase();
                  
                  return name.contains(query) || email.contains(query) || sId.contains(query);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_search_rounded, size: 80, color: Colors.indigo.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        Text("No students matched your search", 
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final data = filtered[index].data() as Map<String, dynamic>;
                    final String uid = data['uid'] ?? filtered[index].id;
                    final String studentName = data['name'] ?? "Unknown Student";
                    final String studentID = data['studentId'] ?? "N/A";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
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
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.indigo.shade50,
                          child: Text(
                            studentName[0].toUpperCase(),
                            style: TextStyle(color: Colors.indigo.shade800, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          studentName, 
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text("ID: $studentID\n${data['email']}", 
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4)),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.analytics_outlined, color: Colors.indigo, size: 20),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StudentPerformancePage(
                                studentId: uid,
                                studentName: studentName,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}