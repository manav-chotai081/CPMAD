import 'package:flutter/material.dart';
import 'package:student_portal_app/models/student_model.dart';

class StudentDetailsScreen extends StatelessWidget {
  const StudentDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final student = ModalRoute.of(context)!.settings.arguments as StudentModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          key: const Key('studentDetailsCard'),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(student.id, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    student.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(height: 24),
                Text('Roll Number: ${student.id}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text('Branch: ${student.branch}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text('Semester: ${student.semester}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text('Email: ${student.email}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 6),
                Text(
                  'CPI: ${student.cpi.toStringAsFixed(1)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

