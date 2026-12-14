import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: navyBlue,
            child: Icon(Icons.person, size: 42, color: Colors.white),
          ),
          const SizedBox(height: 12),
          const Text(
            'Jalaram Electric',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navyBlue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          _ProfileTile(
            icon: Icons.store_outlined,
            title: 'Store Details',
            subtitle: 'Electricals & Hardware',
          ),
          _ProfileTile(
            icon: Icons.phone_outlined,
            title: 'Contact',
            subtitle: '+91 98765 43210',
          ),
          _ProfileTile(
            icon: Icons.location_on_outlined,
            title: 'Location',
            subtitle: 'Main Market Road',
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF001F54);
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
      ),
      child: ListTile(
        leading: Icon(icon, color: navyBlue),
        title: Text(
          title,
          style: const TextStyle(color: navyBlue, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
        ),
      ),
    );
  }
}
