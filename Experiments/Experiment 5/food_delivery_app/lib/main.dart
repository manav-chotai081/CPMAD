import 'package:flutter/material.dart';
import 'package:food_delivery_app/screens/food_category_screen.dart';
import 'package:food_delivery_app/screens/restaurant_screen.dart';
import 'package:food_delivery_app/screens/food_details_screen.dart';
import 'package:food_delivery_app/screens/cart_screen.dart';

void main() {
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const FoodCategoryScreen(),
        '/restaurant': (context) => const RestaurantScreen(),
        '/details': (context) => const FoodDetailsScreen(),
        '/cart': (context) => const CartScreen(),
      },
    );
  }
}
