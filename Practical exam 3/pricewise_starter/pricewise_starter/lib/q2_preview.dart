import 'package:flutter/material.dart';

import 'widgets/deal_card.dart';

/// Preview for Q2.  Run with:  flutter run -t lib/q2_preview.dart
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: DealCard(title: 'You save', value: '₹250'),
        ),
      ),
    ),
  );
}
