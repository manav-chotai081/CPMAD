import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminCustomersPage extends StatelessWidget {
  const AdminCustomersPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Customers & Queries',
            style: TextStyle(
              color: navyBlue,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const TabBar(
            isScrollable: true,
            labelColor: navyBlue,
            tabs: [
              Tab(text: 'Customers'),
              Tab(text: 'Support Queries'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              children: [
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .limit(500)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Unable to load customers.'),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text('No registered customers.'),
                      );
                    }
                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (_, index) {
                        final doc = docs[index];
                        final user = doc.data();
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            (user['name'] as String?)?.trim().isNotEmpty == true
                                ? user['name'] as String
                                : (user['email'] as String?) ?? 'Customer',
                          ),
                          subtitle: Text(
                            '${user['email'] ?? ''} • ${user['mobile'] ?? 'No mobile'}',
                          ),
                        );
                      },
                    );
                  },
                ),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('supportTickets')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Unable to load support queries.'),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(child: Text('No customer queries.'));
                    }
                    return ListView.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (_, index) {
                        final doc = docs[index];
                        final ticket = doc.data();
                        final status = (ticket['status'] as String?) ?? 'Open';
                        final resp = (ticket['adminResponse'] as String?) ?? '';
                        final replyBtn = OutlinedButton(
                          onPressed: () {
                            final replyCtrl = TextEditingController(
                              text: resp,
                            );
                            String nextStatus = status;
                            showDialog(
                              context: context,
                              builder: (ctx) => StatefulBuilder(
                                builder: (ctx, setDlg) => AlertDialog(
                                  title: const Text('Respond to Ticket'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        initialValue: nextStatus,
                                        decoration: const InputDecoration(
                                          labelText: 'Status',
                                        ),
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'Open',
                                            child: Text('Open'),
                                          ),
                                                DropdownMenuItem(
                                                  value: 'In Progress',
                                                  child: Text('In Progress'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 'Waiting for Customer',
                                                  child: Text(
                                                    'Waiting for Customer',
                                                  ),
                                                ),
                                                DropdownMenuItem(
                                                  value: 'Resolved',
                                                  child: Text('Resolved'),
                                                ),
                                                DropdownMenuItem(
                                                  value: 'Closed',
                                                  child: Text('Closed'),
                                                ),
                                              ],
                                              onChanged: (v) {
                                                if (v != null) {
                                                  setDlg(() => nextStatus = v);
                                                }
                                              },
                                            ),
                                            const SizedBox(height: 10),
                                            TextField(
                                              controller: replyCtrl,
                                              maxLines: 3,
                                              decoration: const InputDecoration(
                                                labelText: 'Admin Response',
                                              ),
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            onPressed: () async {
                                              await doc.reference.update({
                                                'status': nextStatus,
                                                'adminResponse':
                                                    replyCtrl.text.trim(),
                                                'updatedAt': FieldValue
                                                    .serverTimestamp(),
                                              });
                                              if (!context.mounted) return;
                                              Navigator.pop(ctx);
                                            },
                                            child: const Text('Save'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Reply'),
                        );
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 500;
                            final details = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (ticket['subject'] as String?)?.isNotEmpty ==
                                          true
                                      ? '${ticket['subject']} — ${ticket['message'] ?? ''}'
                                      : (ticket['message'] ??
                                            'Support request'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${ticket['email'] ?? 'Customer'} • $status${resp.isNotEmpty ? '\nReply: $resp' : ''}',
                                  style: TextStyle(
                                    color: navyBlue.withValues(alpha: 0.7),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            );
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: isNarrow
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        details,
                                        const SizedBox(height: 8),
                                        replyBtn,
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(child: details),
                                        const SizedBox(width: 12),
                                        replyBtn,
                                      ],
                                    ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
