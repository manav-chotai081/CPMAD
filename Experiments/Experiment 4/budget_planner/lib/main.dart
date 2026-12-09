import 'package:flutter/material.dart';
import 'package:budget_planner/screens/budget_planner_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BudgetPlannerApp());
}

class BudgetPlannerApp extends StatelessWidget {
  const BudgetPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Budget Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const BudgetPlannerScreen(),
    );
  }
}
