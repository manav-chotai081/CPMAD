import 'package:firebase_core/firebase_core.dart';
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
  int _currentPage = 0;
  static const int _pageSize = 10;

  final List<OrderModel> _cursorOrders = [];
  bool _loadingCursor = false;
  bool _hasMoreCursor = false;
  bool _firestoreActive = false;

  @override
  void initState() {
    super.initState();
    startAdminOrdersListener();
    _loadAdminOrderPage(reset: true);
  }

  Future<void> _loadAdminOrderPage({bool reset = false}) async {
    if (_loadingCursor || Firebase.apps.isEmpty) return;
    setState(() {
      _loadingCursor = true;
      _firestoreActive = false;
      if (reset) {
        _cursorOrders.clear();
        _hasMoreCursor = true;
      }
    });
    try {
      await loadAdminOrders();
      if (!mounted) return;
      setState(() {
        _hasMoreCursor = false;
      });
    } catch (_) {
      if (mounted) setState(() => _hasMoreCursor = false);
    } finally {
      if (mounted) setState(() => _loadingCursor = false);
    }
  }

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
    if (o.status == 'Dispatched' || o.status == 'Out for Delivery') {
      return 'Shipped';
    }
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
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Orders',
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Track and process client purchases.',
                    style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Refresh orders',
              onPressed: () {
                startAdminOrdersListener();
                _loadAdminOrderPage(reset: true);
              },
              icon: const Icon(Icons.refresh, color: navyBlue),
            ),
          ],
        ),
        ValueListenableBuilder<String?>(
          valueListenable: adminOrdersError,
          builder: (context, err, _) {
            if (err == null || err.isEmpty) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                err,
                style: TextStyle(color: Colors.red.shade800, fontSize: 12),
              ),
            );
          },
        ),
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
                    onTap: () {
                      setState(() {
                        _selectedFilter = f;
                        _currentPage = 0;
                      });
                      if (_firestoreActive) {
                        _loadAdminOrderPage(reset: true);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? navyBlue.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          color: active
                              ? navyBlue
                              : navyBlue.withValues(alpha: 0.7),
                          fontWeight: active
                              ? FontWeight.bold
                              : FontWeight.w500,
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
              final source = _firestoreActive ? _cursorOrders : allOrders;
              final filtered = _selectedFilter == 'All'
                  ? source
                  : source
                        .where((o) => _displayStatus(o) == _selectedFilter)
                        .toList();
              final totalPages =
                  filtered.isEmpty ? 1 : (filtered.length / _pageSize).ceil();
              final safePage = _currentPage.clamp(0, totalPages - 1);
              final pageItems =
                  filtered.skip(safePage * _pageSize).take(_pageSize).toList();

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: navyBlue.withValues(alpha: 0.06),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Order ID',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              'Delivery',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Date',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Amount',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Status',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Process Status',
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'No orders in this category.',
                                style: TextStyle(color: navyBlue),
                              ),
                            )
                          : ListView.separated(
                              itemCount: pageItems.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: navyBlue.withValues(alpha: 0.1),
                              ),
                              itemBuilder: (context, index) {
                                final o = pageItems[index];
                                final uiStatus = _displayStatus(o);
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          '#${o.orderNumber}',
                                          style: const TextStyle(
                                            color: navyBlue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 3,
                                        child: Text(
                                          o.deliveryType,
                                          style: const TextStyle(
                                            color: navyBlue,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          o.createdAt,
                                          style: TextStyle(
                                            color: navyBlue.withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          '₹${o.total}',
                                          style: const TextStyle(
                                            color: navyBlue,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _statusBg(uiStatus),
                                              borderRadius:
                                                  BorderRadius.circular(14),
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
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 6,
                                                ),
                                          ),
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'Pending',
                                              child: Text('Pending'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Processing',
                                              child: Text('Processing'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Shipped',
                                              child: Text('Shipped'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Delivered',
                                              child: Text('Delivered'),
                                            ),
                                            DropdownMenuItem(
                                              value: 'Cancelled',
                                              child: Text('Cancelled'),
                                            ),
                                          ],
                                          onChanged: (val) async {
                                            if (val == null) return;
                                            final status = _mapToModelStatus(
                                              val,
                                            );
                                            final error =
                                                await transitionOrderStatus(
                                                  documentId: o.documentId,
                                                  targetStatus: status,
                                                  reason: 'Updated by admin',
                                                );
                                            if (!context.mounted) return;
                                            if (error != null) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(error),
                                                  backgroundColor:
                                                      Colors.red.shade700,
                                                ),
                                              );
                                              return;
                                            }
                                            updateOrderStatus(
                                              o.orderNumber,
                                              status: status,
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
                    if (totalPages > 1 || _hasMoreCursor)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: safePage > 0
                                  ? () => setState(() => _currentPage = safePage - 1)
                                  : null,
                              child: const Text('Previous'),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Page ${safePage + 1} of $totalPages',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: safePage < totalPages - 1
                                  ? () => setState(() => _currentPage = safePage + 1)
                                  : null,
                              child: const Text('Next'),
                            ),
                            if (_hasMoreCursor) ...[
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: _loadingCursor
                                    ? null
                                    : () => _loadAdminOrderPage(),
                                child: Text(
                                  _loadingCursor ? 'Loading...' : 'Load More',
                                ),
                              ),
                            ],
                          ],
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
