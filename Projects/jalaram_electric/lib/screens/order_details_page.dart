import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import 'cancel_order_page.dart';
import 'invoice_page.dart';
import 'order_tracking_page.dart';
import 'returns_refunds_page.dart';

class OrderDetailsPage extends StatelessWidget {
  final OrderModel order;
  const OrderDetailsPage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order #${order.orderNumber}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status: ${order.status}',
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Payment: ${order.paymentMethod} (${order.paymentStatus})',
                    style: const TextStyle(color: navyBlue),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Delivery: ${order.deliveryType}\n${order.address}',
                    style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Items',
            style: TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          ...order.items.map(
            (c) => ListTile(
              title: Text(
                c.product.title,
                style: const TextStyle(color: navyBlue),
              ),
              subtitle: Text('Qty: ${c.quantity}'),
              trailing: Text(
                c.product.price,
                style: const TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: navyBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '₹${order.total}',
                style: const TextStyle(
                  color: navyBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingPage(order: order),
                  ),
                ),
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('Track Order'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: navyBlue),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => InvoicePage(order: order)),
                ),
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Invoice'),
              ),
              if (normalizeOrderStatus(order.status) == 'Active')
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CancelOrderPage(order: order),
                    ),
                  ),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel Order'),
                ),
              if (normalizeOrderStatus(order.status) == 'Completed')
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: navyBlue),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReturnsRefundsPage(order: order),
                    ),
                  ),
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: const Text('Return / Refund'),
                ),
              if (order.items.isNotEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: navyBlue),
                  onPressed: () async {
                    int addedCount = 0;
                    for (final item in order.items) {
                      bool addedAny = false;
                      for (var i = 0; i < item.quantity; i++) {
                        final ok = await addToCart(
                          item.product,
                          variantLabel: item.variantLabel,
                          customUnitPrice: item.unitPrice,
                        );
                        if (ok) addedAny = true;
                      }
                      if (addedAny) addedCount++;
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          addedCount > 0
                              ? 'Added $addedCount item(s) to your cart.'
                              : 'Items could not be reordered (check stock/sign-in).',
                        ),
                        backgroundColor:
                            addedCount > 0 ? navyBlue : Colors.red.shade700,
                      ),
                    );
                    if (addedCount > 0) {
                      Navigator.pushNamed(context, '/cart');
                    }
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text('Reorder'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
