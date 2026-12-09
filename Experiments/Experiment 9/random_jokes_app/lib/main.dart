import 'package:flutter/material.dart';
import 'screens/joke_screen.dart';

void main() {
  runApp(const RandomJokesApp());
}

class RandomJokesApp extends StatelessWidget {
  const RandomJokesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Random Jokes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const JokeScreen(),
    );
  }
}
