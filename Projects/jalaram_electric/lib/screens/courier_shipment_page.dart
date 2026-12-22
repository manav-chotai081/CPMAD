import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/shop_state.dart';

class CourierShipmentPage extends StatelessWidget {
  final OrderModel? order;
  const CourierShipmentPage({super.key, this.order});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final o = order;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Courier Shipment Details')),
        body: const Center(child: Text('No shipment selected.')),
      );
    }

    final courier = o.courierName.isEmpty
        ? 'Jalaram Express Logistics'
        : o.courierName;
    final tracking = o.trackingNumber.isEmpty
        ? 'TRK-${o.orderNumber.replaceAll('JE-', '')}'
        : o.trackingNumber;

    return Scaffold(
      appBar: AppBar(title: Text('Shipment • #${o.orderNumber}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: navyBlue.withValues(alpha: 0.15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Courier Partner',
                    style: TextStyle(color: navyBlue, fontSize: 12),
                  ),
                  Text(
                    courier,
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AWB / Tracking ID',
                            style: TextStyle(color: navyBlue, fontSize: 12),
                          ),
                          Text(
                            tracking,
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Copy tracking number',
                        icon: const Icon(Icons.copy, color: navyBlue),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: tracking));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Tracking ID copied'),
                              backgroundColor: navyBlue,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    'Delivery Mode: ${o.deliveryType}',
                    style: const TextStyle(color: navyBlue),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Destination: ${o.address}',
                    style: TextStyle(color: navyBlue.withValues(alpha: 0.8)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Current Status: ${o.status}',
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

