import 'package:flutter/material.dart';
import 'screens/shake_detector_screen.dart';

void main() {
  runApp(const ShakeDetectorApp());
}

class ShakeDetectorApp extends StatelessWidget {
  const ShakeDetectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shake Detector App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ShakeDetectorScreen(),
    );
  }
}
