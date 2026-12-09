import 'package:flutter/material.dart';
import 'screens/post_comments_screen.dart';

void main() {
  runApp(const RealtimeCommentsApp());
}

class RealtimeCommentsApp extends StatelessWidget {
  const RealtimeCommentsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Realtime Comments App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PostCommentsScreen(),
    );
  }
}
