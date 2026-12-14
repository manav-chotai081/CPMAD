import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/auth_state.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const Color navyBlue = Color(0xFF001F54);
  bool _orderNotifs = true;
  bool _offerNotifs = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text(
              'Order Updates',
              style: TextStyle(color: navyBlue),
            ),
            value: _orderNotifs,
            activeThumbColor: navyBlue,
            onChanged: (v) => setState(() => _orderNotifs = v),
          ),
          SwitchListTile(
            title: const Text(
              'Offers & Deals',
              style: TextStyle(color: navyBlue),
            ),
            value: _offerNotifs,
            activeThumbColor: navyBlue,
            onChanged: (v) => setState(() => _offerNotifs = v),
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: appThemeMode,
            builder: (context, mode, _) => SwitchListTile(
              title: Text(tr('dark_mode'), style: const TextStyle(color: navyBlue)),
              secondary: Icon(
                mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                color: navyBlue,
              ),
              value: mode == ThemeMode.dark,
              activeThumbColor: navyBlue,
              onChanged: (v) {
                appThemeMode.value = v ? ThemeMode.dark : ThemeMode.light;
              },
            ),
          ),
          ListTile(
            title: Text(tr('language'), style: const TextStyle(color: navyBlue)),
            trailing: DropdownButton<String>(
              value: appLanguage.value,
              items: const [
                DropdownMenuItem(value: 'English', child: Text('English')),
                DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
                DropdownMenuItem(value: 'Gujarati', child: Text('Gujarati')),
              ],
              onChanged: (v) {
                final next = v ?? 'English';
                appLanguage.value = next;
                setState(() {});
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_reset, color: navyBlue),
            title: const Text(
              'Change Password',
              style: TextStyle(color: navyBlue),
            ),
            onTap: () => Navigator.pushNamed(context, '/reset-password'),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: navyBlue),
            title: const Text('Logout', style: TextStyle(color: navyBlue)),
            onTap: () async {
              await signOutUser();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red.shade700),
            title: Text(
              'Delete Account',
              style: TextStyle(color: Colors.red.shade700),
            ),
            onTap: () async {
              final err = await deleteCurrentAccount();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Account deleted successfully.'),
                  backgroundColor: err != null ? Colors.red.shade700 : navyBlue,
                ),
              );
              if (err == null) {
                Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}
