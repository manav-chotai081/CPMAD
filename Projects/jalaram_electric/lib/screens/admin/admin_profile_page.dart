import 'package:flutter/material.dart';
import '../../services/auth_state.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserAccount?>(
      valueListenable: currentUser,
      builder: (context, user, _) {
        if (user == null) {
          return const Center(child: Text('No administrator is signed in.'));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Profile',
              style: TextStyle(
                color: navyBlue,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Manage your administrator account details.',
              style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: navyBlue,
                        child: Icon(
                          Icons.admin_panel_settings,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name.isEmpty ? 'Store Owner' : user.name,
                              style: const TextStyle(
                                color: navyBlue,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${user.email} • Role: ${currentUserRole.value.toUpperCase()}',
                              style: TextStyle(
                                color: navyBlue.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/edit-profile'),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Admin Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
