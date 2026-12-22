import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminReviewsPage extends StatelessWidget {
  const AdminReviewsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reviews',
          style: TextStyle(
            color: navyBlue,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Moderate verified customer reviews.',
          style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('reviews')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Unable to load reviews.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No reviews yet.',
                    style: TextStyle(color: navyBlue),
                  ),
                );
              }
              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final review = doc.data();
                  final status = (review['status'] as String?) ?? 'Pending';
                  return ListTile(
                    title: Text(
                      '${review['productId'] ?? 'Product'} • ${review['rating'] ?? 0} ★',
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${review['userName'] ?? 'Customer'}: ${review['comment'] ?? ''}',
                    ),
                    trailing: PopupMenuButton<String>(
                      initialValue: status,
                      onSelected: (value) => doc.reference.update({
                        'status': value,
                        'updatedAt': FieldValue.serverTimestamp(),
                      }),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'Approved',
                          child: Text('Approve'),
                        ),
                        PopupMenuItem(value: 'Rejected', child: Text('Reject')),
                        PopupMenuItem(value: 'Pending', child: Text('Pending')),
                      ],
                      child: Chip(
                        label: Text(status),
                        backgroundColor: status == 'Approved'
                            ? Colors.green.shade50
                            : Colors.orange.shade50,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
