import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import '../services/payment_service.dart';
import '../services/shop_state.dart';
import 'order_confirmation_page.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const Color navyBlue = Color(0xFF001F54);
  bool _submitting = false;
  late final String _idempotencyKey =
      DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> _placeOrder(String deliveryType, String address) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final order = await PaymentService.submitOrder(
        paymentMethod: PaymentService.codMethod,
        deliveryType: deliveryType,
        address: address,
        idempotencyKey: _idempotencyKey,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderConfirmationPage(order: order)),
      );
    } on FirebaseFunctionsException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'Unable to place order right now.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to place order: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final deliveryType = (args?['deliveryType'] as String?) ?? 'Home Delivery';
    final address = (args?['address'] as String?) ?? 'Main Market Road';

    final subtotal = calculateCartSubtotal();
    final totals = calculateCheckoutTotals(
      subtotal: subtotal,
      couponCode: appliedCoupon.value,
      deliveryType: deliveryType,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Payment Method',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: navyBlue, width: 2),
                  ),
                  child: const ListTile(
                    leading: Icon(Icons.radio_button_checked, color: navyBlue),
                    title: Text(
                      'Cash on Delivery',
                      style: TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      'Pay upon delivery. Payment status stays Pending until collected.',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: navyBlue.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Total Payable on Delivery: ₹${totals.total}',
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _submitting
                        ? null
                        : () => _placeOrder(deliveryType, address),
                    child: Text(
                      _submitting
                          ? 'Placing COD Order...'
                          : 'Place Cash on Delivery Order',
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
