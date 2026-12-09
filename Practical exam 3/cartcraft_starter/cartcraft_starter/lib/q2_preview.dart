import 'package:flutter/material.dart';

import 'widgets/price_tag.dart';

/// Preview for Q2.  Run with:  flutter run -t lib/q2_preview.dart
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: PriceTag(label: 'Cart total', value: '₹1,540', icon: Icons.shopping_cart),
        ),
      ),
    ),
  );
}
