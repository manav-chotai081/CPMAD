import 'package:flutter/material.dart';

import '../data/sample_items.dart';
import '../logic/cart_logic.dart';
import '../models/local_item.dart';
import '../widgets/item_tile.dart';
import '../widgets/summary_banner.dart';
// >>> Q4A2I START
import 'add_item_screen.dart';
// <<< Q4A2I END
import 'preferences_screen.dart';
import 'products_screen.dart';

/// Main screen: banner, summary line and the list of items.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<LocalItem> items = sampleItems();

  // ---------------------------------------------------------------- state
  // >>> Q2C START
  void _increase(LocalItem item) {
    item.count++;
  }

  void _decrease(LocalItem item) {
    setState(() => item.count--);
  }
  // <<< Q2C END

  // ----------------------------------------------------------- navigation
  Future<void> _openAddScreen() async {
    // >>> Q4A2 START
    final result = await Navigator.push(
      context,
      MaterialPageRoute<LocalItem>(builder: (_) => const AddItemScreen()),
    );
    // <<< Q4A2 END
    if (result is LocalItem) setState(() => items.add(result));
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget? _buildDrawer() {
    // >>> Q4B1 START
    return null; // TODO (Q4-B): build the Drawer here
    // <<< Q4B1 END
  }

  // ----------------------------------------------------------------- view
  String _infoText() {
    final subtotal = cartSubtotal(items);
    return 'Subtotal ₹${subtotal.toStringAsFixed(0)} · '
        'Discount ${discountPercent(subtotal)}% · '
        'Delivery ₹${deliveryFee(subtotal).toStringAsFixed(0)}';
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('CartCraft'),
      actions: [
        IconButton(
          icon: const Icon(Icons.tune),
          tooltip: 'Preferences',
          onPressed: () => _open(const PreferencesScreen()),
        ),
        IconButton(
          icon: const Icon(Icons.storefront),
          tooltip: 'Products',
          onPressed: () => _open(const ProductsScreen()),
        ),
      ],
    );
  }

  Widget _buildList() {
    return ListView(
      children: [
        for (final item in items)
          ItemTile(
            item: item,
            onIncrease: () => _increase(item),
            onDecrease: () => _decrease(item),
            // >>> Q4B2 START
            // TODO (Q4-B): open '/detail' and pass the item as argument
            // <<< Q4B2 END
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            const SummaryBanner(
              title: 'Welcome to CartCraft!',
              subtitle: 'Fill your cart, save more!',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_infoText(), key: const Key('infoText')),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}
