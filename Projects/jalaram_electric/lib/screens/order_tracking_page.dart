import 'package:flutter/material.dart';
import '../services/shop_state.dart';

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
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('Track #${order.orderNumber}')),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _steps.length,
        itemBuilder: (context, index) {
          final done = index <= order.trackingStep;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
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
                    fontWeight: done ? FontWeight.bold : FontWeight.normal,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
