import 'package:flutter/material.dart';

import '../logic/cart_logic.dart';
import '../models/local_item.dart';

/// One row of the list: icon, name, status text and the - / + buttons.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    this.onTap,
  });

  final LocalItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.shopping_cart, color: Colors.amber),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('₹${item.unitPrice.toStringAsFixed(0)} × ${item.count} = ₹${lineTotal(item.unitPrice, item.count).toStringAsFixed(0)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              key: Key('dec_${item.name}'),
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: onDecrease,
            ),
            Text('${item.count}', key: Key('count_${item.name}')),
            IconButton(
              key: Key('inc_${item.name}'),
              icon: const Icon(Icons.add_circle_outline),
              onPressed: onIncrease,
            ),
          ],
        ),
      ),
    );
  }
}
