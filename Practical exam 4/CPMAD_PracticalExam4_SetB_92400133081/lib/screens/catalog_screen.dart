import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Catalogue of the items as a grid of cards.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, required this.items});

  final List<LocalItem> items;

  // >>> Q4A2 START
  Widget _buildCard(BuildContext context, LocalItem item) {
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
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '₹${item.unitPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: Text(
              item.category,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          if (item.done)
            const Positioned(
              left: 8,
              top: 8,
              child: Icon(
                Icons.check_circle,
                size: 20,
                color: Colors.green,
              ),
            ),
        ],
      ),
    );
  }
  // <<< Q4A2 END

  Widget _buildGrid() {
    // >>> Q4A1 START
    // TODO (Q4-A): GridView
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (context, index) => _buildCard(context, items[index]),
    );
    // <<< Q4A1 END
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: _buildGrid(),
    );
  }
}
