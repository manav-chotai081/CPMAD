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
    // >>> Q3A2 START
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: const Center(child: Text('TODO (Q3-A): details, Switch and Save button')),
    );
    // <<< Q3A2 END
  }
}
