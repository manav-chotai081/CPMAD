import 'package:flutter/material.dart';
import 'package:number_checker/screens/number_checker_screen.dart';

void main() {
  runApp(const NumberCheckerApp());
}

class NumberCheckerApp extends StatelessWidget {
  const NumberCheckerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Property Checker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const NumberCheckerScreen(),
    );
  }
}
