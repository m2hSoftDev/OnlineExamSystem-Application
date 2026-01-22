import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:online_exam_app/views/login_screen.dart';
import 'package:online_exam_app/views/role_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    print("--- FLUTTER ERROR ---");
    print(details.exception);
    print(details.stack); // The full path to the bug
  };
  bool isFirebaseInitialized = false;

  print("Starting Firebase Init...");
  try {
    // We await this properly. If it fails, it goes to catch.
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAZ7wZfEckr1govG7VEY70sz493v-ak8-U",
        appId: "1:1091792794167:android:1c8a2bc152775147cbc5b2",
        messagingSenderId: "1091792794167",
        projectId: "online-exam-system-269b3",
      ),
    );
    isFirebaseInitialized = true;
    print("Firebase Init Success!");
  } catch (e) {
    print("Firebase Init Failed: $e");
  }
  
  runApp(MyApp(initialized: isFirebaseInitialized));
}
class MyApp extends StatelessWidget {
  final bool initialized;
  const MyApp({super.key, required this.initialized});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Online Exam System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: !initialized 
        ? const Scaffold(
            body: Center(
              child: Text("Firebase Initialization Failed. Check connection."),
            ),
          )
        : StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              // 1. Handle Loading State
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // 2. If User is Logged In
              if (snapshot.hasData) {
                return const RoleWrapper(); 
              }

              // 3. IMPORTANT: Fallback if NO user is logged in
              // This fixes the "body might complete normally" error
              return const LoginScreen(); 
            },
          ),
    );
  }
}