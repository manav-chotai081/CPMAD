import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import '../../services/payment_service.dart';
import '../../services/shop_state.dart';

class AdminPaymentsPage extends StatefulWidget {
  const AdminPaymentsPage({super.key});

  @override
  State<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends State<AdminPaymentsPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _filter = 'All';
  bool _busy = false;

  Future<void> _recordCodCollection(OrderModel order) async {
    if (_busy || order.documentId.isEmpty) return;
    final refCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Record COD Collection • #${order.orderNumber}',
          style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount to collect: ₹${order.total}'),
            const SizedBox(height: 12),
            TextField(
              controller: refCtrl,
              decoration: const InputDecoration(
                labelText: 'Receipt / Collection Reference (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm Paid'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final ref = await PaymentService.recordCodCollection(
        orderId: order.documentId,
        receiptRef: refCtrl.text,
      );
      orders.value = orders.value
          .map(
            (o) => o.orderNumber == order.orderNumber
                ? o.copyWith(paymentStatus: 'Paid', transactionRef: ref)
                : o,
          )
          .toList();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('COD payment recorded as Paid ($ref)'),
          backgroundColor: navyBlue,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to record COD collection: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      refCtrl.dispose();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _initiateRefund(OrderModel order) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await FirebaseFunctions.instance
          .httpsCallable('requestRefund')
          .call({'orderId': order.documentId, 'amount': order.total});
      orders.value = orders.value
          .map(
            (o) => o.orderNumber == order.orderNumber
                ? o.copyWith(paymentStatus: 'Refunded')
                : o,
          )
          .toList();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('COD refund recorded for #${order.orderNumber}'),
          backgroundColor: navyBlue,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Refund request failed: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'COD Payments & Refunds',
          style: TextStyle(
            color: navyBlue,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Track Cash on Delivery collections, settlements, and refunds.',
          style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: ['All', 'Paid', 'Pending', 'Refunded'].map((s) {
            final selected = _filter == s;
            return ChoiceChip(
              label: Text(s),
              selected: selected,
              selectedColor: navyBlue,
              labelStyle: TextStyle(color: selected ? Colors.white : navyBlue),
              onSelected: (_) => setState(() => _filter = s),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ValueListenableBuilder<List<OrderModel>>(
            valueListenable: orders,
            builder: (context, list, _) {
              final filtered = _filter == 'All'
                  ? list
                  : list
                        .where(
                          (o) => o.paymentStatus
                              .toLowerCase()
                              .contains(_filter.toLowerCase()),
                        )
                        .toList();
              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'No COD transactions for "$_filter".',
                    style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                  ),
                );
              }
              return ListView.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final o = filtered[index];
                  final isPending = o.paymentStatus.toLowerCase().contains(
                    'pending',
                  );
                  final trailingActions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Chip(
                        label: Text(
                          o.paymentStatus,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      if (isPending &&
                          o.status != 'Cancelled' &&
                          o.documentId.isNotEmpty)
                        ElevatedButton(
                          onPressed:
                              _busy ? null : () => _recordCodCollection(o),
                          child: const Text('Collect COD'),
                        ),
                      if (o.paymentStatus == 'Paid' &&
                          o.documentId.isNotEmpty)
                        OutlinedButton(
                          onPressed:
                              _busy ? null : () => _initiateRefund(o),
                          child: const Text('Refund'),
                        ),
                    ],
                  );
                  return Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: navyBlue.withValues(alpha: 0.12)),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isNarrow = constraints.maxWidth < 520;
                        final info = Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CircleAvatar(
                              backgroundColor: navyBlue,
                              child: Icon(
                                Icons.payments_outlined,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${o.orderNumber} • ₹${o.total}',
                                    style: const TextStyle(
                                      color: navyBlue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${o.paymentMethod} • Status: ${o.status} • Ref: ${o.transactionRef.isEmpty ? 'N/A' : o.transactionRef}',
                                    style: TextStyle(
                                      color: navyBlue.withValues(alpha: 0.72),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                        return Padding(
                          padding: const EdgeInsets.all(14),
                          child: isNarrow
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    info,
                                    const SizedBox(height: 10),
                                    trailingActions,
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(child: info),
                                    const SizedBox(width: 12),
                                    trailingActions,
                                  ],
                                ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
