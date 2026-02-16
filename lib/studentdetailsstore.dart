import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentDetailsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add student details to Firestore
  Future<void> addStudentDetails({
    required String classId,
    required String name,
    required String rollNumber,
    required String year,
    required String section,
    required String semester,
    required String academicYear,
  }) async {
    try {
      // Get the current authenticated user's ID
      final String studentId = FirebaseAuth.instance.currentUser?.uid ?? 'unknownStudentId';

      // Check if the studentId is valid
      if (studentId == 'unknownStudentId') {
        throw Exception('User is not authenticated');
      }

      // Ensure all required fields are provided
      if (name.isEmpty || rollNumber.isEmpty || year.isEmpty || section.isEmpty || semester.isEmpty || academicYear.isEmpty) {
        throw Exception('All fields are required');
      }

      // Store student details under the correct path:
      // classes/{classId}/students/{studentId}/studentdetails/{rollNumber}
      await _firestore
          .collection('classes') // Root collection for classes
          .doc(classId) // Class document
          .collection('students') // Sub-collection for students
          .doc(studentId) // Specific student document
          .collection('studentdetails') // Sub-collection under the student document
          .doc(rollNumber) // Use rollNumber as the document ID (Ensures uniqueness)
          .set({
            'name': name,
            'rollNumber': rollNumber,
            'year': year,
            'section': section,
            'semester': semester,
            'academicYear': academicYear,
            'createdAt': FieldValue.serverTimestamp(), // Timestamp for creation
          });

      print('Student details successfully added for $name.');
    } catch (e) {
      throw Exception('Failed to add student details: $e');
    }
  }
}
