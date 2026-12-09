import 'package:flutter/material.dart';

// >>> Q3RI START
import 'screens/home_screen.dart';
// <<< Q3RI END

void main() {
  runApp(const ShelfScoutApp());
}

/// Root widget: theme and routes of ShelfScout.
class ShelfScoutApp extends StatelessWidget {
  const ShelfScoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShelfScout',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.purple, useMaterial3: true),
      // >>> Q3R START
      home: const HomeScreen(),
      // <<< Q3R END
    );
  }
}
