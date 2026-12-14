import 'package:flutter/material.dart';
import '../../services/auth_state.dart';

class AdminCustomersPage extends StatelessWidget {
  const AdminCustomersPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final user = currentUser.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Customers', style: TextStyle(color: navyBlue, fontSize: 28, fontWeight: FontWeight.bold)),
        Text('Registered accounts and role assignments.',
            style: TextStyle(color: navyBlue.withValues(alpha: 0.7))),
        const SizedBox(height: 20),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
            ),
            child: ListView(
              children: [
                if (user != null)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: navyBlue,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(user.name.isEmpty ? user.email : user.name,
                        style: const TextStyle(color: navyBlue, fontWeight: FontWeight.bold)),
                    subtitle: Text('${user.email} • Role: ${currentUserRole.value}'),
                  ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline, color: navyBlue),
                  title: Text('Firestore Users & Roles', style: TextStyle(color: navyBlue)),
                  subtitle: Text('Admin roles are enforced via Firestore /roles/{uid} and custom claims.'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

