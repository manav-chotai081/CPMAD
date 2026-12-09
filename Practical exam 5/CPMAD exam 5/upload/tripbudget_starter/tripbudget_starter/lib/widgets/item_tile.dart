import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// One row of the list: checkbox, name, category and price.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onTap,
  });

  final LocalItem item;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          key: Key('check_${item.name}'),
          value: item.done,
          onChanged: onChanged,
        ),
        title: Text(
          item.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${item.category} · ₹${item.unitPrice.toStringAsFixed(0)}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
