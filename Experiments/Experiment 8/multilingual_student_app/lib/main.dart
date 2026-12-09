import 'package:flutter/material.dart';
import 'package:multilingual_student_app/screens/student_info_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MultilingualStudentApp());
}

class MultilingualStudentApp extends StatelessWidget {
  const MultilingualStudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multilingual Student App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const StudentInfoScreen(),
    );
  }
}
