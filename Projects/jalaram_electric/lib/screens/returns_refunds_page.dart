import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class ReturnsRefundsPage extends StatefulWidget {
  final OrderModel order;
  const ReturnsRefundsPage({super.key, required this.order});

  @override
  State<ReturnsRefundsPage> createState() => _ReturnsRefundsPageState();
}

class _ReturnsRefundsPageState extends State<ReturnsRefundsPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _reason = 'Damaged / Defective item';
  String _condition = 'Unopened / Original Packaging';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Returns & Refunds')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Order #${widget.order.orderNumber}',
            style: const TextStyle(
              color: navyBlue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _reason,
            decoration: const InputDecoration(labelText: 'Return Reason'),
            items: const [
              DropdownMenuItem(
                value: 'Damaged / Defective item',
                child: Text('Damaged / Defective item'),
              ),
              DropdownMenuItem(
                value: 'Wrong item delivered',
                child: Text('Wrong item delivered'),
              ),
              DropdownMenuItem(
                value: 'Not working properly',
                child: Text('Not working properly'),
              ),
            ],
            onChanged: (v) => setState(() => _reason = v ?? _reason),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _condition,
            decoration: const InputDecoration(labelText: 'Product Condition'),
            items: const [
              DropdownMenuItem(
                value: 'Unopened / Original Packaging',
                child: Text('Unopened / Original Packaging'),
              ),
              DropdownMenuItem(
                value: 'Opened but unused',
                child: Text('Opened but unused'),
              ),
            ],
            onChanged: (v) => setState(() => _condition = v ?? _condition),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () async {
                final error = await transitionOrderStatus(
                  documentId: widget.order.documentId,
                  targetStatus: 'Return Requested',
                  reason: '$_reason — $_condition',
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Return request submitted!'),
                    backgroundColor: navyBlue,
                  ),
                );
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              child: const Text('Submit Return Request'),
            ),
          ),
        ],
      ),
    );
  }
}
