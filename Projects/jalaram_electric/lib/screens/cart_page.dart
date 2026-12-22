import 'package:flutter/material.dart';
import '../config/store_config.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';
import '../widgets/app_footer.dart';
import 'product_detail_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color navyBlue = Color(0xFF001F54);
  final TextEditingController _promoCtrl = TextEditingController(
    text: appliedCoupon.value,
  );

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _applyPromo(int subtotal) {
    final res = validateCoupon(subtotal, _promoCtrl.text);
    setState(() {
      appliedCoupon.value = res.valid
          ? _promoCtrl.text.trim().toUpperCase()
          : '';
    });
    if (res.message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: res.valid ? navyBlue : Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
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
                      'Please sign in or sign up to view your cart.',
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

          return ValueListenableBuilder<List<CartItem>>(
            valueListenable: cartItems,
            builder: (context, items, _) {
              if (items.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 72,
                          color: navyBlue.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your cart is empty',
                          style: TextStyle(
                            color: navyBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Browse products to add items to your cart.',
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            '/products',
                          ),
                          child: const Text('Browse Products'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final subtotal = calculateCartSubtotal();
              final totals = calculateCheckoutTotals(
                subtotal: subtotal,
                couponCode: appliedCoupon.value,
                deliveryType: 'Home Delivery',
              );

              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 820;

                  final itemsSection = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'MY SHOPPING CART',
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: navyBlue.withValues(alpha: 0.2),
                            ),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Text(
                                'PRODUCT',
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
                                'PRICE',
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
                                'TOTAL',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...items.map(
                        (cartItem) => _CartItemRow(cartItem: cartItem),
                      ),
                    ],
                  );

                  final summarySection = Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: navyBlue.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: navyBlue.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'SUMMARY',
                          style: TextStyle(
                            color: navyBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Divider(height: 24, color: navyBlue),
                        Text(
                          'Do you have a promo code?',
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 42,
                                child: TextField(
                                  controller: _promoCtrl,
                                  decoration: const InputDecoration(
                                    hintText: 'JALARAM10 / SAVE100',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    fillColor: Colors.white,
                                    filled: true,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 42,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: navyBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                onPressed: () => _applyPromo(subtotal),
                                child: const Text(
                                  'APPLY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (appliedCoupon.value.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Chip(
                                label: Text(
                                  'Applied: ${appliedCoupon.value}',
                                  style: const TextStyle(
                                    color: navyBlue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.amber.shade100,
                                deleteIcon: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: navyBlue,
                                ),
                                onDeleted: () {
                                  setState(() {
                                    removeCoupon();
                                    _promoCtrl.clear();
                                  });
                                },
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    removeCoupon();
                                    _promoCtrl.clear();
                                  });
                                },
                                child: const Text(
                                  'Remove Coupon',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 28),
                        _SummaryLine(
                          'SUBTOTAL',
                          '₹${totals.subtotal}',
                          bold: true,
                        ),
                        if (totals.discount > 0)
                          _SummaryLine('Discount', '-₹${totals.discount}'),
                        _SummaryLine(
                          'Shipping',
                          totals.deliveryFee == 0
                              ? 'FREE'
                              : '₹${totals.deliveryFee}',
                        ),
                        const _SummaryLine('GST', 'Included'),
                        const Divider(height: 24, color: navyBlue),
                        _SummaryLine(
                          'ESTIMATED TOTAL',
                          '₹${totals.total}',
                          bold: true,
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navyBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            onPressed: () =>
                                Navigator.pushNamed(context, '/checkout'),
                            child: const Text(
                              'CHECKOUT',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Need help? Call ${StoreConfig.contactPerson}: ${StoreConfig.phone}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1120),
                              child: isWide
                                  ? Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(flex: 7, child: itemsSection),
                                        const SizedBox(width: 28),
                                        Expanded(
                                          flex: 3,
                                          child: summarySection,
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        itemsSection,
                                        const SizedBox(height: 24),
                                        summarySection,
                                      ],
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
          );
        },
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final CartItem cartItem;
  const _CartItemRow({required this.cartItem});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final product = cartItem.product;
    final unitPrice = cartItem.effectiveUnitPrice;
    final lineTotal = unitPrice * cartItem.quantity;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: navyBlue.withValues(alpha: 0.14)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ),
                  child: Container(
                    width: 72,
                    height: 84,
                    margin: const EdgeInsets.only(right: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: navyBlue,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ITEM NO: ${product.sku}',
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.65),
                          fontSize: 11,
                        ),
                      ),
                      if (cartItem.variantLabel.isNotEmpty)
                        Text(
                          'VARIANT: ${cartItem.variantLabel}',
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.65),
                            fontSize: 11,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            'QTY:',
                            style: TextStyle(
                              color: navyBlue.withValues(alpha: 0.75),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            padding: EdgeInsets.zero,
                            iconSize: 18,
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: navyBlue,
                            ),
                            onPressed: () => updateCartQuantity(product.id, -1),
                          ),
                          Text(
                            '${cartItem.quantity}',
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 28,
                              minHeight: 28,
                            ),
                            padding: EdgeInsets.zero,
                            iconSize: 18,
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: navyBlue,
                            ),
                            onPressed: () => updateCartQuantity(product.id, 1),
                          ),
                        ],
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => removeFromCart(product.id),
                        child: Text(
                          'REMOVE',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.mrp,
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Text(
                  '₹$unitPrice',
                  style: const TextStyle(
                    color: navyBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '₹$lineTotal',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: navyBlue,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryLine(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    final style = TextStyle(
      color: navyBlue,
      fontSize: bold ? 14 : 13,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
