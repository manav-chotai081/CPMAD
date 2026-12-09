import 'package:flutter/material.dart';

import '../data/sample_items.dart';
import '../models/local_item.dart';
import '../services/item_storage.dart';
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
  final ItemStorage _storage = ItemStorage();
  final List<LocalItem> items = sampleItems();
  String _filter = 'All';

  // ---------------------------------------------------------- persistence
  // >>> Q2B2 START
  @override
  void initState() {
    super.initState();
    // TODO (Q2-B): start loading the saved state here
    _load();
  }

  Future<void> _load() async {
    // TODO (Q2-B): loadDone, then refresh the screen
    await _storage.loadDone(items);
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _persist() async {
    // TODO (Q2-B): saveDone
    await _storage.saveDone(items);
  }
  // <<< Q2B2 END

  // ---------------------------------------------------------------- state
  // >>> Q1B START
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
  // <<< Q1B END

  // ----------------------------------------------------------- navigation
  Future<void> _openDetail(LocalItem item) async {
    // >>> Q2A1 START
    // TODO (Q2-A): open '/detail' with the item as argument and wait for the result
    final Object? result = await Navigator.pushNamed(
      context,
      '/detail',
      arguments: item,
    );
    // <<< Q2A1 END
    if (!mounted || result is! LocalItem) return;
    setState(() {
      final index = items.indexWhere((e) => e.name == result.name);
      if (index >= 0) items[index] = result;
    });
    _persist();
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
      title: const Text('TripBudget'),
      actions: [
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
                      onChanged: (value) {
                        _toggleDone(item, value);
                        _persist();
                      },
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
