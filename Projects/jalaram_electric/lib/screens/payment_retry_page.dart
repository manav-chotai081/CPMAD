import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class PaymentRetryPage extends StatelessWidget {
  final OrderModel? order;
  const PaymentRetryPage({super.key, this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final current = order;
    if (current == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cash on Delivery Status')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, '/orders'),
            child: const Text('Go to My Orders'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Payment Details • #${current.orderNumber}'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: navyBlue.withValues(alpha: 0.15)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          size: 48,
                          color: navyBlue,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Cash on Delivery',
                          style: TextStyle(
                            color: navyBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Payable on Delivery: ₹${current.total}',
                          style: const TextStyle(
                            color: navyBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Current Payment Status: ${current.paymentStatus}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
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
