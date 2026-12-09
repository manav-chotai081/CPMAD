import 'package:flutter/material.dart';
import 'package:animated_counter_app/screens/animated_counter_screen.dart';

void main() {
  runApp(const AnimatedCounterApp());
}

class AnimatedCounterApp extends StatelessWidget {
  const AnimatedCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Counter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const AnimatedCounterScreen(),
    );
  }
}
