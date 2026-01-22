// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   // Sign Up with Role
//   Future<User?> signUp(String email, String password, String role) async {
//     try {
//       UserCredential result = await _auth.createUserWithEmailAndPassword(
//           email: email, password: password);
//       User? user = result.user;

//       if (user != null) {
//         // We force 'role' to String here to prevent DB type errors
//         await _db.collection('users').doc(user.uid).set({
//           'uid': user.uid,
//           'email': email,
//           'role': role.toString().toLowerCase(), 
//           'createdAt': FieldValue.serverTimestamp(),
//         });
//       }
//       return user;
//     } catch (e) {
//       debugPrint("SignUp Error: ${e.toString()}");
//       return null;
//     }
//   }

//   // Login
//   Future<User?> login(String email, String password) async {
//     try {
//       UserCredential result = await _auth.signInWithEmailAndPassword(
//           email: email, password: password);
//       return result.user;
//     } catch (e) {
//       debugPrint("Login Error: ${e.toString()}");
//       return null;
//     }
//   }
// }
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<User?> signUp({
    required String email,
    required String password,
    required String role,
    String? name,
    String? studentId,
    String? designation,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;

      if (user != null) {
        Map<String, dynamic> userData = {
          'uid': user.uid,
          'email': email,
          'role': role.toLowerCase(),
          'createdAt': FieldValue.serverTimestamp(),
          'name': name,
        };

        if (role == 'student') {
          userData['studentId'] = studentId;
        } else {
          userData['designation'] = designation;
        }

        await _db.collection('users').doc(user.uid).set(userData);
      }
      return user;
    } catch (e) {
      debugPrint("SignUp Error: ${e.toString()}");
      return null;
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      debugPrint("Login Error: ${e.toString()}");
      return null;
    }
  }
}