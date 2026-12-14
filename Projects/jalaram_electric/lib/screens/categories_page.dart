import 'package:flutter/material.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Wires & Cables', 'icon': Icons.cable},
    {'name': 'Switches', 'icon': Icons.toggle_on_outlined},
    {'name': 'Sockets', 'icon': Icons.power_outlined},
    {'name': 'Lighting', 'icon': Icons.lightbulb_outline},
    {'name': 'Appliances & Fans', 'icon': Icons.wind_power},
    {'name': 'Protection (MCB)', 'icon': Icons.security},
    {'name': 'Electrical Tools', 'icon': Icons.handyman_outlined},
    {'name': 'Conduits', 'icon': Icons.linear_scale},
    {'name': 'Accessories', 'icon': Icons.electrical_services},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('All Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 190,
          mainAxisExtent: 130,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return InkWell(
            onTap: () => Navigator.pushNamed(context, '/products'),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: navyBlue.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: navyBlue,
                    child: Icon(cat['icon'] as IconData, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cat['name'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
