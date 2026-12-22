import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class CancelOrderPage extends StatefulWidget {
  final OrderModel order;
  const CancelOrderPage({super.key, required this.order});

  @override
  State<CancelOrderPage> createState() => _CancelOrderPageState();
}

class _CancelOrderPageState extends State<CancelOrderPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _reason = 'Ordered by mistake';

  static const List<String> _reasons = [
    'Ordered by mistake',
    'Found cheaper elsewhere',
    'Delivery taking too long',
    'Need different specification / gauge',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cancel Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cancel Order #${widget.order.orderNumber}',
              style: const TextStyle(
                color: navyBlue,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Eligibility: Eligible for full refund / cancellation.',
              style: TextStyle(color: Colors.green),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Reason',
              style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._reasons.map(
              (r) => ListTile(
                leading: Icon(
                  _reason == r
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: navyBlue,
                ),
                title: Text(r, style: const TextStyle(color: navyBlue)),
                onTap: () => setState(() => _reason = r),
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                ),
                onPressed: () async {
                  final error = await transitionOrderStatus(
                    documentId: widget.order.documentId,
                    targetStatus: 'Cancelled',
                    reason: _reason,
                  );
                  if (!context.mounted) return;
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                    return;
                  }
                  updateOrderStatus(
                    widget.order.orderNumber,
                    status: 'Cancelled',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Order cancelled successfully'),
                    ),
                  );
                  Navigator.popUntil(context, (r) => r.isFirst);
                },
                child: const Text('Confirm Cancellation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
