import 'package:flutter/material.dart';

import 'widgets/price_badge.dart';

/// Preview for Q2.  Run with:  flutter run -t lib/q2_preview.dart
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: PriceBadge(title: 'Wishlist total', value: '₹7,046'),
        ),
      ),
    ),
  );
}
