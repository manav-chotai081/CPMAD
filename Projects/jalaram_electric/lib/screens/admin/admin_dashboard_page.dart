import 'package:flutter/material.dart';
import '../../services/shop_state.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<OrderModel>>(
      valueListenable: orders,
      builder: (context, orderList, _) {
        return ValueListenableBuilder<List<Product>>(
          valueListenable: catalogProducts,
          builder: (context, products, _) {
            final totalSales = orderList.fold<int>(0, (s, o) => s + o.total);
            final lowStock = products.where((p) => p.isLowStock || !p.inStock).toList();
            final valuation = products.fold<int>(0, (s, p) => s + p.numericPrice * p.stockQty);

            return ListView(
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold),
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
                    _StatCard('Total Orders', '${orderList.length}', Icons.shopping_cart_outlined),
                    _StatCard('Total Revenue', '₹$totalSales', Icons.currency_rupee),
                    _StatCard('Stock Valuation', '₹$valuation', Icons.inventory_2_outlined),
                    _StatCard('Low / Out Stock', '${lowStock.length}', Icons.warning_amber_outlined),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Low Stock Alerts',
                        style: TextStyle(color: navyBlue, fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      if (lowStock.isEmpty)
                        const Text('All products sufficiently stocked.',
                            style: TextStyle(color: Colors.green)),
                      ...lowStock.map(
                        (p) => ListTile(
                          leading: Icon(Icons.warning_amber, color: Colors.orange.shade800),
                          title: Text(p.title, style: const TextStyle(color: navyBlue)),
                          subtitle: Text('SKU: ${p.sku}'),
                          trailing: Text(
                            '${p.stockQty} left',
                            style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold),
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
        border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: navyBlue),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(color: navyBlue.withValues(alpha: 0.7), fontSize: 13)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: navyBlue, fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

