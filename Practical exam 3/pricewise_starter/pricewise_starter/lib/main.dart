import 'package:flutter/material.dart';

// >>> Q4RI START
import 'screens/home_screen.dart';
// <<< Q4RI END

void main() {
  runApp(const PriceWiseApp());
}

/// Root widget: theme and routes of PriceWise.
class PriceWiseApp extends StatelessWidget {
  const PriceWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PriceWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      // >>> Q4R START
      home: const HomeScreen(),
      // <<< Q4R END
    );
  }
}
