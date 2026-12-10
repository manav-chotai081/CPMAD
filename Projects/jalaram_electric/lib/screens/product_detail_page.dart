import 'dart:async';
import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoScrollTimer;
  String _selectedGauge = '1';
  String _selectedCore = '1';
  bool _showMoreDetails = false;

  static const Color navyBlue = Color(0xFF001F54);
  static const List<String> _gauges = ['0.75', '1', '1.5', '2', '2.5'];
  static const List<String> _cores = ['1', '2', '3'];

  static const Map<String, double> _gaugeMultiplier = {
    '0.75': 0.8,
    '1': 1.0,
    '1.5': 1.35,
    '2': 1.65,
    '2.5': 2.0,
  };

  static const Map<String, double> _coreMultiplier = {
    '1': 1.0,
    '2': 1.5,
    '3': 2.0,
  };

  bool get _isWire => widget.product.category == 'Wires & Cables';

  String _formatPrice(String rawPrice, double factor) {
    final numeric = int.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final adjusted = (numeric * factor).round();
    return '₹$adjusted';
  }

  String get _displayPrice {
    if (!_isWire) return widget.product.price;
    final factor = (_gaugeMultiplier[_selectedGauge] ?? 1.0) *
        (_coreMultiplier[_selectedCore] ?? 1.0);
    return _formatPrice(widget.product.price, factor);
  }

  String get _displayMrp {
    if (!_isWire) return widget.product.mrp;
    final factor = (_gaugeMultiplier[_selectedGauge] ?? 1.0) *
        (_coreMultiplier[_selectedCore] ?? 1.0);
    return _formatPrice(widget.product.mrp, factor);
  }

  @override
  void initState() {
    super.initState();
    if (widget.product.images.length > 1) {
      _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted) return;
        final nextPage = (_currentPage + 1) % widget.product.images.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _openFullScreenImage(int initialIndex) {
    final images = widget.product.images;
    final controller = PageController(initialPage: initialIndex);
    int activeIndex = initialIndex;

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              PageView.builder(
                controller: controller,
                itemCount: images.length,
                onPageChanged: (idx) => setDialogState(() => activeIndex = idx),
                itemBuilder: (context, index) => Center(
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Image.network(
                      images[index],
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.electrical_services,
                        size: 96,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              if (images.length > 1) ...[
                Positioned(
                  left: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      icon: const Icon(Icons.chevron_left, color: Colors.white, size: 40),
                      onPressed: activeIndex > 0
                          ? () => controller.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                              )
                          : null,
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      icon: const Icon(Icons.chevron_right, color: Colors.white, size: 40),
                      onPressed: activeIndex < images.length - 1
                          ? () => controller.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeInOut,
                              )
                          : null,
                    ),
                  ),
                ),
              ],
              Positioned(
                top: 24,
                right: 24,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(product.category),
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Auto-scrolling Image Slider
            SizedBox(
              height: 280,
              width: double.infinity,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: product.images.length,
                    onPageChanged: (index) => setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _openFullScreenImage(index),
                        child: Container(
                          color: Colors.grey.shade100,
                          child: Image.network(
                            product.images[index],
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(Icons.electrical_services, size: 72, color: navyBlue),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (product.badge != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: navyBlue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: ValueListenableBuilder<List<Product>>(
                      valueListenable: wishlistItems,
                      builder: (context, items, _) {
                        final wishlisted = items.any((p) => p.id == product.id);
                        return CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: Icon(
                              wishlisted ? Icons.favorite : Icons.favorite_border,
                              color: wishlisted ? Colors.red.shade600 : navyBlue,
                            ),
                            onPressed: () async {
                              await toggleWishlist(product);
                              if (!context.mounted) return;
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
            ),
            if (product.images.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    product.images.length,
                    (index) => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == index ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? navyBlue
                            : navyBlue.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),

            // Product Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      const SizedBox(width: 6),
                      Text(
                        '(${product.reviews} reviews) • ${product.boughtText}',
                        style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        _displayPrice,
                        style: const TextStyle(
                          color: navyBlue,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'M.R.P: $_displayMrp',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${product.discount} off)',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.deliveryText,
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (product.category == 'Wires & Cables') ...[
                    const Divider(height: 28),
                    const Text(
                      'Wire Gauge (sq. mm)',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _gauges.map((g) {
                        final selected = _selectedGauge == g;
                        return ChoiceChip(
                          label: Text('$g mm'),
                          selected: selected,
                          selectedColor: navyBlue,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : navyBlue,
                            fontWeight: FontWeight.w600,
                          ),
                          side: const BorderSide(color: navyBlue),
                          onSelected: (_) => setState(() => _selectedGauge = g),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Core',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _cores.map((c) {
                        final selected = _selectedCore == c;
                        return ChoiceChip(
                          label: Text('$c Core'),
                          selected: selected,
                          selectedColor: navyBlue,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : navyBlue,
                            fontWeight: FontWeight.w600,
                          ),
                          side: const BorderSide(color: navyBlue),
                          onSelected: (_) => setState(() => _selectedCore = c),
                        );
                      }).toList(),
                    ),
                  ],
                  const Divider(height: 28),
                  const Text(
                    'Product Description',
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: TextStyle(
                      color: navyBlue.withValues(alpha: 0.85),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  if (_showMoreDetails) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: navyBlue.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: navyBlue.withValues(alpha: 0.15)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Category: ${product.category}',
                            style: const TextStyle(color: navyBlue, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rating: ${product.rating} ★ (${product.reviews} reviews)',
                            style: const TextStyle(color: navyBlue, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Warranty: 1 Year Manufacturer Warranty',
                            style: TextStyle(color: navyBlue, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Quality: ISI Certified & Flame Retardant',
                            style: TextStyle(color: navyBlue, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() => _showMoreDetails = !_showMoreDetails);
                      },
                      icon: Icon(
                        _showMoreDetails ? Icons.expand_less : Icons.expand_more,
                        color: navyBlue,
                      ),
                      label: Text(
                        _showMoreDetails ? 'Less Details' : 'More Details',
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: navyBlue,
                              side: const BorderSide(color: navyBlue),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              await addToCart(product);
                              if (!context.mounted) return;
                              Navigator.pushNamed(context, '/cart');
                            },
                            icon: const Icon(Icons.flash_on),
                            label: const Text('Buy Now'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await addToCart(product);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${product.title} added to cart'),
                                  backgroundColor: navyBlue,
                                ),
                              );
                            },
                            icon: const Icon(Icons.shopping_cart_outlined),
                            label: const Text('Add to Cart'),
                          ),
                        ),
                      ),
                    ],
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

