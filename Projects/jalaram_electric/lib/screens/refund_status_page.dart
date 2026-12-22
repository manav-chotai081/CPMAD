import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class RefundStatusPage extends StatelessWidget {
  const RefundStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid
        : null;
    if (uid == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Refund Status')),
        body: const Center(
          child: Text('Please sign in to view your refund status.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Refund Status')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('refunds')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load refund status.'),
            );
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.assignment_return_outlined,
                      size: 56,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No refund requests yet.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final status = (data['status'] as String?) ?? 'Requested';
              final amount = (data['amount'] as num?)?.toInt() ?? 0;
              final orderNumber = (data['orderNumber'] as String?) ?? '';
              final reason = (data['reason'] as String?) ?? '';
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.assignment_return_outlined),
                  title: Text(
                    orderNumber.isNotEmpty
                        ? 'Order #$orderNumber • ₹$amount'
                        : 'Refund ₹$amount',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    reason.isNotEmpty ? '$status — $reason' : status,
                  ),
                  trailing: Chip(label: Text(status)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

