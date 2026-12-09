import 'package:flutter/material.dart';
import 'package:animated_loader_app/screens/custom_animated_loader_screen.dart';

void main() {
  runApp(const AnimatedLoaderApp());
}

class AnimatedLoaderApp extends StatelessWidget {
  const AnimatedLoaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Loader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CustomAnimatedLoaderScreen(),
    );
  }
}
