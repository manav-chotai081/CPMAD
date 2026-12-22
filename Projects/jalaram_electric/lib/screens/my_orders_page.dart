import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/shop_state.dart';
import 'order_details_page.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  static const int _pageSize = 10;

  final List<OrderModel> _pagedOrders = [];
  DocumentSnapshot<Map<String, dynamic>>? _lastDoc;
  bool _loading = false;
  bool _hasMore = false;
  bool _firestoreActive = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
  }

  Future<void> _loadPage({bool reset = false}) async {
    if (_loading) return;
    if (Firebase.apps.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() {
      _loading = true;
      _error = null;
      _firestoreActive = true;
      if (reset) {
        _pagedOrders.clear();
        _lastDoc = null;
        _hasMore = true;
      }
    });

    try {
      var query = FirebaseFirestore.instance
          .collection('orders')
          .where('userId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);

      if (_lastDoc != null) {
        query = query.startAfterDocument(_lastDoc!);
      }

      final snap = await query.get();
      if (!mounted) return;
      final fetched = snap.docs.map(orderFromFirestoreDoc).toList();
      final existingIds = _pagedOrders.map((o) => o.documentId).toSet();
      final unique = fetched
          .where((o) => !existingIds.contains(o.documentId))
          .toList();

      setState(() {
        _pagedOrders.addAll(unique);
        _lastDoc = snap.docs.isNotEmpty ? snap.docs.last : _lastDoc;
        _hasMore = snap.docs.length == _pageSize;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load orders: $e';
        _hasMore = false;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('my_orders')),
          actions: [
            if (_firestoreActive)
              IconButton(
                tooltip: 'Refresh orders',
                icon: const Icon(Icons.refresh),
                onPressed: _loading ? null : () => _loadPage(reset: true),
              ),
          ],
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
          builder: (context, localOrders, _) {
            final source = _firestoreActive ? _pagedOrders : localOrders;

            if (_error != null && source.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _loadPage(reset: true),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (_loading && source.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              children: ['Active', 'Completed', 'Cancelled', 'Returned'].map((
                status,
              ) {
                final filtered = source
                    .where((o) => normalizeOrderStatus(o.status) == status)
                    .toList();
                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => _loadPage(reset: true),
                    child: ListView(
                      children: [
                        SizedBox(
                          height: 260,
                          child: Center(
                            child: Text(
                              'No $status orders',
                              style: TextStyle(color: cs.onSurface),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => _loadPage(reset: true),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length + (_hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == filtered.length) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: OutlinedButton(
                              onPressed:
                                  _loading ? null : () => _loadPage(),
                              child: Text(
                                _loading ? 'Loading...' : 'Load More Orders',
                              ),
                            ),
                          ),
                        );
                      }
                      final o = filtered[index];
                      return Card(
                        color: Theme.of(context).cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: cs.onSurface.withValues(alpha: 0.16),
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            'Order #${o.orderNumber}',
                            style: TextStyle(
                              color: cs.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${o.items.length} item(s) • ₹${o.total} • ${o.paymentStatus}\n${o.createdAt}',
                          ),
                          isThreeLine: true,
                          trailing: Icon(
                            Icons.chevron_right,
                            color: cs.onSurface,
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
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}
