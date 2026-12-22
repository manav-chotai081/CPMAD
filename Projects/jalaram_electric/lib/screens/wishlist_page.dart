import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';
import '../widgets/app_footer.dart';
import 'product_detail_page.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  bool _busy = false;
  String? _busyProductId;

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : navyBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }

  Future<void> _handleAddToCart(Product product) async {
    if (_busy || !product.inStock) return;
    setState(() {
      _busy = true;
      _busyProductId = product.id;
    });
    try {
      final added = await addToCart(product);
      _showToast(
        added
            ? '${product.title} added to cart'
            : 'Unable to add item to cart',
        isError: !added,
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyProductId = null;
        });
      }
    }
  }

  Future<void> _confirmAndRemove(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Remove from Wishlist',
          style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
        ),
        content: Text('Remove "${product.title}" from your saved items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: navyBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _busyProductId = product.id;
    });
    try {
      await toggleWishlist(product);
      _showToast('${product.title} removed from wishlist');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyProductId = null;
        });
      }
    }
  }

  Future<void> _confirmAndClearWishlist(List<Product> current) async {
    if (current.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text(
          'Clear Wishlist',
          style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Remove all ${current.length} saved product(s) from your wishlist?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      wishlistItems.value = [];
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final col = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('wishlist');
        final snap = await col.get();
        for (final doc in snap.docs) {
          await doc.reference.delete();
        }
      }
      _showToast('Wishlist cleared');
    } catch (e) {
      _showToast('Cleared locally; sync error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openProductDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'My Wishlist',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          ValueListenableBuilder<List<CartItem>>(
            valueListenable: cartItems,
            builder: (context, cart, _) {
              final count = cart.fold<int>(
                0,
                (total, item) => total + item.quantity,
              );
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: IconButton(
                  tooltip: 'Shopping Cart',
                  onPressed: () => Navigator.pushNamed(context, '/cart'),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_cart_outlined),
                      if (count > 0)
                        Positioned(
                          right: -6,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: electricBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: isLoggedIn,
        builder: (context, loggedIn, _) {
          if (!loggedIn) {
            return _buildSignInRequired(context);
          }

          return ValueListenableBuilder<List<Product>>(
            valueListenable: wishlistItems,
            builder: (context, rawItems, _) {
              // Deduplicate by product ID to guarantee no duplicate entries.
              final items = <String, Product>{
                for (final p in rawItems) p.id: p,
              }.values.toList();

              return SingleChildScrollView(
                child: Column(
                  children: [
                    _buildPageHeader(context, items),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: _busy && _busyProductId == null
                              ? const _WishlistSkeletonList()
                              : items.isEmpty
                              ? _buildEmptyState(context)
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final w = constraints.maxWidth;
                                    if (w >= 900) {
                                      return Column(
                                        children: [
                                          _buildDesktopHeaderRow(),
                                          ...items.map(
                                            (product) => _WishlistProductCard(
                                              product: product,
                                              layoutMode:
                                                  _CardLayoutMode.desktop,
                                              isBusy:
                                                  _busyProductId == product.id,
                                              onAddToCart: () =>
                                                  _handleAddToCart(product),
                                              onRemove: () =>
                                                  _confirmAndRemove(product),
                                              onView: () =>
                                                  _openProductDetail(product),
                                            ),
                                          ),
                                        ],
                                      );
                                    }

                                    if (w >= 600) {
                                      // Adaptive 2-column tablet layout
                                      const spacing = 14.0;
                                      final cardWidth = (w - spacing) / 2;
                                      return Wrap(
                                        spacing: spacing,
                                        runSpacing: spacing,
                                        children: items
                                            .map(
                                              (product) => SizedBox(
                                                width: cardWidth,
                                                child: _WishlistProductCard(
                                                  product: product,
                                                  layoutMode:
                                                      _CardLayoutMode.tablet,
                                                  isBusy:
                                                      _busyProductId ==
                                                      product.id,
                                                  onAddToCart: () =>
                                                      _handleAddToCart(product),
                                                  onRemove: () =>
                                                      _confirmAndRemove(
                                                        product,
                                                      ),
                                                  onView: () =>
                                                      _openProductDetail(
                                                        product,
                                                      ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      );
                                    }

                                    // Mobile vertical cards
                                    return Column(
                                      children: items
                                          .map(
                                            (product) => _WishlistProductCard(
                                              product: product,
                                              layoutMode:
                                                  _CardLayoutMode.mobile,
                                              isBusy:
                                                  _busyProductId == product.id,
                                              onAddToCart: () =>
                                                  _handleAddToCart(product),
                                              onRemove: () =>
                                                  _confirmAndRemove(product),
                                              onView: () =>
                                                  _openProductDetail(product),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
                    const AppFooter(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSignInRequired(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderGrey),
            boxShadow: [
              BoxShadow(
                color: navyBlue.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: bgGrey,
                child: Icon(Icons.lock_outline, size: 36, color: navyBlue),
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
                'Please sign in or create an account to view your saved wishlist.',
                textAlign: TextAlign.center,
                style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navyBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: () => Navigator.pushNamed(context, '/signin'),
                child: const Text('Sign In / Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageHeader(BuildContext context, List<Product> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: borderGrey)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 14,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      const Text(
                        'My Wishlist',
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: electricBlue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: electricBlue.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          '${items.length} ${items.length == 1 ? 'item' : 'items'}',
                          style: const TextStyle(
                            color: electricBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your saved electrical products in one place.',
                    style: TextStyle(
                      color: navyBlue.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: navyBlue,
                      side: const BorderSide(color: borderGrey),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/products'),
                    icon: const Icon(
                      Icons.storefront_outlined,
                      size: 18,
                      color: electricBlue,
                    ),
                    label: const Text(
                      'Continue Shopping',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (items.isNotEmpty)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: _busy
                          ? null
                          : () => _confirmAndClearWishlist(items),
                      icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                      label: const Text(
                        'Clear Wishlist',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderGrey),
        boxShadow: [
          BoxShadow(
            color: navyBlue.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: electricBlue.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: bgGrey,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderGrey),
                ),
                child: const Icon(
                  Icons.electrical_services_outlined,
                  size: 42,
                  color: electricBlue,
                ),
              ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: navyBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bolt, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'YOUR WISHLIST IS EMPTY',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navyBlue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "You haven't added any electrical products to your wishlist yet.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navyBlue.withValues(alpha: 0.7),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: navyBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pushNamed(context, '/products'),
            icon: const Icon(Icons.bolt, size: 18, color: electricBlue),
            label: const Text(
              'EXPLORE PRODUCTS',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopHeaderRow() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderGrey),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              'IMAGE',
              style: TextStyle(
                color: navyBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'PRODUCT & MODEL / SKU',
              style: TextStyle(
                color: navyBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'AVAILABILITY',
              style: TextStyle(
                color: navyBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'UNIT PRICE',
              style: TextStyle(
                color: navyBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              'ACTION',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: navyBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _CardLayoutMode { desktop, tablet, mobile }

class _WishlistProductCard extends StatefulWidget {
  final Product product;
  final _CardLayoutMode layoutMode;
  final bool isBusy;
  final VoidCallback onAddToCart;
  final VoidCallback onRemove;
  final VoidCallback onView;

  const _WishlistProductCard({
    required this.product,
    required this.layoutMode,
    required this.isBusy,
    required this.onAddToCart,
    required this.onRemove,
    required this.onView,
  });

  @override
  State<_WishlistProductCard> createState() => _WishlistProductCardState();
}

class _WishlistProductCardState extends State<_WishlistProductCard> {
  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  bool _hovered = false;

  Widget _buildStockBadge(Product p) {
    late final String label;
    late final Color fg;
    late final Color bg;

    if (!p.inStock) {
      label = 'Out of Stock';
      fg = Colors.red.shade700;
      bg = Colors.red.shade50;
    } else if (p.isLowStock) {
      label = 'Low Stock (${p.stockQty})';
      fg = Colors.orange.shade800;
      bg = Colors.orange.shade50;
    } else {
      label = 'In Stock (${p.stockQty})';
      fg = Colors.green.shade700;
      bg = Colors.green.shade50;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(Product p, double size) {
    return InkWell(
      onTap: widget.onView,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: bgGrey,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderGrey),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(
            p.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.bolt, color: navyBlue, size: 30),
          ),
        ),
      ),
    );
  }

  Widget _buildAddToCartButton(Product p, {bool fullWidth = false}) {
    final btn = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        disabledBackgroundColor: borderGrey,
        disabledForegroundColor: navyBlue.withValues(alpha: 0.45),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: (!p.inStock || widget.isBusy) ? null : widget.onAddToCart,
      icon: widget.isBusy
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(
              Icons.shopping_cart_outlined,
              size: 16,
              color: p.inStock ? electricBlue : navyBlue.withValues(alpha: 0.4),
            ),
      label: Text(
        p.inStock ? 'ADD TO CART' : 'UNAVAILABLE',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }

  Widget _buildViewButton({bool compact = false}) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: navyBlue,
        side: BorderSide(color: electricBlue.withValues(alpha: 0.55)),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: 11,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: widget.onView,
      icon: const Icon(
        Icons.visibility_outlined,
        size: 15,
        color: electricBlue,
      ),
      label: const Text(
        'VIEW PRODUCT',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Widget _buildRemoveButton({bool iconOnly = false}) {
    if (iconOnly) {
      return Tooltip(
        message: 'Remove from Wishlist',
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red.shade700,
            side: BorderSide(color: Colors.red.shade200),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            minimumSize: const Size(42, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: widget.isBusy ? null : widget.onRemove,
          child: const Icon(Icons.delete_outline, size: 18),
        ),
      );
    }
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red.shade700,
        side: BorderSide(color: Colors.red.shade200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: widget.isBusy ? null : widget.onRemove,
      icon: const Icon(Icons.delete_outline, size: 16),
      label: const Text(
        'REMOVE',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: widget.layoutMode == _CardLayoutMode.tablet
            ? EdgeInsets.zero
            : const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? electricBlue.withValues(alpha: 0.65) : borderGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: navyBlue.withValues(alpha: _hovered ? 0.08 : 0.03),
              blurRadius: _hovered ? 14 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: switch (widget.layoutMode) {
          _CardLayoutMode.desktop => _buildDesktopRow(p),
          _CardLayoutMode.tablet => _buildVerticalCard(p, compact: true),
          _CardLayoutMode.mobile => _buildVerticalCard(p, compact: false),
        },
      ),
    );
  }

  Widget _buildDesktopRow(Product p) {
    return Row(
      children: [
        SizedBox(width: 92, child: _buildProductImage(p, 74)),
        Expanded(
          flex: 4,
          child: InkWell(
            onTap: widget.onView,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _hovered ? electricBlue : navyBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: bgGrey,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: borderGrey),
                        ),
                        child: Text(
                          p.category,
                          style: const TextStyle(
                            color: navyBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'SKU: ${p.sku}',
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStockBadge(p),
              if (!p.inStock) ...[
                const SizedBox(height: 4),
                Text(
                  'Currently unavailable',
                  style: TextStyle(color: Colors.red.shade700, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.price,
                style: const TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              if (p.mrp.isNotEmpty) ...[
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  children: [
                    Text(
                      p.mrp,
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.5),
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    if (p.discount.isNotEmpty)
                      Text(
                        p.discount,
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Expanded(
          flex: 4,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildAddToCartButton(p),
              _buildViewButton(compact: true),
              _buildRemoveButton(iconOnly: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalCard(Product p, {required bool compact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProductImage(p, compact ? 70 : 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: widget.onView,
                    child: Text(
                      p.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p.category} • SKU: ${p.sku}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: navyBlue.withValues(alpha: 0.65),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        p.price,
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      if (p.mrp.isNotEmpty)
                        Text(
                          p.mrp,
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.5),
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (p.discount.isNotEmpty)
                        Text(
                          p.discount,
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildStockBadge(p),
        if (!p.inStock) ...[
          const SizedBox(height: 6),
          Text(
            'Currently unavailable. You can keep or remove this item.',
            style: TextStyle(color: Colors.red.shade700, fontSize: 12),
          ),
        ],
        const SizedBox(height: 12),
        _buildAddToCartButton(p, fullWidth: true),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildViewButton(compact: compact),
            _buildRemoveButton(iconOnly: false),
          ],
        ),
      ],
    );
  }
}

class _WishlistSkeletonList extends StatefulWidget {
  const _WishlistSkeletonList();

  @override
  State<_WishlistSkeletonList> createState() => _WishlistSkeletonListState();
}

class _WishlistSkeletonListState extends State<_WishlistSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 0.9).animate(_controller),
      child: Column(
        children: List.generate(
          3,
          (_) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E6ED)),
            ),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E6ED),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: 220,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E6ED),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 12,
                        width: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F2F5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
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
