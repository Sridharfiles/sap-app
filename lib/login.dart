import 'package:flutter/material.dart';
import 'package:sap/storeclass.dart';
import 'auth.dart';
import 'homepage.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google Login Button
            ElevatedButton.icon(
              onPressed: () async {
                final authService = AuthService();
                await authService.signOut(); // Ensure that it asks for account
                final user = await authService.signInWithGoogle();
                if (user != null) {
                  // Once the user is logged in, add the email to Firestore
                  final firestoreService = FirestoreService();
                  String classId = 'yourClassIdHere'; // Replace with actual class ID
                  await firestoreService.addEmailToClass(classId, user.email ?? '');

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomePage(
                        userName: user.displayName,
                        userEmail: user.email,
                        userPhotoUrl: user.photoURL,
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login cancelled')),
                  );
                }
              },
              icon: const Icon(Icons.login, color: Colors.white),
              label: const Text(
                'Login with Google',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
