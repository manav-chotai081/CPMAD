import 'package:flutter/material.dart';
import 'package:student_portal_app/models/student_model.dart';

class StudentListScreen extends StatelessWidget {
  const StudentListScreen({super.key});

  final List<StudentModel> students = const [
    StudentModel(
      id: '081',
      name: 'Manav Chotai',
      branch: 'Information & Communication Technology',
      semester: '5th Semester',
      email: 'manav.chotai@example.com',
      cpi: 9.2,
    ),
    StudentModel(
      id: '082',
      name: 'Rahul Sharma',
      branch: 'Computer Engineering',
      semester: '5th Semester',
      email: 'rahul.sharma@example.com',
      cpi: 8.8,
    ),
    StudentModel(
      id: '083',
      name: 'Priya Patel',
      branch: 'Information Technology',
      semester: '5th Semester',
      email: 'priya.patel@example.com',
      cpi: 9.5,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Students Directory'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10.0),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: Text(student.id, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${student.branch}\n${student.semester}'),
              isThreeLine: true,
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Pass StudentModel as route argument to details screen
                Navigator.pushNamed(context, '/details', arguments: student);
              },
            ),
          );
        },
      ),
    );
  }
}

