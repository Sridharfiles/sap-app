import 'package:flutter/material.dart';
import 'studentdetailsstore.dart';

class StudentDetailsDialog {
  static void show(BuildContext context, String classId) {
    final nameController = TextEditingController();
    final rollNumberController = TextEditingController();
    String selectedYear = 'I';
    String selectedSection = 'A';
    String selectedSemester = 'I';
    String selectedAcademicYear = '2021 - 2025';

    final formKey = GlobalKey<FormState>();
    final studentService = StudentDetailsService();

    Map<String, List<String>> yearSemesterMap = {
      'I': ['I', 'II'],
      'II': ['III', 'IV'],
      'III': ['V', 'VI'],
      'IV': ['VII', 'VIII'],
    };

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Fill Your Details'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Name'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Name is required'
                                : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: rollNumberController,
                        decoration:
                            const InputDecoration(labelText: 'Roll Number'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Roll Number is required'
                                : null,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedYear,
                        items: ['I', 'II', 'III', 'IV']
                            .map((year) => DropdownMenuItem(
                                  value: year,
                                  child: Text(year),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedYear = value;
                              selectedSemester =
                                  yearSemesterMap[selectedYear]!.first;
                            });
                          }
                        },
                        decoration: const InputDecoration(labelText: 'Year'),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedSection,
                        items: ['A', 'B', 'C', 'D', 'E', 'F', 'G']
                            .map((section) => DropdownMenuItem(
                                  value: section,
                                  child: Text(section),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) selectedSection = value;
                        },
                        decoration: const InputDecoration(labelText: 'Section'),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedSemester,
                        items: yearSemesterMap[selectedYear]!
                            .map((semester) => DropdownMenuItem(
                                  value: semester,
                                  child: Text(semester),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedSemester = value;
                            });
                          }
                        },
                        decoration:
                            const InputDecoration(labelText: 'Semester'),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedAcademicYear,
                        items: [
                          '2021 - 2025',
                          '2022 - 2026',
                          '2023 - 2027',
                          '2024 - 2028'
                        ]
                            .map((academicYear) => DropdownMenuItem(
                                  value: academicYear,
                                  child: Text(academicYear),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) selectedAcademicYear = value;
                        },
                        decoration: const InputDecoration(
                            labelText: 'Academic Year'),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      try {
                        await studentService.addStudentDetails(
                          classId: classId,
                          name: nameController.text.trim(),
                          rollNumber: rollNumberController.text.trim(),
                          year: selectedYear,
                          section: selectedSection,
                          semester: selectedSemester,
                          academicYear: selectedAcademicYear,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Student details successfully saved!'),
                          ),
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
