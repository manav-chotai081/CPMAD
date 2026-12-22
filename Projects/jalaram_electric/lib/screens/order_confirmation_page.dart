import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class OrderConfirmationPage extends StatelessWidget {
  final OrderModel order;
  const OrderConfirmationPage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final isPaid = order.paymentStatus == 'Paid';
    final cs = Theme.of(context).colorScheme;
    final fg = cs.onSurface;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Order Placed')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: fg.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 72, color: Colors.green),
                const SizedBox(height: 12),
                Text(
                  'Thank you for your order!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order #${order.orderNumber}',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Payment: ${order.paymentMethod} (${order.paymentStatus})',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: fg.withValues(alpha: 0.75)),
                ),
                if (!isPaid) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Please pay ₹${order.total} at the time of delivery.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg.withValues(alpha: 0.75),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Order total: ₹${order.total}',
                  style: TextStyle(
                    color: fg,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (order.address.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${order.deliveryType}: ${order.address}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Estimated Delivery: Tomorrow, 10 AM - 6 PM',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: fg),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/orders',
                      (r) => r.isFirst,
                    ),
                    child: const Text('View My Orders'),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/',
                    (r) => false,
                  ),
                  child: Text(
                    'Back to Home',
                    style: TextStyle(color: fg),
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
