import 'package:flutter/material.dart';
import 'package:student_portal_app/screens/portal_home_screen.dart';
import 'package:student_portal_app/screens/student_list_screen.dart';
import 'package:student_portal_app/screens/student_details_screen.dart';
import 'package:student_portal_app/screens/settings_screen.dart';

void main() {
  runApp(const StudentPortalApp());
}

class StudentPortalApp extends StatelessWidget {
  const StudentPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const PortalHomeScreen(),
        '/students': (context) => const StudentListScreen(),
        '/details': (context) => const StudentDetailsScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
