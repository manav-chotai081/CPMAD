import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/store_config.dart';
import '../services/app_settings.dart';
import '../widgets/app_footer.dart';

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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(tr('contact_us'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _ContactTile(
            Icons.person_outline,
            'Contact Person',
            StoreConfig.contactPerson,
          ),
          _ContactTile(
            Icons.store_outlined,
            'Shop Address (Tap for Google Maps)',
            StoreConfig.address,
            onTap: () => _launch(context, StoreConfig.googleMapsUrl),
          ),
          _ContactTile(
            Icons.phone_outlined,
            'Phone',
            StoreConfig.phone,
            onTap: () => _launch(context, StoreConfig.phoneTel),
          ),
          _ContactTile(
            Icons.email_outlined,
            'Email',
            StoreConfig.email,
            onTap: () => _launch(context, StoreConfig.emailMailto),
          ),
          const _ContactTile(
            Icons.access_time,
            'Working Hours',
            StoreConfig.businessHours,
          ),
          _ContactTile(
            Icons.map_outlined,
            'Google Maps Location',
            'Sanganva Chowk, Diwanpara, Rajkot (Open Maps)',
            onTap: () => _launch(context, StoreConfig.googleMapsUrl),
          ),
          const AppFooter(),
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
    final cs = Theme.of(context).colorScheme;
    final fg = cs.onSurface;
    return Card(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: fg.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        leading: Icon(icon, color: cs.primary),
        title: Text(
          title,
          style: TextStyle(color: fg, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: fg.withValues(alpha: 0.8)),
        ),
        trailing: onTap != null
            ? Icon(Icons.open_in_new, size: 18, color: cs.primary)
            : null,
        onTap: onTap,
      ),
    );
  }
}
