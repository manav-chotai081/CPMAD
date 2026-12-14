import 'package:flutter/material.dart';
import '../services/invoice_download_service.dart';
import '../services/shop_state.dart';

class InvoicePage extends StatelessWidget {
  final OrderModel order;
  const InvoicePage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('GST Invoice')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: navyBlue.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JALARAM ELECTRIC',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'GSTIN: 24ABCDE1234F1Z5',
                  style: TextStyle(color: navyBlue),
                ),
                const Divider(height: 24),
                Text(
                  'Invoice No: INV-${order.orderNumber}',
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Date: ${order.createdAt}',
                  style: const TextStyle(color: navyBlue),
                ),
                Text(
                  'Billing Address: ${order.address}',
                  style: const TextStyle(color: navyBlue),
                ),
                const Divider(height: 24),
                ...order.items.map(
                  (c) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text('${c.product.title} x${c.quantity}'),
                        ),
                        Text('₹${c.effectiveUnitPrice * c.quantity}'),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal (incl. GST)'),
                    Text('₹${order.subtotal}'),
                  ],
                ),
                if (order.discount > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Discount'),
                      Text('-₹${order.discount}'),
                    ],
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Delivery Fee'),
                    Text(order.deliveryFee == 0 ? 'FREE' : '₹${order.deliveryFee}'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '₹${order.total}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () async {
                final saved = await downloadInvoiceReceipt(order);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Receipt downloaded: $saved'),
                    backgroundColor: navyBlue,
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Download Receipt'),
            ),
          ),
        ],
      ),
    );
  }
}
