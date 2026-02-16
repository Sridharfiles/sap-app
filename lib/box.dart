import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'storeclass.dart';  // Assuming FirestoreService import

class Box extends StatefulWidget {
  const Box({super.key});

  @override
  _BoxState createState() => _BoxState();
}

class _BoxState extends State<Box> {
  final TextEditingController _classNameController = TextEditingController();
  final TextEditingController _classCodeController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  String _generatedCode = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose an Option'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () {
              _showCreateClassDialog(context);
            },
            child: const Text('Create Class'),
          ),
          TextButton(
            onPressed: () {
              _showEnterClassCodeDialog(context);
            },
            child: const Text('Enter Class Code'),
          ),
        ],
      ),
    );
  }

  void _showEnterClassCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter Class Code'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _classCodeController,
                decoration: const InputDecoration(
                  labelText: 'Class Code',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                // Check if the user is authenticated
                final user = FirebaseAuth.instance.currentUser;
                if (user == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('User is not authenticated')),
                  );
                  return; // Exit early if the user is not authenticated
                }

                String enteredCode = _classCodeController.text;
                if (enteredCode.isNotEmpty) {
                  try {
                    bool isValidCode = await _firestoreService.checkClassCode(enteredCode);
                    if (isValidCode) {
                      // Get the student's name and email from the authenticated user
                      String studentName = user.displayName ?? 'Unknown';
                      String studentEmail = user.email ?? 'Unknown';
                      
                      // Add the student to the class
                      await _firestoreService.addStudentToClass(enteredCode, studentName, studentEmail);
                      
                      Navigator.pop(context);  // Close the dialog
                      
                      // Show success message
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Joined class with code "$enteredCode"')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid class code.')),
                      );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a class code.')),
                  );
                }
              },
              child: const Text('Submit'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showCreateClassDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Enter Class Name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _classNameController,
                decoration: const InputDecoration(
                  labelText: 'Class Name',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                String className = _classNameController.text;
                if (className.isNotEmpty) {
                  _generatedCode = _generateRandomCode();
                  try {
                    await _firestoreService.addClassDetails(
                      className: className,
                      classCode: _generatedCode,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Class "$className" created with code "$_generatedCode"')),
                    );
                    _showGeneratedCodeDialog(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a class name.')),
                  );
                }
              },
              child: const Text('Create'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showGeneratedCodeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Class Code Generated'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your Class Code: $_generatedCode',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _generatedCode));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Class code copied to clipboard!')),
                );
              },
              child: const Text('Copy Code'),
            ),
            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  String _generateRandomCode() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random random = Random();
    return String.fromCharCodes(
      Iterable.generate(6, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }
}
