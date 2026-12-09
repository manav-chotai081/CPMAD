import 'package:flutter/material.dart';
import 'screens/location_logger_screen.dart';

void main() {
  runApp(const LocationLoggerApp());
}

class LocationLoggerApp extends StatelessWidget {
  const LocationLoggerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Location Logger App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LocationLoggerScreen(),
    );
  }
}
