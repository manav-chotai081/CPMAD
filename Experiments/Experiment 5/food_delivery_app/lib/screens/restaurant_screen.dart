import 'package:flutter/material.dart';
import 'package:food_delivery_app/models/food_item.dart';

class RestaurantScreen extends StatelessWidget {
  const RestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryName = ModalRoute.of(context)!.settings.arguments as String;

    // Sample food items in this category
    final List<FoodItem> items = [
      FoodItem(
        id: '1',
        name: 'Farmhouse Margherita Pizza',
        price: 299.0,
        restaurant: 'Mario Italian Bistro',
        category: categoryName,
        description: 'Loaded with fresh tomatoes, mozzarella cheese, and sweet basil leaves.',
      ),
      FoodItem(
        id: '2',
        name: 'Spicy Paneer Tikka Pizza',
        price: 349.0,
        restaurant: 'Mario Italian Bistro',
        category: categoryName,
        description: 'Tandoori spiced paneer cubes, crisp capsicum, and red paprika.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            child: ListTile(
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${item.restaurant}\nRs. ${item.price.toStringAsFixed(0)}'),
              isThreeLine: true,
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // Pass FoodItem object forward to details screen
                Navigator.pushNamed(context, '/details', arguments: item);
              },
            ),
          );
        },
      ),
    );
  }
}

