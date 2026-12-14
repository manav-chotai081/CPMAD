import 'package:flutter/material.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  static const Color navyBlue = Color(0xFF001F54);
  final _queryCtrl = TextEditingController();

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(
              color: navyBlue,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const ExpansionTile(
            title: Text(
              'How do I track my order?',
              style: TextStyle(color: navyBlue),
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Go to My Orders → select your order → tap Track Order.',
                ),
              ),
            ],
          ),
          const ExpansionTile(
            title: Text(
              'What is the return policy?',
              style: TextStyle(color: navyBlue),
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Unused electrical items in original packaging can be returned within 7 days.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Submit a Query / Complaint',
            style: TextStyle(
              color: navyBlue,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _queryCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Describe your issue or order ID',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: () {
                if (_queryCtrl.text.trim().isEmpty) return;
                _queryCtrl.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Support ticket submitted! Status: Open'),
                    backgroundColor: navyBlue,
                  ),
                );
              },
              child: const Text('Submit Support Request'),
            ),
          ),
        ],
      ),
    );
  }
}
