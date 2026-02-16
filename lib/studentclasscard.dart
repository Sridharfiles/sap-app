import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'studentclasshome.dart'; // Import the StudentClassHome screen

class StudentClassCards extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StudentClassCards({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<QueryDocumentSnapshot>>(
      stream: _getJoinedClasses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading joined classes.'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No joined classes found.'));
        }

        final joinedClasses = snapshot.data!;

        return ListView.builder(
          itemCount: joinedClasses.length,
          itemBuilder: (context, index) {
            final classData = joinedClasses[index].data() as Map<String, dynamic>;
            final className = classData['className'] ?? 'Unnamed Class';
            final classId = joinedClasses[index].id;

            return GestureDetector(
              onTap: () {
                // Navigate to StudentClassHome
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StudentClassHome(
                      classId: classId,
                      className: className,
                    ),
                  ),
                );
              },
              child: Card(
                margin: const EdgeInsets.all(8.0),
                elevation: 4.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        className,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to view details',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Stream<List<QueryDocumentSnapshot>> _getJoinedClasses() async* {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return;
    }

    final currentUserEmail = currentUser.email;
    final classesSnapshot = await _firestore.collection('classes').get();

    final joinedClasses = <QueryDocumentSnapshot>[];

    for (var classDoc in classesSnapshot.docs) {
      final studentsCollection = _firestore
          .collection('classes')
          .doc(classDoc.id)
          .collection('students');
      final studentSnapshot = await studentsCollection
          .where('studentEmail', isEqualTo: currentUserEmail)
          .get();

      if (studentSnapshot.docs.isNotEmpty) {
        joinedClasses.add(classDoc);
      }
    }

    yield joinedClasses;
  }
}
