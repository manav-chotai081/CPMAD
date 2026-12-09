import 'package:flutter/material.dart';

// Model class representing a Student
class Student {
  String name;
  String rollNumber;
  List<double> marks;

  Student({
    required this.name,
    required this.rollNumber,
    required this.marks,
  });

  // Calculate total marks using a simple for loop
  double calculateTotal() {
    double total = 0.0;
    for (int i = 0; i < marks.length; i++) {
      total = total + marks[i];
    }
    return total;
  }

  // Calculate percentage
  double calculatePercentage() {
    double total = calculateTotal();
    return total / 5;
  }

  // Calculate grade using simple if/else
  String calculateGrade() {
    for (int i = 0; i < marks.length; i++) {
      if (marks[i] < 35) {
        return 'Fail';
      }
    }

    double percentage = calculatePercentage();
    if (percentage >= 80) {
      return 'A';
    } else if (percentage >= 60) {
      return 'B';
    } else if (percentage >= 40) {
      return 'C';
    } else {
      return 'Fail';
    }
  }
}

class StudentResultScreen extends StatefulWidget {
  const StudentResultScreen({super.key});

  @override
  State<StudentResultScreen> createState() => _StudentResultScreenState();
}

class _StudentResultScreenState extends State<StudentResultScreen> {
  // Controllers for text inputs
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rollController = TextEditingController();

  // 5 text controllers for 5 subjects
  final List<TextEditingController> markControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  // Subject names stored in a List
  final List<String> subjectNames = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'English',
    'Computer Science',
  ];

  // State variables
  Student? calculatedStudent;
  bool isLoading = false;
  String errorMessage = '';

  // Asynchronous function to simulate loading / calculating student result
  Future<void> calculateResult() async {
    String name = nameController.text.trim();
    String roll = rollController.text.trim();

    if (name.isEmpty || roll.isEmpty) {
      setState(() {
        errorMessage = 'Please enter student name and roll number.';
      });
      return;
    }

    List<double> enteredMarks = [];
    for (int i = 0; i < 5; i++) {
      String text = markControllers[i].text.trim();
      double? value = double.tryParse(text);
      if (value == null || value < 0 || value > 100) {
        setState(() {
          errorMessage = 'Please enter valid marks (0-100) for all subjects.';
        });
        return;
      }
      enteredMarks.add(value);
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
      calculatedStudent = null;
    });

    // Simulate async network/database delay (1 second)
    await Future.delayed(const Duration(seconds: 1));

    Student student = Student(
      name: name,
      rollNumber: roll,
      marks: enteredMarks,
    );

    if (mounted) {
      setState(() {
        isLoading = false;
        calculatedStudent = student;
      });
    }
  }

  // Function to reset all fields
  void resetFields() {
    nameController.clear();
    rollController.clear();
    for (var controller in markControllers) {
      controller.clear();
    }
    setState(() {
      calculatedStudent = null;
      errorMessage = '';
      isLoading = false;
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    rollController.dispose();
    for (var controller in markControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Result Calculator'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Student Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('nameField'),
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Student Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('rollField'),
              controller: rollController,
              decoration: const InputDecoration(
                labelText: 'Roll Number',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),

            const Text(
              'Enter Subject Marks (out of 100)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // 5 subject fields
            for (int i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: TextField(
                  key: Key('markField_$i'),
                  controller: markControllers[i],
                  decoration: InputDecoration(
                    labelText: subjectNames[i],
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),

            // Error message display
            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Text(
                  errorMessage,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
              ),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    key: const Key('calculateButton'),
                    onPressed: isLoading ? null : calculateResult,
                    child: const Text('Calculate Result'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('resetButton'),
                    onPressed: resetFields,
                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Loading indicator
            if (isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Calculating result...'),
                  ],
                ),
              ),

            // Result display section
            if (calculatedStudent != null && !isLoading)
              Card(
                key: const Key('resultCard'),
                elevation: 4,
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          'RESULT CARD',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      const Divider(),
                      Text('Name: ${calculatedStudent!.name}', style: const TextStyle(fontSize: 16)),
                      Text('Roll No: ${calculatedStudent!.rollNumber}', style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 10),
                      const Text('Marks Breakdown:', style: TextStyle(fontWeight: FontWeight.bold)),
                      for (int i = 0; i < 5; i++)
                        Text('• ${subjectNames[i]}: ${calculatedStudent!.marks[i]}'),
                      const Divider(),
                      Text(
                        'Total Marks: ${calculatedStudent!.calculateTotal().toStringAsFixed(1)} / 500',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Percentage: ${calculatedStudent!.calculatePercentage().toStringAsFixed(2)}%',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Grade: ${calculatedStudent!.calculateGrade()}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: calculatedStudent!.calculateGrade() == 'Fail' ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

