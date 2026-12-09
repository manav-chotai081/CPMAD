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
          // >>> Q3B1 START
          // TODO (Q3-B): pinned SliverAppBar with the title Summary
          // <<< Q3B1 END
          // >>> Q3B2 START
          // TODO (Q3-B): SliverToBoxAdapter with the counts and the category chips
          // <<< Q3B2 END
          // >>> Q3B3 START
          // TODO (Q3-B): SliverList with one ListTile per item
          // <<< Q3B3 END
        ],
      ),
    );
  }
}
