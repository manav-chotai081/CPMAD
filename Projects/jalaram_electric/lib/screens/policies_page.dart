import 'package:flutter/material.dart';

class PoliciesPage extends StatelessWidget {
  const PoliciesPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  static const List<Map<String, String>> _policies = [
    {
      'title': 'Privacy Policy',
      'body':
          'Your personal data is encrypted and used only for order fulfillment.',
    },
    {
      'title': 'Terms & Conditions',
      'body':
          'All purchases are subject to standard shop terms and GST billing.',
    },
    {
      'title': 'Shipping Policy',
      'body':
          'Free delivery on orders ₹999+. Standard delivery within 1–3 business days.',
    },
    {
      'title': 'Cancellation & Returns',
      'body':
          'Orders can be cancelled before dispatch. 7-day return on unused items.',
    },
    {
      'title': 'Warranty Policy',
      'body':
          'Manufacturer warranty applies as per brand terms on all electricals.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Policies')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _policies
            .map(
              (p) => ExpansionTile(
                title: Text(
                  p['title']!,
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      p['body']!,
                      style: TextStyle(color: navyBlue.withValues(alpha: 0.8)),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
