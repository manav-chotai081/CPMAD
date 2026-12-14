import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class ProductCard extends StatelessWidget {
  final Product? product;
  final String title;
  final String imageUrl;
  final String? badge;
  final double rating;
  final String reviews;
  final String boughtText;
  final String price;
  final String mrp;
  final String discount;
  final String deliveryText;
  final VoidCallback onAddToCart;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    this.product,
    required this.title,
    required this.imageUrl,
    this.badge,
    required this.rating,
    required this.reviews,
    required this.boughtText,
    required this.price,
    required this.mrp,
    required this.discount,
    required this.deliveryText,
    required this.onAddToCart,
    this.onTap,
  });

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final inStock = product?.inStock ?? true;
    final isLow = product?.isLowStock ?? false;

    return Semantics(
      button: true,
      label: '$title, $price',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 210,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: navyBlue.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: navyBlue.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image + Optional Badge + Wishlist Button
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: Container(
                      height: 128,
                      width: double.infinity,
                      color: Colors.grey.shade100,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.electrical_services,
                            size: 48,
                            color: navyBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: navyBlue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  if (product != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: ValueListenableBuilder<List<Product>>(
                        valueListenable: wishlistItems,
                        builder: (context, items, _) {
                          final wishlisted = items.any(
                            (p) => p.id == product!.id,
                          );
                          return CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: IconButton(
                              tooltip: wishlisted
                                  ? 'Remove from wishlist'
                                  : 'Add to wishlist',
                              padding: EdgeInsets.zero,
                              iconSize: 18,
                              icon: Icon(
                                wishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: wishlisted
                                    ? Colors.red.shade600
                                    : navyBlue,
                              ),
                              onPressed: () async {
                                final ok = await toggleWishlist(product!);
                                if (!context.mounted) return;
                                if (!ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Please sign in first',
                                      ),
                                      backgroundColor: Colors.red.shade700,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                  Navigator.pushNamed(context, '/signin');
                                  return;
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      wishlisted
                                          ? 'Removed from wishlist'
                                          : 'Added to wishlist',
                                    ),
                                    backgroundColor: navyBlue,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),

              // Product Details (uses Flexible/MainAxisSize.min safe spacing so zero overflow)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: navyBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              color: navyBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(Icons.star, size: 13, color: Colors.amber),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '($reviews)',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: navyBlue.withValues(alpha: 0.65),
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        !inStock
                            ? 'Out of stock'
                            : (isLow
                                  ? 'Low stock (${product!.stockQty} left)'
                                  : boughtText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: !inStock
                              ? Colors.red.shade700
                              : (isLow
                                    ? Colors.orange.shade800
                                    : navyBlue.withValues(alpha: 0.65)),
                          fontSize: 11,
                          fontWeight: !inStock || isLow
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 5,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            price,
                            style: const TextStyle(
                              color: navyBlue,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            mrp,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '($discount off)',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        deliveryText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.8),
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          onPressed: inStock ? onAddToCart : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: navyBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            inStock ? 'Add to cart' : 'Out of stock',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
