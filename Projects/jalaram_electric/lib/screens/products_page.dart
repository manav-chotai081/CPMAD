import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('All Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, '/wishlist'),
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisExtent: 350,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: sampleProducts.length,
        itemBuilder: (context, index) {
          final product = sampleProducts[index];
          return ProductCard(
            product: product,
            title: product.title,
            imageUrl: product.imageUrl,
            badge: product.badge,
            rating: product.rating,
            reviews: product.reviews,
            boughtText: product.boughtText,
            price: product.price,
            mrp: product.mrp,
            discount: product.discount,
            deliveryText: product.deliveryText,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(product: product),
              ),
            ),
            onAddToCart: () async {
              final added = await addToCart(product);
              if (!context.mounted) return;
              if (!added) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Please sign in first'),
                    backgroundColor: Colors.red.shade700,
                    duration: const Duration(seconds: 2),
                  ),
                );
                Navigator.pushNamed(context, '/signin');
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${product.title} added to cart'),
                  backgroundColor: navyBlue,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
