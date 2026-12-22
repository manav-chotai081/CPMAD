import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/shop_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

class RecentlyViewedPage extends StatelessWidget {
  const RecentlyViewedPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('recently_viewed')),
        actions: [
          IconButton(
            tooltip: 'Clear history',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              recentlyViewedProducts.value = [];
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: recentlyViewedProducts,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 64,
                      color: navyBlue.withValues(alpha: 0.4),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No recently viewed products yet.',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/products'),
                      child: const Text('Browse Products'),
                    ),
                  ],
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 900
                  ? 4
                  : constraints.maxWidth > 600
                  ? 3
                  : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.65,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final p = items[i];
                  return ProductCard(
                    product: p,
                    title: p.title,
                    imageUrl: p.imageUrl,
                    badge: p.badge,
                    rating: p.rating,
                    reviews: p.reviews,
                    boughtText: p.boughtText,
                    price: p.price,
                    mrp: p.mrp,
                    discount: p.discount,
                    deliveryText: p.deliveryText,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(product: p),
                      ),
                    ),
                    onAddToCart: () async {
                      final added = await addToCart(p);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            added
                                ? '${p.title} added to cart'
                                : 'Please sign in first',
                          ),
                          backgroundColor: added ? navyBlue : Colors.red.shade700,
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

