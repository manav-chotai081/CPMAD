import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  static const List<Map<String, String>> _items = [
    {
      'title': 'Festive Offer: 10% OFF',
      'body': 'Use code JALARAM10 on orders above ₹500.',
      'time': '2h ago',
    },
    {
      'title': 'Free Delivery Available',
      'body': 'Get free delivery on all orders ₹999 and above.',
      'time': '1d ago',
    },
    {
      'title': 'Welcome to Jalaram Electric',
      'body': 'Browse ISI-certified wires, switches, and lighting.',
      'time': '3d ago',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final n = _items[index];
          return Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: navyBlue,
                child: Icon(Icons.notifications_none, color: Colors.white),
              ),
              title: Text(
                n['title']!,
                style: const TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                n['body']!,
                style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
              ),
              trailing: Text(
                n['time']!,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          );
        },
      ),
    );
  }
}
