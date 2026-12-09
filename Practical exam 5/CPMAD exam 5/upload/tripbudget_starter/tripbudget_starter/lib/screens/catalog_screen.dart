import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Catalogue of the items as a grid of cards.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, required this.items});

  final List<LocalItem> items;

  // >>> Q3A2 START
  Widget _buildCard(LocalItem item) {
    return Card(
      child: Stack(
        children: [
          Center(
            child: Text(
              item.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '₹${item.unitPrice.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 8,
            child: Text(
              item.category,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          if (item.done)
            const Positioned(
              top: 8,
              left: 8,
              child: Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
  // <<< Q3A2 END

  Widget _buildGrid() {
    // >>> Q3A1 START
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildCard(items[index]),
    );
    // <<< Q3A1 END
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: _buildGrid(),
    );
  }
}
