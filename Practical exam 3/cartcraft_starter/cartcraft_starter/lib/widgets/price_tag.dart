import 'package:flutter/material.dart';

/// Small statistic card (icon, big value and a caption).
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    Card(
      elevation: '3',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: Colors.indigo),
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
