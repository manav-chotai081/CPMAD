import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/admin_state.dart';
import '../../services/shop_state.dart';

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Text(
          'Settings & Audit Logs',
          style: TextStyle(
            color: navyBlue,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Configure shop delivery, tax, and view security audit logs.',
          style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
          ),
          child: ValueListenableBuilder<bool>(
            valueListenable: gstInclusivePricing,
            builder: (context, inclusive, _) => SwitchListTile(
              title: const Text(
                'GST-Inclusive Pricing',
                style: TextStyle(color: navyBlue),
              ),
              value: inclusive,
              activeThumbColor: navyBlue,
              onChanged: (v) async {
                gstInclusivePricing.value = v;
                try {
                  await FirebaseFirestore.instance
                      .collection('shopSettings')
                      .doc('public')
                      .set({
                        'gstInclusivePricing': v,
                        'updatedAt': FieldValue.serverTimestamp(),
                      }, SetOptions(merge: true));
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to save GST setting: $e'),
                      backgroundColor: Colors.red.shade700,
                    ),
                  );
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Settings',
                style: TextStyle(
                  color: navyBlue,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: configuredGstin.value,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Business GSTIN',
                  hintText: '15-character GSTIN',
                ),
                onFieldSubmitted: (value) async {
                  final gstin = value.trim().toUpperCase();
                  if (RegExp(
                    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][0-9A-Z]Z[0-9A-Z]$',
                  ).hasMatch(gstin)) {
                    configuredGstin.value = gstin;
                    try {
                      await FirebaseFirestore.instance
                          .collection('shopSettings')
                          .doc('public')
                          .set({
                            'gstin': gstin,
                            'updatedAt': FieldValue.serverTimestamp(),
                          }, SetOptions(merge: true));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('GSTIN saved'),
                          backgroundColor: navyBlue,
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to save GSTIN: $e'),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: freeDeliveryThreshold.value,
                decoration: const InputDecoration(
                  labelText: 'Free delivery threshold',
                ),
                items: const [
                  DropdownMenuItem(value: 499, child: Text('₹499')),
                  DropdownMenuItem(value: 999, child: Text('₹999')),
                  DropdownMenuItem(value: 1499, child: Text('₹1499')),
                  DropdownMenuItem(value: 1999, child: Text('₹1999')),
                ],
                onChanged: (value) async {
                  if (value == null) return;
                  freeDeliveryThreshold.value = value;
                  await FirebaseFirestore.instance
                      .collection('shopSettings')
                      .doc('public')
                      .set({
                        'freeDeliveryThreshold': value,
                        'updatedAt': FieldValue.serverTimestamp(),
                      }, SetOptions(merge: true));
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: standardDeliveryFee.value,
                decoration: const InputDecoration(
                  labelText: 'Standard delivery fee',
                ),
                items: const [
                  DropdownMenuItem(value: 40, child: Text('₹40')),
                  DropdownMenuItem(value: 60, child: Text('₹60')),
                  DropdownMenuItem(value: 80, child: Text('₹80')),
                  DropdownMenuItem(value: 100, child: Text('₹100')),
                ],
                onChanged: (value) async {
                  if (value == null) return;
                  standardDeliveryFee.value = value;
                  await FirebaseFirestore.instance
                      .collection('shopSettings')
                      .doc('public')
                      .set({
                        'standardDeliveryFee': value,
                        'updatedAt': FieldValue.serverTimestamp(),
                      }, SetOptions(merge: true));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    return const Text('No admin actions recorded yet.');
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
                            subtitle: Text('${l.details} • ${l.actorEmail}'),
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
          ),
        ),
      ],
    );
  }
}
