import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import 'order_details_page.dart';

class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('My Orders'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
              Tab(text: 'Returned'),
            ],
          ),
        ),
        body: ValueListenableBuilder<List<OrderModel>>(
          valueListenable: orders,
          builder: (context, allOrders, _) {
            return TabBarView(
              children: ['Active', 'Completed', 'Cancelled', 'Returned'].map((
                status,
              ) {
                final filtered = allOrders
                    .where((o) => o.status == status)
                    .toList();
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'No $status orders',
                      style: const TextStyle(color: navyBlue),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final o = filtered[index];
                    return Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: navyBlue.withValues(alpha: 0.2),
                        ),
                      ),
                      child: ListTile(
                        title: Text(
                          'Order #${o.orderNumber}',
                          style: const TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${o.items.length} item(s) • ₹${o.total}\n${o.createdAt}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: navyBlue,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailsPage(order: o),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
