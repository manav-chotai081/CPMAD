import 'package:flutter/material.dart';
import 'state/food_cart_state.dart';
import 'screens/food_menu_screen.dart';

void main() {
  runApp(const FoodOrderingCartApp());
}

class FoodOrderingCartApp extends StatefulWidget {
  final FoodCartState? state;

  const FoodOrderingCartApp({super.key, this.state});

  @override
  State<FoodOrderingCartApp> createState() => _FoodOrderingCartAppState();
}

class _FoodOrderingCartAppState extends State<FoodOrderingCartApp> {
  late FoodCartState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? FoodCartState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Ordering Cart App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: FoodMenuScreen(state: _state),
    );
  }
}
