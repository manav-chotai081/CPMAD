import 'package:flutter/material.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  void _showAddProductDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final skuCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '20');
    String category = 'Wires & Cables';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Product', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Product Name')),
              const SizedBox(height: 8),
              TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'SKU')),
              const SizedBox(height: 8),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (₹)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Initial Stock'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final p = Product(
                id: 'prod_${DateTime.now().millisecondsSinceEpoch}',
                title: titleCtrl.text.trim(),
                category: category,
                sku: skuCtrl.text.trim().isEmpty ? 'JE-NEW' : skuCtrl.text.trim(),
                imageUrl: '',
                images: const [],
                rating: 4.5,
                reviews: '0',
                boughtText: 'New arrival',
                price: '₹${priceCtrl.text.trim()}',
                mrp: '₹${priceCtrl.text.trim()}',
                discount: '0%',
                deliveryText: 'FREE delivery Tomorrow',
                description: 'Added via Jalaram Admin Panel.',
                stockQty: int.tryParse(stockCtrl.text.trim()) ?? 10,
              );
              adminSaveProduct(p);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Products', style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
                Text('Manage catalogue pricing and stock levels.'),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddProductDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ValueListenableBuilder<List<Product>>(
            valueListenable: catalogProducts,
            builder: (context, products, _) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                ),
                child: ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
                  itemBuilder: (context, index) {
                    final p = products[index];
                    return ListTile(
                      title: Text(p.title, style: const TextStyle(color: navyBlue, fontWeight: FontWeight.w600)),
                      subtitle: Text('SKU: ${p.sku} • ${p.category} • ${p.price} • Stock: ${p.stockQty}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Decrease stock',
                            icon: const Icon(Icons.remove_circle_outline, color: navyBlue),
                            onPressed: () => adminAdjustStock(
                              productId: p.id,
                              delta: -1,
                              reason: 'Admin adjustment',
                            ),
                          ),
                          IconButton(
                            tooltip: 'Increase stock',
                            icon: const Icon(Icons.add_circle_outline, color: navyBlue),
                            onPressed: () => adminAdjustStock(
                              productId: p.id,
                              delta: 5,
                              reason: 'Restock +5',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

