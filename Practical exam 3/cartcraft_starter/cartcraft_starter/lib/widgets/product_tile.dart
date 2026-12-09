import 'package:flutter/material.dart';

import '../models/product.dart';

/// One row of a product list (title, category and price).
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final letter =
        product.title.isEmpty ? '?' : product.title[0].toUpperCase();
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Text(letter)),
      title: Text(product.title),
      subtitle: Text('${product.category} · \$${product.price.toStringAsFixed(2)}'),
      trailing: const Icon(Icons.edit_outlined),
    );
  }
}
