import 'package:flutter/material.dart';
import 'package:sap/sap/dialog.dart';
import 'sap/dialog.dart'; // Import the activity dialog
import 'mentorlist.dart'; // Import the mentor list dialog
import 'package:sap/studentdetails.dart';

class StudentClassHome extends StatelessWidget {
  final String classId;
  final String className;

  const StudentClassHome({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(className),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'fill_details') {
                StudentDetailsDialog.show(context, className);
              } else if (value == 'choose_mentor') {
                showMentorDialog(context, className);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'fill_details',
                child: Text('Fill Your Details'),
              ),
              const PopupMenuItem(
                value: 'choose_mentor',
                child: Text('Choose a Mentor'),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showActivityDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  // Show the activity dialog
  void _showActivityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return const ActivityDialog();
      },
    );
  }

  // Method to show the mentor dialog
  void showMentorDialog(BuildContext context, String className) {
    showDialog(
      context: context,
      builder: (context) {
        return MentorListDialog(className: className);
      },
    );
  }
}
