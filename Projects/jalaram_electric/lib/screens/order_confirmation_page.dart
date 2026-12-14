import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class OrderConfirmationPage extends StatelessWidget {
  final OrderModel order;
  const OrderConfirmationPage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Order Confirmed')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 440),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: navyBlue.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, size: 72, color: Colors.green),
                const SizedBox(height: 12),
                const Text(
                  'Thank you for your order!',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order #${order.orderNumber}',
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Payment: ${order.paymentMethod} (${order.paymentStatus})',
                  style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Total Paid: ₹${order.total}',
                  style: const TextStyle(
                    color: navyBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Estimated Delivery: Tomorrow, 10 AM - 6 PM',
                  style: TextStyle(color: navyBlue),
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
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(color: navyBlue),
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
