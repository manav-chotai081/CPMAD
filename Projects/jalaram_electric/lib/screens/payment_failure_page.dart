import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import 'payment_retry_page.dart';

class PaymentFailurePage extends StatelessWidget {
  final OrderModel? order;
  final String reason;

  const PaymentFailurePage({
    super.key,
    this.order,
    this.reason = 'Your payment could not be completed.',
  });

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Failed')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Colors.red.shade700,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Payment Unsuccessful',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reason,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: navyBlue.withValues(alpha: 0.75),
                    fontSize: 15,
                  ),
                ),
                if (order != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: navyBlue.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Order #${order!.orderNumber}\nAmount: ₹${order!.total}\nMethod: ${order!.paymentMethod}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (order != null)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PaymentRetryPage(order: order!),
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Payment'),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/orders'),
                    child: const Text('View My Orders'),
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
