import 'package:flutter/material.dart';
import 'package:animated_product_app/models/product_item.dart';
import 'package:animated_product_app/screens/animated_product_details_screen.dart';
import 'package:animated_product_app/utils/page_transition.dart';

class AnimatedCatalogueScreen extends StatefulWidget {
  const AnimatedCatalogueScreen({super.key});

  @override
  State<AnimatedCatalogueScreen> createState() => _AnimatedCatalogueScreenState();
}

class _AnimatedCatalogueScreenState extends State<AnimatedCatalogueScreen> {
  int? selectedCardIndex;

  final List<ProductItem> products = const [
    ProductItem(
      id: '1',
      title: 'Gaming Laptop',
      price: 65999.0,
      description: 'High-performance processor, RTX Graphics, and 144Hz IPS display.',
      icon: Icons.laptop,
    ),
    ProductItem(
      id: '2',
      title: 'Wireless Earbuds',
      price: 2999.0,
      description: 'Active Noise Cancellation and ultra-long 30h battery life.',
      icon: Icons.earbuds,
    ),
    ProductItem(
      id: '3',
      title: 'Digital Camera',
      price: 42999.0,
      description: '4K video recording, 24MP sensor, and dual-lens kit.',
      icon: Icons.camera_alt,
    ),
    ProductItem(
      id: '4',
      title: 'Smart Fitness Band',
      price: 1999.0,
      description: 'Heart rate tracking, SpO2 sensor, and step counter.',
      icon: Icons.fitness_center,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated Product Catalogue'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          final isSelected = selectedCardIndex == index;

          return Card(
            elevation: isSelected ? 4 : 1,
            margin: const EdgeInsets.symmetric(vertical: 6.0),
            child: InkWell(
              key: Key('productCard_$index'),
              onTap: () {
                setState(() {
                  selectedCardIndex = isSelected ? null : index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(12.0),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.purple.shade50 : Colors.white,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(
                    color: isSelected ? Colors.purple : Colors.transparent,
                    width: isSelected ? 2.0 : 0.0,
                  ),
                ),
                child: Row(
                  children: [
                    // Hero animation widget
                    Hero(
                      tag: 'product_hero_${product.id}',
                      child: Container(
                        width: 55,
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.purple.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(product.icon, color: Colors.purple, size: 28),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.purple.shade900 : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rs. ${product.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.purple,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(height: 6),
                            const Text(
                              'Selected • Tap forward to view',
                              key: Key('selectedLabel'),
                              style: TextStyle(fontSize: 12, color: Colors.purple, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      key: Key('detailsButton_$index'),
                      icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                      onPressed: () {
                        Navigator.push(
                          context,
                          createCustomRoute(AnimatedProductDetailsScreen(product: product)),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
