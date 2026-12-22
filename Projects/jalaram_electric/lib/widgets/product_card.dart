import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';

class ProductCard extends StatefulWidget {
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

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  static const Color navyBlue = AppColors.navyBlue;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final product = widget.product;
    final title = widget.title;
    final imageUrl = widget.imageUrl;
    final badge = widget.badge;
    final rating = widget.rating;
    final reviews = widget.reviews;
    final boughtText = widget.boughtText;
    final price = widget.price;
    final mrp = widget.mrp;
    final discount = widget.discount;
    final deliveryText = widget.deliveryText;
    final onAddToCart = widget.onAddToCart;
    final onTap = widget.onTap;

    final inStock = product?.inStock ?? true;
    final isLow = product?.isLowStock ?? false;

    return Semantics(
      button: true,
      label: '$title, $price',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 210,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _hovered
                    ? AppColors.electricBlue.withValues(alpha: 0.65)
                    : cs.onSurface.withValues(alpha: 0.14),
                width: _hovered ? 1.4 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: navyBlue.withValues(alpha: _hovered ? 0.12 : 0.05),
                  blurRadius: _hovered ? 14 : 6,
                  offset: Offset(0, _hovered ? 5 : 2),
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
                          badge,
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
                            (p) => p.id == product.id,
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
                                final ok = await toggleWishlist(product);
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
                        style: TextStyle(
                          color: cs.onSurface,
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
                            style: TextStyle(
                              color: cs.onSurface,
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
                                color: cs.onSurface.withValues(alpha: 0.65),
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
                              ? Colors.red.shade400
                              : (isLow
                                    ? Colors.orange.shade400
                                    : cs.onSurface.withValues(alpha: 0.68)),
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
                            style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            mrp,
                            style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.55),
                              fontSize: 11,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '($discount off)',
                            style: TextStyle(
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.green.shade400
                                  : Colors.green.shade700,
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
                          color: cs.onSurface.withValues(alpha: 0.78),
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
      ),
    );
  }
}
