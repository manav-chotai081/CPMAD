import 'package:flutter/material.dart';
import 'screens/polling_screen.dart';

void main() {
  runApp(const RealtimePollingApp());
}

class RealtimePollingApp extends StatelessWidget {
  const RealtimePollingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Real-Time Polling App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const PollingScreen(),
    );
  }
}
