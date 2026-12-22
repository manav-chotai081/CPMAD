import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final prefs = doc.data()?['notificationPrefs'] as Map<String, dynamic>?;
      if (prefs != null && mounted) {
        setState(() {
          _orderNotifs = (prefs['orderUpdates'] as bool?) ?? true;
          _offerNotifs = (prefs['offersDeals'] as bool?) ?? true;
        });
      }
    } catch (_) {}
  }

  Future<void> _savePrefs() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'notificationPrefs': {
          'orderUpdates': _orderNotifs,
          'offersDeals': _offerNotifs,
          'language': appLanguage.value,
          'darkMode': appThemeMode.value == ThemeMode.dark,
        },
      }, SetOptions(merge: true));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save preferences: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : navyBlue;
    return Scaffold(
      appBar: AppBar(title: Text(tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: Text(
              tr('order_updates'),
              style: TextStyle(color: fg),
            ),
            value: _orderNotifs,
            activeThumbColor: navyBlue,
            onChanged: (v) {
              setState(() => _orderNotifs = v);
              _savePrefs();
            },
          ),
          SwitchListTile(
            title: Text(
              tr('offers_deals'),
              style: TextStyle(color: fg),
            ),
            value: _offerNotifs,
            activeThumbColor: navyBlue,
            onChanged: (v) {
              setState(() => _offerNotifs = v);
              _savePrefs();
            },
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: appThemeMode,
            builder: (context, mode, _) => SwitchListTile(
              title: Text(
                tr('dark_mode'),
                style: TextStyle(color: fg),
              ),
              secondary: Icon(
                mode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                color: fg,
              ),
              value: mode == ThemeMode.dark,
              activeThumbColor: navyBlue,
              onChanged: (v) {
                appThemeMode.value = v ? ThemeMode.dark : ThemeMode.light;
                _savePrefs();
              },
            ),
          ),
          ListTile(
            title: Text(
              tr('language'),
              style: TextStyle(color: fg),
            ),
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
                _savePrefs();
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.lock_reset, color: fg),
            title: Text(
              'Change Password',
              style: TextStyle(color: fg),
            ),
            onTap: () => Navigator.pushNamed(context, '/reset-password'),
          ),
          ListTile(
            leading: Icon(Icons.logout, color: fg),
            title: Text(tr('logout'), style: TextStyle(color: fg)),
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
