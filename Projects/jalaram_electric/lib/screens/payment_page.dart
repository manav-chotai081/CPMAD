import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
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
  String _selectedMethod = 'Cash on Delivery';
  bool _submitting = false;
  late final String _idempotencyKey = DateTime.now().microsecondsSinceEpoch
      .toString();

  static const List<String> _methods = [
    'Cash on Delivery',
    'UPI (GPay / PhonePe / Paytm)',
    'Credit / Debit Card',
    'Net Banking',
  ];

  Future<void> _placeOrder(String deliveryType, String address) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final order = await PaymentService.submitOrder(
      paymentMethod: _selectedMethod,
      deliveryType: deliveryType,
      address: address,
      idempotencyKey: _idempotencyKey,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderConfirmationPage(order: order)),
    );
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
    final upiUri = PaymentService.buildUpiUri(
      amountInr: totals.total,
      orderRef: _idempotencyKey.substring(0, 6),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Payment Method',
              style: TextStyle(
                color: navyBlue,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._methods.map(
              (m) => Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _selectedMethod == m
                        ? navyBlue
                        : navyBlue.withValues(alpha: 0.2),
                    width: _selectedMethod == m ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    _selectedMethod == m
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: navyBlue,
                  ),
                  title: Text(
                    m,
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => setState(() => _selectedMethod = m),
                ),
              ),
            ),
            if (_selectedMethod.startsWith('UPI')) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.25)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Scan & Pay ₹${totals.total}',
                      style: const TextStyle(
                        color: navyBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    QrImageView(
                      data: upiUri,
                      version: QrVersions.auto,
                      size: 190,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'UPI ID: ${PaymentService.merchantUpiId}',
                      style: TextStyle(color: navyBlue, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Order will remain Pending Verification until server payment verification completes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orange, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _submitting
                    ? null
                    : () => _placeOrder(deliveryType, address),
                child: Text(_submitting ? 'Submitting...' : 'Place Order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
