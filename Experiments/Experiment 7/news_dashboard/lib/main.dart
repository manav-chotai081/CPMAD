import 'package:flutter/material.dart';
import 'package:news_dashboard/screens/news_dashboard_screen.dart';

void main() {
  runApp(const NewsDashboardApp());
}

class NewsDashboardApp extends StatelessWidget {
  const NewsDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const NewsDashboardScreen(),
    );
  }
}
