import 'package:flutter/material.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';
import '../../services/invoice_download_service.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _dateFilter = 'All Time';

  List<OrderModel> _filterOrders(List<OrderModel> all) {
    if (_dateFilter == 'All Time') return all;
    final now = DateTime.now();
    return all.where((o) {
      final parsed = DateTime.tryParse(o.createdAt.replaceAll(' ', 'T'));
      if (parsed == null) return true;
      final diff = now.difference(parsed).inDays;
      if (_dateFilter == 'Today') return diff == 0;
      if (_dateFilter == 'Last 7 Days') return diff <= 7;
      if (_dateFilter == 'Last 30 Days') return diff <= 30;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<OrderModel>>(
      valueListenable: orders,
      builder: (context, allOrders, _) {
        final filtered = _filterOrders(allOrders);
        final grossSales = filtered.fold<int>(0, (s, o) => s + o.total);
        final gstTotal = (grossSales * 18 / 118).round();
        final taxableValue = grossSales - gstTotal;
        final cgst = gstTotal ~/ 2;
        final sgst = gstTotal - cgst;

        final paidSettlement = filtered
            .where((o) => o.paymentStatus == 'Paid')
            .fold<int>(0, (s, o) => s + o.total);
        final codPending = filtered
            .where((o) => o.paymentStatus.contains('COD'))
            .fold<int>(0, (s, o) => s + o.total);

        return ListView(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analytics, GST & Reports',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text('Sales, GST breakdown, settlements, and stock history.'),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButton<String>(
                      value: _dateFilter,
                      items: const [
                        DropdownMenuItem(value: 'All Time', child: Text('All Time')),
                        DropdownMenuItem(value: 'Today', child: Text('Today')),
                        DropdownMenuItem(value: 'Last 7 Days', child: Text('Last 7 Days')),
                        DropdownMenuItem(value: 'Last 30 Days', child: Text('Last 30 Days')),
                      ],
                      onChanged: (v) =>
                          setState(() => _dateFilter = v ?? 'All Time'),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final csv = exportOrdersCsv();
                        final saved = await downloadCsvFile(
                          'jalaram-sales-${DateTime.now().millisecondsSinceEpoch}.csv',
                          csv,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Exported $saved'),
                            backgroundColor: navyBlue,
                          ),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Export CSV'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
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
                  Text(
                    'GST & Settlement Report ($_dateFilter)',
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Orders in Range: ${filtered.length}'),
                  Text('Gross Sales (incl. GST): ₹$grossSales'),
                  Text('Taxable Value: ₹$taxableValue'),
                  Text('CGST (9%): ₹$cgst • SGST (9%): ₹$sgst • Total GST: ₹$gstTotal'),
                  const Divider(height: 20),
                  Text('Verified Online Settlements (Paid): ₹$paidSettlement'),
                  Text('Pending COD Collections: ₹$codPending'),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                    const Text(
                      'Stock Movement History',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (moves.isEmpty) const Text('No stock adjustments yet.'),
                    ...moves.map(
                      (m) => ListTile(
                        title: Text(
                          '${m.productTitle} (${m.delta > 0 ? '+${m.delta}' : m.delta})',
                          style: const TextStyle(color: navyBlue),
                        ),
                        subtitle: Text('${m.reason} • ${m.actorEmail}'),
                        trailing: Text(
                          m.timestamp,
                          style: const TextStyle(fontSize: 11),
                        ),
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
                final valuation = products.fold<int>(
                  0,
                  (s, p) => s + p.numericPrice * p.stockQty,
                );
                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                  ),
                  child: Text(
                    'Total Inventory Valuation: ₹$valuation',
                    style: const TextStyle(
                      color: navyBlue,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
