import 'package:flutter/material.dart';

// >>> Q3RI START
import 'screens/home_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/about_screen.dart';
import 'screens/main_shell.dart';
// <<< Q3RI END

void main() {
  runApp(const BudgetBuddyApp());
}

/// Root widget: theme and routes of BudgetBuddy.
class BudgetBuddyApp extends StatelessWidget {
  const BudgetBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BudgetBuddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      // >>> Q3R START
      routes: {
        '/': (context) => const MainShell(),
        '/about': (context) => const AboutScreen(),
        '/detail': (context) => const ItemDetailScreen(),
      },
      // <<< Q3R END
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  _count++;
                });
              },
            ),
          ],
        ),
        body: Center(child: Text('$_count')),
      ),
    );
  }
}
