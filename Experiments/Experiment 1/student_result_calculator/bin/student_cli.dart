import 'dart:io';

// Student class to store details and perform calculations
class Student {
  String name;
  int rollNumber;
  List<double> marks; // List storing marks for 5 subjects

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

  // Calculate grade using simple if-else statements
  String calculateGrade() {
    // If any subject mark is below 35, the student is Fail
    for (int i = 0; i < marks.length; i++) {
      if (marks[i] < 35) {
        return 'Fail (Backlog)';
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

  // Display student details
  void displayResult() {
    print('\n========== Student Result ==========');
    print('Name: $name');
    print('Roll Number: $rollNumber');
    print('Subject Marks:');
    for (int i = 0; i < marks.length; i++) {
      print('  Subject ${i + 1}: ${marks[i]}');
    }
    print('Total Marks: ${calculateTotal()} / 500');
    print('Percentage: ${calculatePercentage().toStringAsFixed(2)}%');
    print('Grade: ${calculateGrade()}');
    print('====================================\n');
  }
}

// Simple asynchronous function simulating fetching data
Future<void> fetchStudentDataOnline() async {
  print('Fetching student record from database...');
  // Simulating 2 seconds delay
  await Future.delayed(Duration(seconds: 2));
  print('Student record fetched successfully!\n');
}

void main() async {
  print('=== Student Result Calculator (Console Demo) ===');

  // Demonstrate async simulation
  await fetchStudentDataOnline();

  // Accept student name
  stdout.write('Enter Student Name: ');
  String name = stdin.readLineSync() ?? 'Student';

  // Accept roll number
  stdout.write('Enter Roll Number: ');
  int rollNumber = int.tryParse(stdin.readLineSync() ?? '') ?? 1;

  // Accept marks for 5 subjects using a list and loop
  List<double> marks = [];
  for (int i = 1; i <= 5; i++) {
    stdout.write('Enter marks for Subject $i (out of 100): ');
    double mark = double.tryParse(stdin.readLineSync() ?? '') ?? 0.0;
    marks.add(mark);
  }

  // Create Student object
  Student student = Student(
    name: name,
    rollNumber: rollNumber,
    marks: marks,
  );

  // Display the result
  student.displayResult();
}

