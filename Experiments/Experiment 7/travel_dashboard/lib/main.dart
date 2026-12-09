import 'package:flutter/material.dart';
import 'package:travel_dashboard/screens/travel_dashboard_screen.dart';

void main() {
  runApp(const TravelDashboardApp());
}

class TravelDashboardApp extends StatelessWidget {
  const TravelDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TravelDashboardScreen(),
    );
  }
}
