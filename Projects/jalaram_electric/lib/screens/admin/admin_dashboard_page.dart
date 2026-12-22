import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../services/shop_state.dart';
import '../../theme/app_theme.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  Future<int> _fetchCustomerCount(List<OrderModel> orderList) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .count()
          .get();
      return snap.count ?? 0;
    } catch (_) {
      return orderList.map((o) => o.address).toSet().length;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<OrderModel>>(
      valueListenable: orders,
      builder: (context, orderList, _) {
        return ValueListenableBuilder<List<Product>>(
          valueListenable: catalogProducts,
          builder: (context, products, _) {
            final totalSales = orderList.fold<int>(0, (s, o) => s + o.total);
            final pendingOrders = orderList
                .where((o) => o.status == 'Placed' || o.status == 'Active')
                .length;
            final completedOrders = orderList
                .where((o) => o.status == 'Delivered' || o.status == 'Completed')
                .length;
            final cancelledOrders =
                orderList.where((o) => o.status == 'Cancelled').length;
            final lowStock = products
                .where((p) => p.isLowStock || !p.inStock)
                .toList();
            final valuation = products.fold<int>(
              0,
              (s, p) => s + p.numericPrice * p.stockQty,
            );

            return ListView(
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Overview of Jalaram Electric store performance.',
                  style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _StatCard(
                      'Total Orders',
                      '${orderList.length}',
                      Icons.shopping_cart_outlined,
                    ),
                    _StatCard(
                      'Pending Orders',
                      '$pendingOrders',
                      Icons.pending_actions_outlined,
                    ),
                    _StatCard(
                      'Completed Orders',
                      '$completedOrders',
                      Icons.check_circle_outline,
                    ),
                    _StatCard(
                      'Cancelled Orders',
                      '$cancelledOrders',
                      Icons.cancel_outlined,
                    ),
                    _StatCard(
                      'Total Sales',
                      '₹$totalSales',
                      Icons.currency_rupee,
                    ),
                    _StatCard(
                      'Total Products',
                      '${products.length}',
                      Icons.category_outlined,
                    ),
                    FutureBuilder<int>(
                      future: _fetchCustomerCount(orderList),
                      builder: (context, snap) {
                        final count = snap.hasData
                            ? '${snap.data}'
                            : '${orderList.map((o) => o.address).toSet().length}';
                        return _StatCard(
                          'Customers',
                          count,
                          Icons.people_outline,
                        );
                      },
                    ),
                    _StatCard(
                      'Stock Valuation',
                      '₹$valuation',
                      Icons.inventory_2_outlined,
                    ),
                    _StatCard(
                      'Low / Out Stock',
                      '${lowStock.length}',
                      Icons.warning_amber_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Order Status Distribution Bar Chart
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order Status Overview',
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _MetricBar(
                        label: 'Pending',
                        count: pendingOrders,
                        total: orderList.length,
                        color: AppColors.warning,
                      ),
                      _MetricBar(
                        label: 'Completed',
                        count: completedOrders,
                        total: orderList.length,
                        color: AppColors.success,
                      ),
                      _MetricBar(
                        label: 'Cancelled',
                        count: cancelledOrders,
                        total: orderList.length,
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Recent Orders
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Orders',
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (orderList.isEmpty)
                        const Text(
                          'No recent orders yet.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ...orderList.take(5).map(
                        (o) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.surfaceLight,
                            child: const Icon(
                              Icons.receipt_long,
                              color: navyBlue,
                              size: 18,
                            ),
                          ),
                          title: Text(
                            '#${o.orderNumber} • ₹${o.total}',
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text('${o.paymentMethod} • ${o.createdAt}'),
                          trailing: Chip(
                            label: Text(
                              o.status,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Low Stock Alerts',
                        style: TextStyle(
                          color: navyBlue,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (lowStock.isEmpty)
                        const Text(
                          'All products sufficiently stocked.',
                          style: TextStyle(color: Colors.green),
                        ),
                      ...lowStock.map(
                        (p) => ListTile(
                          leading: Icon(
                            Icons.warning_amber,
                            color: Colors.orange.shade800,
                          ),
                          title: Text(
                            p.title,
                            style: const TextStyle(color: navyBlue),
                          ),
                          subtitle: Text('SKU: ${p.sku}'),
                          trailing: Text(
                            '${p.stockQty} left',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    return Container(
      width: 210,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.electricBlue, size: 22),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              color: navyBlue.withValues(alpha: 0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: navyBlue,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _MetricBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.navyBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
