import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_api.dart';
import '../widgets/product_tile.dart';

/// Product list loaded from the web API; products can be added and edited.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.api});

  final ProductApi? api;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final ProductApi _api = widget.api ?? ProductApi();
  List<Product> _products = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // >>> Q5L START
  Future<void> _load() async {
    // TODO (Q5): loading / error / loaded states
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final products = await _api.fetchProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load products';
      });
    }
  }
  // <<< Q5L END

  // >>> Q5A START
  Future<void> _add() async {
    // TODO (Q5-A): _askProduct(), addProduct, insert at the top, SnackBar
    final product = await _askProduct();
    if (product == null) return;
    try {
      final saved = await _api.addProduct(product);
      if (!mounted) return;
      setState(() {
        _products.insert(0, saved);
      });
      _showMessage('Saved ${saved.title}');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not save product');
    }
  }
  // <<< Q5A END

  // >>> Q5B START
  Future<void> _edit(Product product) async {
    // TODO (Q5-B): _askProduct(product), updateProduct, replace by id, SnackBar
    final changed = await _askProduct(product);
    if (changed == null) return;
    try {
      final saved = await _api.updateProduct(changed);
      if (!mounted) return;
      setState(() {
        final index =
            _products.indexWhere((item) => item.id == saved.id);
        if (index >= 0) {
          _products[index] = saved;
        }
      });
      _showMessage('Saved ${saved.title}');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not save product');
    }
  }
  // <<< Q5B END

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Dialog with title, price and category (no image). Returns the product
  /// when Save is pressed with a title and a valid price, otherwise null.
  Future<Product?> _askProduct([Product? existing]) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final priceCtrl = TextEditingController(
      text: existing == null ? '' : existing.price.toString(),
    );
    final categoryCtrl = TextEditingController(text: existing?.category ?? '');
    return showDialog<Product>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add product' : 'Edit product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('titleField'),
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              key: const Key('priceField'),
              controller: priceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Price'),
            ),
            TextField(
              key: const Key('categoryField'),
              controller: categoryCtrl,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim());
              if (title.isEmpty || price == null) return;
              Navigator.pop(
                ctx,
                Product(
                  id: existing?.id,
                  title: title,
                  description: existing?.description ?? '',
                  category: categoryCtrl.text.trim(),
                  price: price,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) => ProductTile(
        product: _products[index],
        onTap: () => _edit(_products[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add product',
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}
