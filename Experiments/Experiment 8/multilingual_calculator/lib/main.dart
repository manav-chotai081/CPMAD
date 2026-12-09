import 'package:flutter/material.dart';
import 'package:multilingual_calculator/screens/calculator_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MultilingualCalculatorApp());
}

class MultilingualCalculatorApp extends StatelessWidget {
  const MultilingualCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multilingual Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}
