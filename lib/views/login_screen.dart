//  import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:online_exam_app/service/auth_service.dart';
// import 'package:online_exam_app/views/exam_list_screen.dart';
// import 'teacher_dashboard.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _nameController = TextEditingController();
//   final _extraInfoController = TextEditingController();
//   final AuthService _authService = AuthService();

//   bool _isLogin = true;
//   String _selectedRole = 'student';
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _nameController.dispose();
//     _extraInfoController.dispose();
//     super.dispose();
//   }

//   Future<void> _submit() async {
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();
//     final name = _nameController.text.trim();
//     final extra = _extraInfoController.text.trim();

//     if (email.isEmpty || password.isEmpty) {
//       _showError("Please fill in all required fields");
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       User? user;
//       if (_isLogin) {
//         user = await _authService.login(email, password);
//       } else {
//         user = await _authService.signUp(
//           email: email,
//           password: password,
//           role: _selectedRole,
//           name: name,
//           studentId: _selectedRole == 'student' ? extra : null,
//           designation: _selectedRole == 'teacher' ? extra : null,
//         );
//       }

//       if (user == null) throw Exception("Authentication failed");

//       // Role-based Navigation
//       final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
//       final role = userDoc.data()?['role'] ?? 'student';

//       if (!mounted) return;
      
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder: (_) => role == 'teacher' ? const TeacherDashboard() : const ExamListScreen(),
//         ),
//       );
//     } catch (e) {
//       _showError(e.toString());
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
//     );
//   }

//   InputDecoration _inputStyle(String label, IconData icon) {
//     return InputDecoration(
//       labelText: label,
//       prefixIcon: Icon(icon, color: Colors.indigo),
//       filled: true,
//       fillColor: Colors.grey.shade50,
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//       enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.indigo.withOpacity(0.1))),
//       focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.indigo, width: 2)),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             colors: [Colors.indigo.shade800, Colors.indigo.shade500, Colors.indigo.shade300],
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 80),
//             Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text("ExamPro", style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 10),
//                   Text(_isLogin ? "Welcome Back" : "Register as ${_selectedRole.toUpperCase()}", 
//                        style: const TextStyle(color: Colors.white, fontSize: 18)),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: Container(
//                 decoration: const BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.only(topLeft: Radius.circular(60), topRight: Radius.circular(60)),
//                 ),
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
//                   child: Column(
//                     children: [
//                       // Role Toggle (Only shown during Sign Up)
//                       if (!_isLogin) ...[
//                         _buildRoleSelector(),
//                         const SizedBox(height: 25),
//                         TextField(controller: _nameController, decoration: _inputStyle("Full Name", Icons.person_outline)),
//                         const SizedBox(height: 15),
//                         TextField(
//                           controller: _extraInfoController, 
//                           decoration: _inputStyle(_selectedRole == 'student' ? "Student ID" : "Designation", Icons.badge_outlined)
//                         ),
//                         const SizedBox(height: 15),
//                       ],
                      
//                       TextField(controller: _emailController, decoration: _inputStyle("Email Address", Icons.email_outlined)),
//                       const SizedBox(height: 15),
//                       TextField(
//                         controller: _passwordController,
//                         obscureText: _obscurePassword,
//                         decoration: _inputStyle("Password", Icons.lock_outline).copyWith(
//                           suffixIcon: IconButton(
//                             icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
//                             onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 40),
                      
//                       // Submit Button
//                       SizedBox(
//                         width: double.infinity,
//                         height: 55,
//                         child: ElevatedButton(
//                           onPressed: _isLoading ? null : _submit,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.indigo.shade700,
//                             foregroundColor: Colors.white,
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                             elevation: 5,
//                           ),
//                           child: _isLoading 
//                             ? const CircularProgressIndicator(color: Colors.white) 
//                             : Text(_isLogin ? "LOGIN" : "CREATE ACCOUNT", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       TextButton(
//                         onPressed: () => setState(() => _isLogin = !_isLogin),
//                         child: Text(_isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login",
//                              style: TextStyle(color: Colors.indigo.shade700, fontWeight: FontWeight.w600)),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRoleSelector() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
//       child: Row(
//         children: [
//           _roleButton("student", Icons.school),
//           _roleButton("teacher", Icons.co_present),
//         ],
//       ),
//     );
//   }

//   Widget _roleButton(String role, IconData icon) {
//     bool isSelected = _selectedRole == role;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _selectedRole = role),
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: isSelected ? Colors.indigo : Colors.transparent,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey),
//               const SizedBox(width: 8),
//               Text(role[0].toUpperCase() + role.substring(1), 
//                    style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:online_exam_app/service/auth_service.dart';
import 'package:online_exam_app/views/exam_list_screen.dart';
import 'teacher_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _extraInfoController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLogin = true;
  String _selectedRole = 'student';
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _extraInfoController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final extra = _extraInfoController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError("Please fill in all required fields");
      return;
    }

    setState(() => _isLoading = true);

    try {
      User? user;
      if (_isLogin) {
        user = await _authService.login(email, password);
      } else {
        user = await _authService.signUp(
          email: email,
          password: password,
          role: _selectedRole,
          name: name,
          studentId: _selectedRole == 'student' ? extra : null,
          designation: _selectedRole == 'teacher' ? extra : null,
        );
      }

      if (user == null) throw Exception("Authentication failed");

      // Role-based Navigation
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = userDoc.data()?['role'] ?? 'student';

      if (!mounted) return;
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => role == 'teacher' ? const TeacherDashboard() : const ExamListScreen(),
        ),
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.indigo),
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.indigo.withOpacity(0.1))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.indigo, width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Colors.indigo.shade800, Colors.indigo.shade500, Colors.indigo.shade300],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 80),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ExamPro", style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(_isLogin ? "Welcome Back" : "Register as ${_selectedRole.toUpperCase()}", 
                       style: const TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(60), topRight: Radius.circular(60)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    children: [
                      // Role Toggle (Only shown during Sign Up)
                      if (!_isLogin) ...[
                        _buildRoleSelector(),
                        const SizedBox(height: 25),
                        TextField(controller: _nameController, decoration: _inputStyle("Full Name", Icons.person_outline)),
                        const SizedBox(height: 15),
                        TextField(
                          controller: _extraInfoController, 
                          decoration: _inputStyle(_selectedRole == 'student' ? "Student ID" : "Designation", Icons.badge_outlined)
                        ),
                        const SizedBox(height: 15),
                      ],
                      
                      TextField(controller: _emailController, decoration: _inputStyle("Email Address", Icons.email_outlined)),
                      const SizedBox(height: 15),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: _inputStyle("Password", Icons.lock_outline).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      
                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          child: _isLoading 
                            ? const CircularProgressIndicator(color: Colors.white) 
                            : Text(_isLogin ? "LOGIN" : "CREATE ACCOUNT", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => setState(() => _isLogin = !_isLogin),
                        child: Text(_isLogin ? "Don't have an account? Sign Up" : "Already have an account? Login",
                             style: TextStyle(color: Colors.indigo.shade700, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          _roleButton("student", Icons.school),
          _roleButton("teacher", Icons.co_present),
        ],
      ),
    );
  }

  Widget _roleButton(String role, IconData icon) {
    bool isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedRole = role),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.indigo : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey),
              const SizedBox(width: 8),
              Text(role[0].toUpperCase() + role.substring(1), 
                   style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}