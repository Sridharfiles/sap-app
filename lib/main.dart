import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sap/login.dart';
import 'auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Ensure that the user is signed out when the app starts
  final authService = AuthService();
  await authService.signOut(); // Sign out if any user is logged in

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginPage(), // Redirect to LoginPage initially
    );
  }
}
