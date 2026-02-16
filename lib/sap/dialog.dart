import 'package:flutter/material.dart';

class ActivityDialog extends StatefulWidget {
  const ActivityDialog({super.key});

  @override
  _ActivityDialogState createState() => _ActivityDialogState();
}

class _ActivityDialogState extends State<ActivityDialog> {
  String? _selectedActivity;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white, // Explicitly set dialog background color
      title: const Text(
        'Select an Activity',
        style: TextStyle(color: Colors.black), // Ensure title has a fixed color
      ),
      content: SizedBox(
        height: 400, // Adjust the height
        width: double.maxFinite,
        child: ListView(
          children: [
            _buildActivityTile('Paper Presentation'),
            _buildActivityTile('Project Presentation'),
            _buildActivityTile('Techno Managerial Events'),
            _buildActivityTile('Sports & Games'),
            _buildActivityTile('Membership'),
            _buildActivityTile('Leadership/Organizing Events'),
            _buildActivityTile('VAC/Online Courses'),
            _buildActivityTile('Project to Paper/Patent/Copyright'),
            _buildActivityTile('GATE/CAT/Govt Exams'),
            _buildActivityTile('Placement and Internship'),
            _buildActivityTile('Entrepreneurship'),
            _buildActivityTile('Social Activities'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), // Close the dialog
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedActivity != null
              ? () {
                  Navigator.pop(context, _selectedActivity); // Return selected activity
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Submitted: $_selectedActivity')),
                  );
                }
              : null, // Disable button if no activity is selected
          child: const Text('Submit'),
        ),
      ],
    );
  }

  // Helper method to build each activity tile
  Widget _buildActivityTile(String activityName) {
    return ListTile(
      title: Text(activityName),
      tileColor: _selectedActivity == activityName
          ? Colors.blue.withOpacity(0.2) // Highlight color for the selected item
          : null,
      onTap: () {
        setState(() {
          _selectedActivity = activityName; // Update selected activity
        });
      },
    );
  }
}
