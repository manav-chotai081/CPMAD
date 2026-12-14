import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';
import 'product_detail_page.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  Future<void> _handleAddToCart(BuildContext context, Product product) async {
    final added = await addToCart(product);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? '${product.title} added to cart' : 'Unable to add item to cart',
        ),
        backgroundColor: added ? navyBlue : Colors.red.shade700,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('My Wishlist')),
      body: ValueListenableBuilder<bool>(
        valueListenable: isLoggedIn,
        builder: (context, loggedIn, _) {
          if (!loggedIn) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 72,
                      color: navyBlue.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sign in required',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please sign in or sign up to view your wishlist.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/signin'),
                      child: const Text('Sign In / Up'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ValueListenableBuilder<List<Product>>(
            valueListenable: wishlistItems,
            builder: (context, items, _) {
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 72,
                          color: navyBlue.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your wishlist is empty',
                          style: TextStyle(
                            color: navyBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the heart icon on any product to save it here.',
                          style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/products'),
                          child: const Text('Explore Products'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'My Wishlist',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: navyBlue,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 28),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth >= 640;
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: navyBlue.withValues(alpha: 0.18)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  if (isWide)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: navyBlue.withValues(alpha: 0.05),
                                        border: Border(
                                          bottom: BorderSide(color: navyBlue.withValues(alpha: 0.15)),
                                        ),
                                      ),
                                      child: const Row(
                                        children: [
                                          SizedBox(width: 40),
                                          SizedBox(width: 72),
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              'PRODUCT NAME',
                                              style: TextStyle(
                                                color: navyBlue,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              'UNIT PRICE',
                                              style: TextStyle(
                                                color: navyBlue,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(
                                              'STOCK STATUS',
                                              style: TextStyle(
                                                color: navyBlue,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.6,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 140),
                                        ],
                                      ),
                                    ),
                                  ...items.map(
                                    (product) => isWide
                                        ? _WideWishlistRow(
                                            product: product,
                                            onRemove: () => toggleWishlist(product),
                                            onAddToCart: () => _handleAddToCart(context, product),
                                          )
                                        : _CompactWishlistRow(
                                            product: product,
                                            onRemove: () => toggleWishlist(product),
                                            onAddToCart: () => _handleAddToCart(context, product),
                                          ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Wishlist link copied to clipboard!'),
                                    backgroundColor: navyBlue,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.share_outlined, size: 18, color: navyBlue),
                              label: const Text(
                                'Share this wishlist',
                                style: TextStyle(color: navyBlue, fontWeight: FontWeight.w500),
                              ),
                            ),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: navyBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: () => Navigator.pushNamed(context, '/cart'),
                                child: const Text(
                                  'VIEW CART',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _WideWishlistRow extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;

  const _WideWishlistRow({
    required this.product,
    required this.onRemove,
    required this.onAddToCart,
  });

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: navyBlue.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: IconButton(
              tooltip: 'Remove',
              icon: Icon(Icons.close, size: 18, color: navyBlue.withValues(alpha: 0.7)),
              onPressed: onRemove,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
            ),
            child: Container(
              width: 56,
              height: 56,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  product.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.electrical_services,
                    color: navyBlue,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
              ),
              child: Text(
                product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: navyBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              product.price,
              style: const TextStyle(
                color: navyBlue,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              product.inStock ? 'In Stock' : 'Out of Stock',
              style: TextStyle(
                color: product.inStock ? navyBlue.withValues(alpha: 0.85) : Colors.red.shade700,
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(
            width: 140,
            height: 40,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: navyBlue,
                side: const BorderSide(color: navyBlue),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              onPressed: product.inStock ? onAddToCart : null,
              child: const Text(
                'ADD TO CART',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactWishlistRow extends StatelessWidget {
  final Product product;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;

  const _CompactWishlistRow({
    required this.product,
    required this.onRemove,
    required this.onAddToCart,
  });

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: navyBlue.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: 'Remove',
            icon: Icon(Icons.close, size: 18, color: navyBlue.withValues(alpha: 0.7)),
            onPressed: onRemove,
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              product.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.electrical_services,
                color: navyBlue,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: navyBlue, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.price} • ${product.inStock ? "In Stock" : "Out of Stock"}',
                  style: TextStyle(color: navyBlue.withValues(alpha: 0.8), fontSize: 13),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: navyBlue,
                    side: const BorderSide(color: navyBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                  onPressed: product.inStock ? onAddToCart : null,
                  child: const Text('ADD TO CART', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
