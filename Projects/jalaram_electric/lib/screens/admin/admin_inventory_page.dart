import 'package:flutter/material.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminInventoryPage extends StatefulWidget {
  const AdminInventoryPage({super.key});

  @override
  State<AdminInventoryPage> createState() => _AdminInventoryPageState();
}

class _AdminInventoryPageState extends State<AdminInventoryPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  String _search = '';
  String _stockFilter = 'All';

  void _showAdjustStockDialog(Product p) {
    final formKey = GlobalKey<FormState>();
    final deltaCtrl = TextEditingController(text: '10');
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adjust Stock • ${p.sku}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current Stock: ${p.stockQty}'),
              const SizedBox(height: 10),
              TextFormField(
                controller: deltaCtrl,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                decoration: const InputDecoration(
                  labelText: 'Quantity Change (+ or -) *',
                ),
                validator: (v) {
                  final val = int.tryParse((v ?? '').trim());
                  if (val == null || val == 0) return 'Enter non-zero integer';
                  if (p.stockQty + val < 0) return 'Resulting stock < 0';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Reason *'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Reason required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final err = adminAdjustStock(
                productId: p.id,
                delta: int.parse(deltaCtrl.text.trim()),
                reason: reasonCtrl.text.trim(),
              );
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Stock adjusted'),
                  backgroundColor: err != null ? Colors.red.shade700 : navyBlue,
                ),
              );
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showAddSupplierDialog() {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final gstinCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Wires & Cables');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Supplier'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Supplier Name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: '10-digit Phone *'),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Valid phone required'
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: gstinCtrl,
                  decoration: const InputDecoration(labelText: 'GSTIN'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: catCtrl,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final err = adminAddSupplier(
                name: nameCtrl.text,
                phone: phoneCtrl.text,
                gstin: gstinCtrl.text,
                category: catCtrl.text,
              );
              if (!mounted) return;
              if (err != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(err),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
                return;
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCreatePoDialog(List<SupplierModel> supList) {
    if (supList.isEmpty) return;
    final formKey = GlobalKey<FormState>();
    String selectedSup = supList.first.name;
    final itemsCtrl = TextEditingController();
    final costCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Create Purchase Order'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedSup,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Supplier *'),
                    items: supList
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.name,
                            child: Text(s.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedSup = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: itemsCtrl,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'Items & Quantities *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: costCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Total Cost (₹) *'),
                    validator: (v) {
                      final val = int.tryParse((v ?? '').trim());
                      if (val == null || val <= 0) return 'Enter amount > 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final err = adminCreatePurchaseOrder(
                  supplierName: selectedSup,
                  itemsSummary: itemsCtrl.text,
                  totalCost: int.parse(costCtrl.text.trim()),
                );
                if (!mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(err),
                      backgroundColor: Colors.red.shade700,
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx);
              },
              child: const Text('Submit PO'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inventory, Suppliers & POs',
            style: TextStyle(
              color: fg,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          TabBar(
            labelColor: fg,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Stock & Movements'),
              Tab(text: 'Suppliers'),
              Tab(text: 'Purchase Orders'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Stock & Movements
                Column(
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 240,
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search SKU or product...',
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (v) => setState(() => _search = v),
                          ),
                        ),
                        ...['All', 'Low Stock', 'Out of Stock'].map((f) {
                          return ChoiceChip(
                            label: Text(f),
                            selected: _stockFilter == f,
                            onSelected: (_) => setState(() => _stockFilter = f),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ValueListenableBuilder<List<Product>>(
                        valueListenable: catalogProducts,
                        builder: (context, products, _) {
                          final q = _search.trim().toLowerCase();
                          final filtered = products.where((p) {
                            if (q.isNotEmpty &&
                                !p.title.toLowerCase().contains(q) &&
                                !p.sku.toLowerCase().contains(q)) {
                              return false;
                            }
                            if (_stockFilter == 'Low Stock' && !p.isLowStock) {
                              return false;
                            }
                            if (_stockFilter == 'Out of Stock' && p.inStock) {
                              return false;
                            }
                            return true;
                          }).toList();
                          return ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, idx) {
                              final p = filtered[idx];
                              return ListTile(
                                title: Text(p.title),
                                subtitle: Text(
                                  'SKU: ${p.sku} • Stock: ${p.stockQty}',
                                ),
                                trailing: OutlinedButton(
                                  onPressed: () => _showAdjustStockDialog(p),
                                  child: const Text('Adjust'),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                // Tab 2: Suppliers
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddSupplierDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Supplier'),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ValueListenableBuilder<List<SupplierModel>>(
                        valueListenable: suppliers,
                        builder: (context, list, _) {
                          return ListView.separated(
                            itemCount: list.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, idx) {
                              final s = list[idx];
                              return ListTile(
                                title: Text(s.name),
                                subtitle: Text(
                                  '${s.category} • ${s.phone}${s.gstin.isNotEmpty ? ' • GSTIN: ${s.gstin}' : ''}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Delete supplier',
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: Colors.red.shade700,
                                  ),
                                  onPressed: () {
                                    final err = adminDeleteSupplier(s.id);
                                    if (err != null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(err),
                                          backgroundColor: Colors.red.shade700,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                // Tab 3: Purchase Orders
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showCreatePoDialog(suppliers.value),
                      icon: const Icon(Icons.add),
                      label: const Text('Create Purchase Order'),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ValueListenableBuilder<List<PurchaseOrderModel>>(
                        valueListenable: purchaseOrders,
                        builder: (context, list, _) {
                          if (list.isEmpty) {
                            return const Center(
                              child: Text('No purchase orders yet.'),
                            );
                          }
                          return ListView.separated(
                            itemCount: list.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, idx) {
                              final po = list[idx];
                              return ListTile(
                                title: Text('${po.poNumber} • ${po.supplierName}'),
                                subtitle: Text(
                                  '${po.itemsSummary} • ₹${po.totalCost} • ${po.status}',
                                ),
                                trailing: po.status != 'Received'
                                    ? ElevatedButton(
                                        onPressed: () =>
                                            adminMarkPoReceived(po.poNumber),
                                        child: const Text('Mark Received'),
                                      )
                                    : const Chip(label: Text('Received')),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

