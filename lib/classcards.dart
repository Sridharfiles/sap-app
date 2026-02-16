import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'classhome.dart'; // Import ClassHome screen

class ClassCards extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ClassCards({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _getCreatedClasses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading created classes.'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No created classes found.'));
        }

        final createdClasses = snapshot.data!.docs;

        return ListView.builder(
          itemCount: createdClasses.length,
          itemBuilder: (context, index) {
            final classData =
                createdClasses[index].data() as Map<String, dynamic>;
            final className = classData['className'] ?? 'Unnamed Class';
            final classId = createdClasses[index].id;

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ClassHome(classId: classId, className: className),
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

  /// Retrieves the classes created by the current user
  Stream<QuerySnapshot> _getCreatedClasses() {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return Stream.empty();
    }

    return _firestore
        .collection('classes')
        .where('createdBy', isEqualTo: currentUser.uid)
        .snapshots();
  }
}
