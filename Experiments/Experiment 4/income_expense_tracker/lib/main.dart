import 'package:flutter/material.dart';
import 'package:income_expense_tracker/screens/income_expense_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IncomeExpenseApp());
}

class IncomeExpenseApp extends StatelessWidget {
  const IncomeExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Income & Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const IncomeExpenseScreen(),
    );
  }
}
