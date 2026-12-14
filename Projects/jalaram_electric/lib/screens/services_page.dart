import 'package:flutter/material.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  static const List<Map<String, String>> _services = [
    {
      'title': 'Home & Office Wiring',
      'desc': 'Complete new wiring and rewiring solutions.',
    },
    {
      'title': 'Switchboard Installation',
      'desc': 'Modular switchboard fitting and upgrades.',
    },
    {
      'title': 'Fan & Light Fitting',
      'desc': 'Ceiling fans, LEDs, and chandelier installation.',
    },
    {
      'title': 'Fault & MCB Repair',
      'desc': 'Quick troubleshooting for short circuits and trips.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Services')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _services.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = _services[index];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: navyBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: navyBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.build_outlined, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service['title']!,
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service['desc']!,
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.75),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
