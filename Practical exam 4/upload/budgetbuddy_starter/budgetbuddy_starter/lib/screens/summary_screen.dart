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
          const SliverAppBar(
            pinned: true,
            title: Text('Summary'),
          ),
          // <<< Q4B1 END
          // >>> Q4B2 START
          // TODO (Q4-B): SliverToBoxAdapter with the counts and the category chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$open open · $done done',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final category in categories)
                        Chip(label: Text(category)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // <<< Q4B2 END
          // >>> Q4B3 START
          // TODO (Q4-B): SliverList with one ListTile per item
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text(item.category),
                  trailing: Text('₹${item.unitPrice.toStringAsFixed(0)}'),
                );
              },
              childCount: items.length,
            ),
          ),
          // <<< Q4B3 END
        ],
      ),
    );
  }
}
