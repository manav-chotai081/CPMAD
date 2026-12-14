import 'package:flutter/material.dart';
import '../../services/admin_state.dart';

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Text('Settings & Audit Logs',
            style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
        Text('Configure shop delivery, tax, and view security audit logs.',
            style: TextStyle(color: navyBlue.withValues(alpha: 0.7))),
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
              title: const Text('GST-Inclusive Pricing', style: TextStyle(color: navyBlue)),
              value: inclusive,
              activeThumbColor: navyBlue,
              onChanged: (v) => gstInclusivePricing.value = v,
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
              const Text('Audit Logs',
                  style: TextStyle(color: navyBlue, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ValueListenableBuilder<List<AuditLogEntry>>(
                valueListenable: auditLogs,
                builder: (context, logs, _) {
                  if (logs.isEmpty) return const Text('No admin actions recorded yet.');
                  return Column(
                    children: logs
                        .map(
                          (l) => ListTile(
                            title: Text(l.action,
                                style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                            subtitle: Text('${l.details} • ${l.actorEmail}'),
                            trailing: Text(l.timestamp, style: const TextStyle(fontSize: 11)),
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

