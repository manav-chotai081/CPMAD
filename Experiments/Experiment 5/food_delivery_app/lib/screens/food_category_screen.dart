import 'package:flutter/material.dart';

class FoodCategoryScreen extends StatelessWidget {
  const FoodCategoryScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {'name': 'Pizza & Italian', 'icon': Icons.local_pizza, 'count': '5 Restaurants'},
    {'name': 'Burgers & Fast Food', 'icon': Icons.lunch_dining, 'count': '8 Restaurants'},
    {'name': 'South Indian', 'icon': Icons.ramen_dining, 'count': '4 Restaurants'},
    {'name': 'Desserts & Shakes', 'icon': Icons.icecream, 'count': '6 Restaurants'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Categories'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.deepOrange.shade100,
                child: Icon(cat['icon'] as IconData, color: Colors.deepOrange),
              ),
              title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(cat['count']),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Navigate to restaurant screen with category name
                Navigator.pushNamed(context, '/restaurant', arguments: cat['name']);
              },
            ),
          );
        },
      ),
    );
  }
}

