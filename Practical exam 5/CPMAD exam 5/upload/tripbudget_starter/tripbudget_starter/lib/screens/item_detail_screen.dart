import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Details of one item; the item is passed as route argument and the
/// (changed) item is returned with Navigator.pop.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  LocalItem? _item;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_item == null) {
      _item = ModalRoute.of(context)!.settings.arguments as LocalItem;
      _done = _item!.done;
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = _item!;
    // >>> Q2A2 START
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${item.category}'),
            const SizedBox(height: 8),
            Text('Price: ₹${item.unitPrice.toStringAsFixed(0)}'),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Done'),
              value: _done,
              onChanged: (value) {
                setState(() {
                  _done = value;
                });
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  LocalItem(
                    name: item.name,
                    category: item.category,
                    unitPrice: item.unitPrice,
                    done: _done,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    // <<< Q2A2 END
  }
}
