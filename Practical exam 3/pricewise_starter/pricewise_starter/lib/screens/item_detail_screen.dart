import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Details of one item; the item is passed as route argument.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as LocalItem;
    // >>> Q4B3 START
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: const Center(child: Text('TODO (Q4-B): tabs')),
    );
    // <<< Q4B3 END
  }
}
