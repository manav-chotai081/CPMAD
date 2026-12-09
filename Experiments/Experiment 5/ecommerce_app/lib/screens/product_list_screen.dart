import 'package:flutter/material.dart';
import 'package:ecommerce_app/models/product.dart';

// Sample product list
const List<Product> sampleProducts = [
  Product(
    id: '1',
    name: 'Wireless Headphones',
    price: 2499.0,
    category: 'Electronics',
    description: 'High-quality sound with deep bass and 20 hours battery life.',
    icon: Icons.headphones,
  ),
  Product(
    id: '2',
    name: 'Smart Watch',
    price: 3999.0,
    category: 'Electronics',
    description: 'Fitness tracking, heart rate monitor, and notifications.',
    icon: Icons.watch,
  ),
  Product(
    id: '3',
    name: 'Denim Jacket',
    price: 1899.0,
    category: 'Fashion',
    description: 'Classic denim jacket with comfortable stretch fabric.',
    icon: Icons.checkroom,
  ),
  Product(
    id: '4',
    name: 'Running Shoes',
    price: 2999.0,
    category: 'Fashion',
    description: 'Lightweight running shoes with superior cushioning.',
    icon: Icons.directions_run,
  ),
  Product(
    id: '5',
    name: 'Flutter for Beginners',
    price: 799.0,
    category: 'Books',
    description: 'Complete hands-on guide to cross-platform mobile app development.',
    icon: Icons.menu_book,
  ),
  Product(
    id: '6',
    name: 'Dart Programming Guide',
    price: 599.0,
    category: 'Books',
    description: 'Master Dart fundamentals, object-oriented concepts, and async coding.',
    icon: Icons.book,
  ),
];

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController manages TabBar and TabBarView state
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Product Catalog'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Electronics', icon: Icon(Icons.devices)),
              Tab(text: 'Fashion', icon: Icon(Icons.shopping_bag)),
              Tab(text: 'Books', icon: Icon(Icons.library_books)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCategoryList(context, 'Electronics'),
            _buildCategoryList(context, 'Fashion'),
            _buildCategoryList(context, 'Books'),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, String category) {
    List<Product> filtered = sampleProducts.where((p) => p.category == category).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final product = filtered[index];
        // GestureDetector to demonstrate gesture interactions (tap / double tap)
        return GestureDetector(
          onTap: () {
            // Navigate using named routes and pass Product as route argument
            Navigator.pushNamed(
              context,
              '/details',
              arguments: product,
            );
          },
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            elevation: 2,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Icon(product.icon, color: Colors.teal),
              ),
              title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(product.category),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rs. ${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.teal),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

