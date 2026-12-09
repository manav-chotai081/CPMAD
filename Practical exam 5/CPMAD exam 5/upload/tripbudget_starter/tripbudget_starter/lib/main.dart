// Name :- Manav Chotai
// Enrollment Number :- 92400133081
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
// >>> Q2RI START
import 'screens/item_detail_screen.dart';
// <<< Q2RI END

void main() {
  runApp(const TripBudgetApp());
}

/// Root widget: theme and routes of TripBudget.
class TripBudgetApp extends StatelessWidget {
  const TripBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TripBudget',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const HomeScreen(),
      // >>> Q2R START
      routes: {
        '/detail': (context) => const ItemDetailScreen(),
      },
      // <<< Q2R END
    );
  }
}
