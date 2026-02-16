import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MentorListDialog extends StatefulWidget {
  const MentorListDialog({super.key, required String className});

  @override
  _MentorListDialogState createState() => _MentorListDialogState();
}

class _MentorListDialogState extends State<MentorListDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _emails = [];
  List<String> _filteredEmails = [];
  String? _selectedEmail; // To store the selected email

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _fetchEmails();
  }

  // Fetch emails from the 'emails' collection in Firestore
  Future<void> _fetchEmails() async {
    try {
      final emailSnapshot = await _firestore.collection('emails').get();

      // Extract email addresses
      List<String> emailList = emailSnapshot.docs
          .map((doc) => doc['email'] as String) // Assuming 'email' field exists
          .toList();

      setState(() {
        _emails = emailList;
        _filteredEmails = emailList; // Initially show all emails
      });
    } catch (e) {
      print('Error fetching emails: $e');
    }
  }

  // Filter emails based on search query
  void _filterEmails(String query) {
    setState(() {
      _filteredEmails = _emails
          .where((email) => email.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose a Mentor'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search textfield
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(labelText: 'Search Mentor'),
            onChanged: _filterEmails,
          ),
          const SizedBox(height: 8),
          // List of emails filtered by search query
          if (_filteredEmails.isEmpty)
            const Text('No mentors found')
          else
            SizedBox(
              height: 200, // Adjust the height as needed
              child: ListView.builder(
                itemCount: _filteredEmails.length,
                itemBuilder: (context, index) {
                  final email = _filteredEmails[index];
                  final isSelected = email == _selectedEmail;

                  return ListTile(
                    title: Text(
                      email,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                    tileColor: isSelected ? Colors.blue : null,
                    onTap: () {
                      setState(() {
                        _selectedEmail = email; // Update selected email
                      });
                    },
                  );
                },
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context); // Close the dialog
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_selectedEmail != null) {
              // Show a SnackBar with the selected email
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Mentor $_selectedEmail selected'),
                ),
              );
              Navigator.pop(context, _selectedEmail); // Close and return the selected email
            } else {
              // Show a warning if no email is selected
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please select a mentor before submitting'),
                ),
              );
            }
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
