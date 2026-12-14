import 'package:flutter/material.dart';

class ProductReviewsPage extends StatefulWidget {
  const ProductReviewsPage({super.key});

  @override
  State<ProductReviewsPage> createState() => _ProductReviewsPageState();
}

class _ProductReviewsPageState extends State<ProductReviewsPage> {
  static const Color navyBlue = Color(0xFF001F54);
  final _reviewCtrl = TextEditingController();
  final List<Map<String, String>> _reviews = [
    {
      'user': 'Rajesh Patel',
      'rating': '5 ★',
      'comment': 'Genuine Havells copper wire, fast delivery.',
    },
    {
      'user': 'Neha Shah',
      'rating': '4 ★',
      'comment': 'Good quality switches and clean packaging.',
    },
  ];

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Product Reviews')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._reviews.map(
            (r) => Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
              ),
              child: ListTile(
                title: Text(
                  '${r['user']} • ${r['rating']} (Verified)',
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(r['comment']!),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reviewCtrl,
            decoration: const InputDecoration(labelText: 'Write a review'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              if (_reviewCtrl.text.trim().isEmpty) return;
              setState(() {
                _reviews.insert(0, {
                  'user': 'You',
                  'rating': '5 ★',
                  'comment': _reviewCtrl.text.trim(),
                });
                _reviewCtrl.clear();
              });
            },
            child: const Text('Submit Review'),
          ),
        ],
      ),
    );
  }
}
