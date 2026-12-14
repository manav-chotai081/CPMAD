import 'package:flutter/material.dart';

class AdminReviewsPage extends StatelessWidget {
  const AdminReviewsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  static const List<Map<String, String>> _reviews = [
    {'user': 'Rajesh Patel', 'product': 'Havells Copper Wire 90m', 'rating': '5 ★', 'status': 'Approved'},
    {'user': 'Neha Shah', 'product': 'Anchor Switchboard 6A', 'rating': '4 ★', 'status': 'Approved'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Reviews', style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
        Text('Moderate verified customer reviews.', style: TextStyle(color: navyBlue.withValues(alpha: 0.7))),
        const SizedBox(height: 20),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
            ),
            child: ListView.separated(
              itemCount: _reviews.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
              itemBuilder: (context, index) {
                final r = _reviews[index];
                return ListTile(
                  title: Text('${r['product']} • ${r['rating']}',
                      style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                  subtitle: Text('By ${r['user']}'),
                  trailing: Text(r['status']!,
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

