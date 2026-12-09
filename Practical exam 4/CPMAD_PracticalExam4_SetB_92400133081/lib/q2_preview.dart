import 'package:flutter/material.dart';

import 'widgets/amount_card.dart';

/// Preview for Q2.  Run with:  flutter run -t lib/q2_preview.dart
void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: AmountCard(label: 'This month', value: '₹6,689', icon: Icons.account_balance_wallet),
        ),
      ),
    ),
  );
}
