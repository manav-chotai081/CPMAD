import 'package:flutter/material.dart';
import '../services/admin_state.dart';
import '../services/invoice_download_service.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';

class AdminPortalPage extends StatefulWidget {
  const AdminPortalPage({super.key});

  @override
  State<AdminPortalPage> createState() => _AdminPortalPageState();
}

class _AdminPortalPageState extends State<AdminPortalPage> {
  static const Color navyBlue = Color(0xFF001F54);
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: currentUserRole,
      builder: (context, role, _) {
        if (!isStaffOrAbove) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(title: const Text('Restricted Area')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.gpp_bad_outlined,
                      size: 72,
                      color: Colors.red.shade700,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Access Denied',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Owner, Admin, or Staff authorization is required.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (r) => false,
                      ),
                      child: const Text('Return to Home'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text('Admin & POS (${role.toUpperCase()})'),
            actions: [
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await signOutUser();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
                },
              ),
            ],
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: const [
              _DashboardTab(),
              _InventoryTab(),
              _OrdersTab(),
              _PosTab(),
              _SuppliersAuditTab(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _tabIndex,
            onTap: (i) => setState(() => _tabIndex = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_outlined),
                label: 'Inventory',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.point_of_sale),
                label: 'POS',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.admin_panel_settings_outlined),
                label: 'More',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();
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
            final lowStock = products
                .where((p) => p.isLowStock || !p.inStock)
                .toList();
            final valuation = products.fold<int>(
              0,
              (s, p) => s + p.numericPrice * p.stockQty,
            );

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _MetricCard('Total Orders', '${orderList.length}'),
                    _MetricCard('Total Sales', '₹$totalSales'),
                    _MetricCard('Stock Valuation', '₹$valuation'),
                    _MetricCard('Low/Out Stock', '${lowStock.length}'),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Low Stock Alerts',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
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
            );
          },
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  const _MetricCard(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    return Container(
      width: 160,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: navyBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: navyBlue.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: navyBlue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _InventoryTab extends StatelessWidget {
  const _InventoryTab();
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Product>>(
      valueListenable: catalogProducts,
      builder: (context, products, _) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final p = products[index];
            return Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
              ),
              child: ListTile(
                title: Text(
                  p.title,
                  style: const TextStyle(
                    color: navyBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'SKU: ${p.sku} • ${p.price} • Stock: ${p.stockQty}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.remove_circle_outline,
                        color: navyBlue,
                      ),
                      onPressed: () {
                        final err = adminAdjustStock(
                          productId: p.id,
                          delta: -1,
                          reason: 'Manual adjustment',
                        );
                        if (err != null) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(err)));
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: navyBlue,
                      ),
                      onPressed: () => adminAdjustStock(
                        productId: p.id,
                        delta: 5,
                        reason: 'Restock +5',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab();
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<OrderModel>>(
      valueListenable: orders,
      builder: (context, list, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Orders (${list.length})',
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final csv = exportOrdersCsv();
                      if (csv.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No permission to export CSV')),
                        );
                        return;
                      }
                      final saved = await downloadCsvFile('orders_export.csv', csv);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('CSV exported: $saved'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export CSV'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text(
                        'No orders yet.',
                        style: TextStyle(color: navyBlue),
                      ),
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final o = list[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            title: Text(
                              '#${o.orderNumber} • ₹${o.total}',
                              style: const TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('${o.status} • ${o.paymentStatus}'),
                            trailing: PopupMenuButton<String>(
                              onSelected: (target) => updateOrderStatus(
                                o.orderNumber,
                                status: target,
                              ),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'Confirmed',
                                  child: Text('Mark Confirmed'),
                                ),
                                PopupMenuItem(
                                  value: 'Packed',
                                  child: Text('Mark Packed'),
                                ),
                                PopupMenuItem(
                                  value: 'Dispatched',
                                  child: Text('Mark Dispatched'),
                                ),
                                PopupMenuItem(
                                  value: 'Delivered',
                                  child: Text('Mark Delivered'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PosTab extends StatefulWidget {
  const _PosTab();

  @override
  State<_PosTab> createState() => _PosTabState();
}

class _PosTabState extends State<_PosTab> {
  static const Color navyBlue = Color(0xFF001F54);
  String _paymentMode = 'Cash';
  final Map<String, int> _posCart = {};

  int get _posTotal {
    int total = 0;
    for (final entry in _posCart.entries) {
      final p = catalogProducts.value.firstWhere((e) => e.id == entry.key);
      total += p.numericPrice * entry.value;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ValueListenableBuilder<List<Product>>(
            valueListenable: catalogProducts,
            builder: (context, products, _) {
              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final p = products[index];
                  final qty = _posCart[p.id] ?? 0;
                  return ListTile(
                    title: Text(
                      '${p.title} (${p.sku})',
                      style: const TextStyle(color: navyBlue),
                    ),
                    subtitle: Text('${p.price} • Stock: ${p.stockQty}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, color: navyBlue),
                          onPressed: qty > 0
                              ? () => setState(() => _posCart[p.id] = qty - 1)
                              : null,
                        ),
                        Text(
                          '$qty',
                          style: const TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, color: navyBlue),
                          onPressed: p.stockQty > qty
                              ? () => setState(() => _posCart[p.id] = qty + 1)
                              : null,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DropdownButton<String>(
                value: _paymentMode,
                items: const [
                  DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                  DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                  DropdownMenuItem(value: 'Card', child: Text('Card')),
                ],
                onChanged: (v) => setState(() => _paymentMode = v ?? 'Cash'),
              ),
              Text(
                'POS Total: ₹$_posTotal',
                style: const TextStyle(
                  color: navyBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              ElevatedButton(
                onPressed: _posTotal > 0
                    ? () {
                        for (final entry in _posCart.entries) {
                          if (entry.value > 0) {
                            adminAdjustStock(
                              productId: entry.key,
                              delta: -entry.value,
                              reason: 'POS Sale ($_paymentMode)',
                            );
                          }
                        }
                        setState(() => _posCart.clear());
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'POS Bill generated & stock deducted.',
                            ),
                            backgroundColor: navyBlue,
                          ),
                        );
                      }
                    : null,
                child: const Text('Bill Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SuppliersAuditTab extends StatelessWidget {
  const _SuppliersAuditTab();
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Suppliers & Purchase Orders',
          style: TextStyle(
            color: navyBlue,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<List<SupplierModel>>(
          valueListenable: suppliers,
          builder: (context, list, _) => Column(
            children: list
                .map(
                  (s) => ListTile(
                    leading: const Icon(
                      Icons.local_shipping_outlined,
                      color: navyBlue,
                    ),
                    title: Text(
                      s.name,
                      style: const TextStyle(color: navyBlue),
                    ),
                    subtitle: Text('GSTIN: ${s.gstin} • ${s.phone}'),
                  ),
                )
                .toList(),
          ),
        ),
        const Divider(height: 24),
        const Text(
          'Audit Logs',
          style: TextStyle(
            color: navyBlue,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<List<AuditLogEntry>>(
          valueListenable: auditLogs,
          builder: (context, logs, _) {
            if (logs.isEmpty) {
              return const Text('No admin actions recorded in this session.');
            }
            return Column(
              children: logs
                  .map(
                    (l) => ListTile(
                      title: Text(
                        l.action,
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text('${l.details} (${l.actorEmail})'),
                      trailing: Text(
                        l.timestamp,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
