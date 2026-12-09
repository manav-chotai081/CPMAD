import 'package:flutter/material.dart';

/// Small statistic card (icon, big value and a caption).
class AmountCard extends StatelessWidget {
  const AmountCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  // FIX1: Add the missing semicolon.
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // FIX1: Return the Card widget from build.
    return Card(
      // FIX1: Use a number for the card elevation.
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: Colors.green),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
