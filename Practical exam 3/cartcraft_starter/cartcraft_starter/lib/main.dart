import 'package:flutter/material.dart';

// >>> Q4RI START
import 'screens/home_screen.dart';
// <<< Q4RI END

void main() {
  runApp(const CartCraftApp());
}

/// Root widget: theme and routes of CartCraft.
class CartCraftApp extends StatelessWidget {
  const CartCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CartCraft',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      // >>> Q4R START
      home: const HomeScreen(),
      // <<< Q4R END
    );
  }
}
