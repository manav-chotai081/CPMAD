import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Catalogue of the items as a grid of cards.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, required this.items});

  final List<LocalItem> items;

  // >>> Q4A2 START
  Widget _buildCard(LocalItem item) {
    return Card(child: Center(child: Text(item.name)));
  }
  // <<< Q4A2 END

  Widget _buildGrid() {
    // >>> Q4A1 START
    return const Center(child: Text('TODO (Q4-A): GridView'));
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
