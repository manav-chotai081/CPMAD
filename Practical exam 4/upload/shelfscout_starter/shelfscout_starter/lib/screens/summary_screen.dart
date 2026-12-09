import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Scrolling summary of the items built with slivers.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.items});

  final List<LocalItem> items;

  @override
  Widget build(BuildContext context) {
    final open = items.where((item) => !item.done).length;
    final done = items.length - open;
    final categories = <String>[];
    for (final item in items) {
      if (!categories.contains(item.category)) categories.add(item.category);
    }
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // >>> Q4B1 START
          // TODO (Q4-B): pinned SliverAppBar with the title Summary
          // <<< Q4B1 END
          // >>> Q4B2 START
          // TODO (Q4-B): SliverToBoxAdapter with the counts and the category chips
          // <<< Q4B2 END
          // >>> Q4B3 START
          // TODO (Q4-B): SliverList with one ListTile per item
          // <<< Q4B3 END
        ],
      ),
    );
  }
}
