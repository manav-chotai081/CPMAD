import 'package:flutter/material.dart';

import '../data/sample_items.dart';
import '../models/local_item.dart';
import '../widgets/item_tile.dart';
import 'catalog_screen.dart';
import 'products_screen.dart';
import 'summary_screen.dart';

/// Main screen: filter chips, summary line and the list of items.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<LocalItem> items = sampleItems();
  String _filter = 'All';

  // ---------------------------------------------------------------- state
  // >>> Q2C START
  void _toggleDone(LocalItem item, bool? value) {
    setState(() {
      item.done = value ?? false;
    });
  }

  List<LocalItem> get _visibleItems {
    switch (_filter) {
      case 'Open':
        return items.where((item) => !item.done).toList();
      case 'Done':
        return items.where((item) => item.done).toList();
      default:
        return List<LocalItem>.of(items);
    }
  }
  // <<< Q2C END

  // ----------------------------------------------------------- navigation
  Future<void> _openDetail(LocalItem item) async {
    // >>> Q3A1 START
    // TODO (Q3-A): open '/detail' with the item as argument and wait for the result
    final Object? result = await Navigator.pushNamed(
      context,
      '/detail',
      arguments: item,
    );
    // <<< Q3A1 END
    if (!mounted || result is! LocalItem) return;
    setState(() {
      final index = items.indexWhere((e) => e.name == result.name);
      if (index >= 0) items[index] = result;
    });
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  // ----------------------------------------------------------------- view
  String _infoText() {
    final open = items.where((item) => !item.done).length;
    final total = items.fold<double>(0, (sum, item) => sum + item.unitPrice);
    return '$open open · ${items.length - open} done · ₹${total.toStringAsFixed(0)}';
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('BudgetBuddy'),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'About',
          onPressed: () => Navigator.pushNamed(context, '/about'),
        ),
        IconButton(
          icon: const Icon(Icons.grid_view),
          tooltip: 'Catalogue',
          onPressed: () => _open(CatalogScreen(items: items)),
        ),
        IconButton(
          icon: const Icon(Icons.view_agenda),
          tooltip: 'Summary',
          onPressed: () => _open(SummaryScreen(items: items)),
        ),
        IconButton(
          icon: const Icon(Icons.storefront),
          tooltip: 'Products',
          onPressed: () => _open(const ProductsScreen()),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          for (final label in ['All', 'Open', 'Done'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: Key('chip_$label'),
                label: Text(label),
                selected: _filter == label,
                onSelected: (_) => setState(() => _filter = label),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildFilters(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(_infoText(), key: const Key('infoText')),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final item in _visibleItems)
                    ItemTile(
                      item: item,
                      onChanged: (value) => _toggleDone(item, value),
                      onTap: () => _openDetail(item),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
