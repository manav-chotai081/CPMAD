import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  Future<void> _launch(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open external application.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Contact Us')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ContactTile(
            Icons.store_outlined,
            'Shop Address',
            '12, Jalaram Nagar, Main Market Road, Rajkot - 360001',
            onTap: () => _launch(
              context,
              'https://www.google.com/maps/search/?api=1&query=Rajkot+Gujarat',
            ),
          ),
          _ContactTile(
            Icons.phone_outlined,
            'Phone',
            '+91 98765 43210',
            onTap: () => _launch(context, 'tel:+919876543210'),
          ),
          _ContactTile(
            Icons.email_outlined,
            'Email',
            'support@jalaramelectric.com',
            onTap: () => _launch(context, 'mailto:support@jalaramelectric.com'),
          ),
          const _ContactTile(
            Icons.access_time,
            'Business Hours',
            'Mon – Sat: 9:00 AM – 8:00 PM',
          ),
          _ContactTile(
            Icons.chat_outlined,
            'WhatsApp',
            '+91 98765 43210 (Tap to chat)',
            onTap: () => _launch(context, 'https://wa.me/919876543210'),
          ),
          _ContactTile(
            Icons.map_outlined,
            'Directions',
            'Near Main Market Circle, Rajkot, Gujarat',
            onTap: () => _launch(
              context,
              'https://www.google.com/maps/search/?api=1&query=Rajkot+Gujarat',
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  const _ContactTile(this.icon, this.title, this.subtitle, {this.onTap});

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        leading: Icon(icon, color: navyBlue),
        title: Text(
          title,
          style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: navyBlue.withValues(alpha: 0.8)),
        ),
        trailing: onTap != null
            ? const Icon(Icons.open_in_new, size: 18, color: navyBlue)
            : null,
        onTap: onTap,
      ),
    );
  }
}
