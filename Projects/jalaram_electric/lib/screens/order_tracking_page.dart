import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import 'courier_shipment_page.dart';

class OrderTrackingPage extends StatelessWidget {
  final OrderModel order;
  const OrderTrackingPage({super.key, required this.order});

  static const Color navyBlue = Color(0xFF001F54);
  static const List<String> _steps = [
    'Order Placed',
    'Confirmed',
    'Packed',
    'Dispatched',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Track #${order.orderNumber}')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: navyBlue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status: ${order.status} • Estimated Delivery: 2–4 Business Days',
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Courier: ${order.courierName.isEmpty ? 'Jalaram Express Logistics' : order.courierName}\nTracking: ${order.trackingNumber.isEmpty ? 'TRK-${order.orderNumber.replaceAll('JE-', '')}' : order.trackingNumber}',
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourierShipmentPage(order: order),
                    ),
                  ),
                  icon: const Icon(Icons.local_shipping_outlined, size: 18),
                  label: const Text('Courier Shipment Details'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              itemCount: _steps.length,
              itemBuilder: (context, index) {
                final done = index <= order.trackingStep;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(
                          done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: done ? navyBlue : Colors.grey,
                        ),
                        if (index < _steps.length - 1)
                          Container(
                            width: 2,
                            height: 36,
                            color: done ? navyBlue : Colors.grey.shade300,
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        _steps[index],
                        style: TextStyle(
                          color: done ? navyBlue : Colors.grey,
                          fontWeight: done
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
