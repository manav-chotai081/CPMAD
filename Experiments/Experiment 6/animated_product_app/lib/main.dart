import 'package:flutter/material.dart';
import 'package:animated_product_app/screens/animated_catalogue_screen.dart';

void main() {
  runApp(const AnimatedProductApp());
}

class AnimatedProductApp extends StatelessWidget {
  const AnimatedProductApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Product Catalogue',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: const AnimatedCatalogueScreen(),
    );
  }
}
