import 'package:flutter/material.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminAnalyticsPage extends StatelessWidget {
  const AdminAnalyticsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Analytics & Reports',
                    style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
                Text('Sales, stock valuation, and supplier purchase orders.'),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                final csv = exportOrdersCsv();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Exported CSV (${csv.length} bytes)'), backgroundColor: navyBlue),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Export CSV'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<List<StockMovement>>(
          valueListenable: stockMovements,
          builder: (context, moves, _) => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Stock Movement History',
                    style: TextStyle(color: navyBlue, fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (moves.isEmpty) const Text('No stock adjustments yet.'),
                ...moves.map(
                  (m) => ListTile(
                    title: Text('${m.productTitle} (${m.delta > 0 ? '+${m.delta}' : m.delta})',
                        style: const TextStyle(color: navyBlue)),
                    subtitle: Text('${m.reason} • ${m.actorEmail}'),
                    trailing: Text(m.timestamp, style: const TextStyle(fontSize: 11)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<Product>>(
          valueListenable: catalogProducts,
          builder: (context, products, _) {
            final valuation = products.fold<int>(0, (s, p) => s + p.numericPrice * p.stockQty);
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
              ),
              child: Text(
                'Total Inventory Valuation: ₹$valuation',
                style: const TextStyle(color: navyBlue, fontSize: 17, fontWeight: FontWeight.bold),
              ),
            );
          },
        ),
      ],
    );
  }
}

