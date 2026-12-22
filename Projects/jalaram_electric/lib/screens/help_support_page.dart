import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../services/auth_state.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _queryCtrl = TextEditingController();
  String _category = 'Order Issue';
  bool _submitting = false;

  static const List<String> _categories = [
    'Order Issue',
    'Delivery',
    'Return / Refund',
    'Product Inquiry',
    'Other',
  ];

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitTicket() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    if (!isLoggedIn.value) {
      Navigator.pushNamed(context, '/signin');
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _submitting = true);
    try {
      await FirebaseFirestore.instance.collection('supportTickets').add({
        'userId': uid,
        'email': currentUser.value?.email ?? '',
        'category': _category,
        'subject': _subjectCtrl.text.trim(),
        'message': _queryCtrl.text.trim(),
        'status': 'Open',
        'adminResponse': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      _subjectCtrl.clear();
      _queryCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Support ticket submitted! Status: Open'),
          backgroundColor: navyBlue,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to submit ticket: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = cs.onSurface;
    final uid = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid
        : null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Frequently Asked Questions',
            style: TextStyle(
              color: fg,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            title: Text('How do I track my order?', style: TextStyle(color: fg)),
            children: const [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Go to My Orders → select your order → tap Track Order.',
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('What is the return policy?', style: TextStyle(color: fg)),
            children: const [
              Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Eligible delivered items can submit a return request from Order Details → Return / Refund.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Submit a Support Ticket',
            style: TextStyle(
              color: fg,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Subject *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Subject is required'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _queryCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Describe your issue or order ID *',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Please provide at least 5 characters'
                      : null,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _submitting ? null : _submitTicket,
                    child: Text(
                      _submitting ? 'Submitting...' : 'Submit Support Request',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (uid != null) ...[
            const SizedBox(height: 24),
            Text(
              'My Support Tickets',
              style: TextStyle(
                color: fg,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('supportTickets')
                  .where('userId', isEqualTo: uid)
                  .orderBy('createdAt', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Text(
                    'No support tickets submitted yet.',
                    style: TextStyle(color: fg.withValues(alpha: 0.7)),
                  );
                }
                return Column(
                  children: docs.map((doc) {
                    final d = doc.data();
                    final status = (d['status'] as String?) ?? 'Open';
                    final response = (d['adminResponse'] as String?) ?? '';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(
                          '${d['subject'] ?? d['message'] ?? 'Support Ticket'}',
                          style: TextStyle(
                            color: fg,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${d['category'] ?? 'General'} • ${d['message'] ?? ''}',
                            ),
                            if (response.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Response: $response',
                                  style: const TextStyle(
                                    color: Color(0xFF1677E8),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: Chip(label: Text(status)),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
