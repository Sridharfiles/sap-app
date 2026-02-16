import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add a student to a class based on the class code
  Future<void> addStudentToClass(String classCode, String studentName, String studentEmail) async {
    try {
      String studentId = FirebaseAuth.instance.currentUser?.uid ?? 'defaultStudentId';

      // Find the class by class code
      QuerySnapshot classSnapshot = await _db
          .collection('classes')
          .where('classCode', isEqualTo: classCode)
          .limit(1)
          .get();

      if (classSnapshot.docs.isNotEmpty) {
        DocumentReference classRef = classSnapshot.docs.first.reference;

        // Create a new student document in the "students" subcollection of the class
        await classRef.collection('students').doc(studentId).set({
          'studentName': studentName,
          'studentEmail': studentEmail,
          'joinedAt': FieldValue.serverTimestamp(), // Optional: Store when the student joined
        });
      } else {
        throw Exception('Class not found');
      }
    } catch (e) {
      throw Exception('Failed to add student to class: $e');
    }
  }

  // Check if a class code exists and is valid
  Future<bool> checkClassCode(String classCode) async {
    try {
      QuerySnapshot classSnapshot = await _db
          .collection('classes')
          .where('classCode', isEqualTo: classCode)
          .limit(1)
          .get();

      return classSnapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Error checking class code: $e');
    }
  }

  // Add class details
  Future<void> addClassDetails({required String className, required String classCode}) async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('No authenticated user found');
      }

      // Add the class details to the 'classes' collection
      await _db.collection('classes').add({
        'className': className,
        'classCode': classCode,
        'createdBy': currentUser.uid,
        'creatorEmail': currentUser.email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error creating class: $e');
    }
  }

  // Get the list of students for a specific class
  Future<List<Map<String, dynamic>>> getStudentsForClass(String classId) async {
    try {
      // Fetch students from the 'students' subcollection of the class
      QuerySnapshot studentsSnapshot = await _db
          .collection('classes')
          .doc(classId)
          .collection('students')
          .get();

      // Convert snapshot to a list of student data
      List<Map<String, dynamic>> students = studentsSnapshot.docs.map((doc) {
        return doc.data() as Map<String, dynamic>;
      }).toList();

      return students;
    } catch (e) {
      throw Exception('Error fetching students: $e');
    }
  }

  // Add email to the emails collection in Firestore (new)
  Future<void> addEmailToClass(String classId, String userEmail) async {
    try {
      // Check if classId is null or empty for better debugging
      if (classId.isEmpty || userEmail.isEmpty) {
        throw Exception('Invalid classId or userEmail');
      }

      // Store the email in the 'emails' collection (not as a subcollection)
      await _db.collection('emails').doc(userEmail).set({
        'email': userEmail,
        'classId': classId,  // Make sure classId is correctly passed and saved here
        'addedAt': FieldValue.serverTimestamp(), // Optional: Store when the email was added
      });

      print('Email $userEmail added to class $classId');

    } catch (e) {
      throw Exception('Failed to add email to emails collection: $e');
    }
  }

  // Get emails from the emails collection for a specific class
  Future<List<String>> getEmailsForClass(String classId) async {
    try {
      // Ensure the classId is passed correctly
      if (classId.isEmpty) {
        throw Exception('Class ID cannot be empty');
      }

      // Fetch emails from the 'emails' collection where classId matches
      QuerySnapshot emailsSnapshot = await _db
          .collection('emails')
          .where('classId', isEqualTo: classId)
          .get();

      // Extract emails
      List<String> emails = emailsSnapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['email'] as String)
          .toList();

      print('Fetched emails for class $classId: $emails');
      return emails;
    } catch (e) {
      throw Exception('Error fetching emails from emails collection: $e');
    }
  }
}
