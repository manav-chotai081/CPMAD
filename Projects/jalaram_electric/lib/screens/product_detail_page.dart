import 'dart:async';
import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import '../widgets/product_reviews_section.dart';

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
    final numeric =
        int.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final adjusted = (numeric * factor).round();
    return '₹$adjusted';
  }

  String get _displayPrice {
    if (!_isWire) return widget.product.price;
    final factor =
        (_gaugeMultiplier[_selectedGauge] ?? 1.0) *
        (_coreMultiplier[_selectedCore] ?? 1.0);
    return _formatPrice(widget.product.price, factor);
  }

  String get _displayMrp {
    if (!_isWire) return widget.product.mrp;
    final factor =
        (_gaugeMultiplier[_selectedGauge] ?? 1.0) *
        (_coreMultiplier[_selectedCore] ?? 1.0);
    return _formatPrice(widget.product.mrp, factor);
  }

  @override
  void initState() {
    super.initState();
    recordProductView(widget.product);
    recentlyViewed.value = [
      widget.product,
      ...recentlyViewed.value.where((p) => p.id != widget.product.id).take(9),
    ];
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
                      icon: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 40,
                      ),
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
                      icon: const Icon(
                        Icons.chevron_right,
                        color: Colors.white,
                        size: 40,
                      ),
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

  Future<void> _handleAddToCart({required bool goToCheckout}) async {
    final product = widget.product;
    final variant = _isWire ? '$_selectedGauge mm / $_selectedCore Core' : '';
    final priceInt = int.tryParse(
      _displayPrice.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final added = await addToCart(
      product,
      variantLabel: variant,
      customUnitPrice: priceInt,
    );
    if (!mounted) return;
    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in first'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      Navigator.pushNamed(context, '/signin');
      return;
    }
    if (goToCheckout) {
      Navigator.pushNamed(context, '/checkout');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.title} added to cart'),
          backgroundColor: navyBlue,
        ),
      );
    }
  }

  Widget _buildLeftGalleryAndOverview(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 320,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
          ),
          child: Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                itemCount: product.images.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _openFullScreenImage(index),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Image.network(
                        product.images[index],
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.electrical_services,
                            size: 72,
                            color: navyBlue,
                          ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: navyBlue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      product.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        tooltip: 'Expand image',
                        icon: const Icon(
                          Icons.open_in_full,
                          size: 18,
                          color: navyBlue,
                        ),
                        onPressed: () => _openFullScreenImage(_currentPage),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ValueListenableBuilder<List<Product>>(
                      valueListenable: wishlistItems,
                      builder: (context, items, _) {
                        final wishlisted = items.any((p) => p.id == product.id);
                        return CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            tooltip: wishlisted
                                ? 'Remove from wishlist'
                                : 'Add to wishlist',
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
                                    content: const Text('Please sign in first'),
                                    backgroundColor: Colors.red.shade700,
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
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            '${_currentPage + 1} of ${product.images.length}',
            style: TextStyle(
              color: navyBlue.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ),
        if (product.images.length > 1) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 58,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: product.images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final selected = index == _currentPage;
                return GestureDetector(
                  onTap: () => _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                  ),
                  child: Container(
                    width: 58,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: selected
                            ? navyBlue
                            : navyBlue.withValues(alpha: 0.2),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Image.network(
                      product.images[index],
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.electrical_services,
                        color: navyBlue,
                        size: 22,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 24),
        const Text(
          'Overview',
          style: TextStyle(
            color: navyBlue,
            fontSize: 18,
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
                  'Brand: ${product.brand} • SKU: ${product.sku}',
                  style: const TextStyle(color: navyBlue, fontSize: 13),
                ),
                ...product.specs.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${e.key}: ${e.value}',
                      style: const TextStyle(color: navyBlue, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Warranty: 1 Year Manufacturer Warranty',
                  style: TextStyle(color: navyBlue, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
        TextButton.icon(
          onPressed: () => setState(() => _showMoreDetails = !_showMoreDetails),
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
      ],
    );
  }

  Widget _buildRightBuyColumn(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'SAVE ${product.discount}',
          style: TextStyle(
            color: Colors.red.shade700,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              _displayPrice,
              style: const TextStyle(
                color: navyBlue,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'M.R.P: $_displayMrp',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          product.inStock
              ? (product.isLowStock
                    ? 'Low Stock (${product.stockQty} left)'
                    : 'In Stock (${product.stockQty})')
              : 'Out of Stock',
          style: TextStyle(
            color: product.inStock
                ? Colors.green.shade700
                : Colors.red.shade700,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        if (_isWire) ...[
          const SizedBox(height: 16),
          Text(
            'Wire Gauge: $_selectedGauge sq. mm',
            style: const TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
              fontSize: 13,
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
          const SizedBox(height: 12),
          Text(
            'Core: $_selectedCore Core',
            style: const TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
              fontSize: 13,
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
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: navyBlue.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: navyBlue.withValues(alpha: 0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: product.inStock
                      ? () => _handleAddToCart(goToCheckout: false)
                      : null,
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text(product.inStock ? 'Add to Cart' : 'Out of Stock'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: navyBlue,
                    side: const BorderSide(color: navyBlue),
                  ),
                  onPressed: product.inStock
                      ? () => _handleAddToCart(goToCheckout: true)
                      : null,
                  icon: const Icon(Icons.flash_on),
                  label: const Text('Buy Now'),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(Icons.storefront_outlined, size: 18, color: navyBlue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sold and shipped by Jalaram Electric',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.local_shipping_outlined,
                    size: 18,
                    color: navyBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Scheduled Delivery • ${product.deliveryText}',
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.store_mall_directory_outlined,
                    size: 18,
                    color: navyBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Available for free store pickup',
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: navyBlue),
          onPressed: () {
            final isAlready = compareItems.value.any((p) => p.id == product.id);
            if (!isAlready) {
              final err = toggleCompare(product);
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(err),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
                return;
              }
            }
            Navigator.pushNamed(context, '/compare');
          },
          icon: const Icon(Icons.compare_arrows, size: 18),
          label: const Text('Compare Product'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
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
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Home  >  ${product.category}  >  ${product.subcategory}  >  Product Details',
                  style: TextStyle(
                    color: navyBlue.withValues(alpha: 0.65),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  style: const TextStyle(
                    color: navyBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          '${product.rating} (${product.reviews} Reviews)',
                          style: const TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Model: ${product.sku}',
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'Brand: ${product.brand}',
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 820) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _buildLeftGalleryAndOverview(product),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            flex: 4,
                            child: _buildRightBuyColumn(product),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildLeftGalleryAndOverview(product),
                        const SizedBox(height: 24),
                        _buildRightBuyColumn(product),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Related Products',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<List<Product>>(
                  valueListenable: catalogProducts,
                  builder: (context, all, _) {
                    final related = all
                        .where(
                          (p) =>
                              !p.archived &&
                              p.id != product.id &&
                              p.category == product.category,
                        )
                        .take(6)
                        .toList();
                    if (related.isEmpty) {
                      return const Text(
                        'No related products found in this category.',
                        style: TextStyle(color: Colors.grey),
                      );
                    }
                    return SizedBox(
                      height: 180,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: related.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final item = related[index];
                          return SizedBox(
                            width: 160,
                            child: Card(
                              child: InkWell(
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailPage(product: item),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Image.network(
                                            item.imageUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.bolt,
                                                  color: navyBlue,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: navyBlue,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        item.price,
                                        style: const TextStyle(
                                          color: navyBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Recently Viewed',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ValueListenableBuilder<List<Product>>(
                  valueListenable: recentlyViewed,
                  builder: (context, viewed, _) {
                    final items = viewed
                        .where((p) => p.id != product.id)
                        .take(6)
                        .toList();
                    if (items.isEmpty) {
                      return const Text(
                        'Products you view will appear here.',
                        style: TextStyle(color: Colors.grey),
                      );
                    }
                    return SizedBox(
                      height: 180,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return SizedBox(
                            width: 160,
                            child: Card(
                              child: InkWell(
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailPage(product: item),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Image.network(
                                            item.imageUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.electrical_services,
                                                  color: navyBlue,
                                                ),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: navyBlue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        item.price,
                                        style: const TextStyle(color: navyBlue),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                ProductReviewsSection(product: product),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
