import 'package:flutter/material.dart';
import '../../services/shop_state.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Pending',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  String _displayStatus(OrderModel o) {
    if (o.status == 'Active' || o.status == 'Placed') return 'Pending';
    if (o.status == 'Confirmed' || o.status == 'Packed') return 'Processing';
    if (o.status == 'Dispatched' || o.status == 'Out for Delivery') return 'Shipped';
    if (o.status == 'Completed' || o.status == 'Delivered') return 'Delivered';
    return o.status;
  }

  String _mapToModelStatus(String uiStatus) {
    switch (uiStatus) {
      case 'Processing':
        return 'Confirmed';
      case 'Shipped':
        return 'Dispatched';
      case 'Delivered':
        return 'Delivered';
      case 'Cancelled':
        return 'Cancelled';
      default:
        return 'Confirmed';
    }
  }

  Color _statusBg(String s) {
    switch (s) {
      case 'Pending':
        return Colors.amber.shade50;
      case 'Processing':
        return Colors.blue.shade50;
      case 'Shipped':
        return Colors.green.shade50;
      case 'Delivered':
        return Colors.teal.shade50;
      default:
        return Colors.red.shade50;
    }
  }

  Color _statusFg(String s) {
    switch (s) {
      case 'Pending':
        return Colors.amber.shade800;
      case 'Processing':
        return Colors.blue.shade700;
      case 'Shipped':
        return Colors.green.shade700;
      case 'Delivered':
        return Colors.teal.shade700;
      default:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Orders', style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
        Text('Track and process client purchases.',
            style: TextStyle(color: navyBlue.withValues(alpha: 0.7))),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map((f) {
                final active = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _selectedFilter = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? navyBlue.withValues(alpha: 0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          color: active ? navyBlue : navyBlue.withValues(alpha: 0.7),
                          fontWeight: active ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ValueListenableBuilder<List<OrderModel>>(
            valueListenable: orders,
            builder: (context, allOrders, _) {
              final filtered = _selectedFilter == 'All'
                  ? allOrders
                  : allOrders.where((o) => _displayStatus(o) == _selectedFilter).toList();

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      decoration: BoxDecoration(
                        color: navyBlue.withValues(alpha: 0.06),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      ),
                      child: const Row(
                        children: [
                          Expanded(flex: 2, child: Text('Order ID', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                          Expanded(flex: 3, child: Text('Delivery', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('Date', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('Amount', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('Status', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                          Expanded(flex: 2, child: Text('Process Status', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text('No orders in this category.', style: TextStyle(color: navyBlue)))
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
                              itemBuilder: (context, index) {
                                final o = filtered[index];
                                final uiStatus = _displayStatus(o);
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text('#${o.orderNumber}',
                                            style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                                      ),
                                      Expanded(flex: 3, child: Text(o.deliveryType, style: const TextStyle(color: navyBlue))),
                                      Expanded(flex: 2, child: Text(o.createdAt, style: TextStyle(color: navyBlue.withValues(alpha: 0.75)))),
                                      Expanded(
                                        flex: 2,
                                        child: Text('₹${o.total}',
                                            style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _statusBg(uiStatus),
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: Text(
                                              uiStatus,
                                              style: TextStyle(
                                                color: _statusFg(uiStatus),
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: DropdownButtonFormField<String>(
                                          initialValue: uiStatus,
                                          isDense: true,
                                          decoration: const InputDecoration(
                                            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          ),
                                          items: const [
                                            DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                                            DropdownMenuItem(value: 'Processing', child: Text('Processing')),
                                            DropdownMenuItem(value: 'Shipped', child: Text('Shipped')),
                                            DropdownMenuItem(value: 'Delivered', child: Text('Delivered')),
                                            DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                                          ],
                                          onChanged: (val) {
                                            if (val == null) return;
                                            updateOrderStatus(o.orderNumber, status: _mapToModelStatus(val));
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

