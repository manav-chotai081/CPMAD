import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  bool darkThemeEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Settings'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('notifSwitch'),
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive exam and assignment reminders'),
            value: notificationsEnabled,
            onChanged: (val) {
              setState(() {
                notificationsEnabled = val;
              });
            },
          ),
          SwitchListTile(
            key: const Key('darkThemeSwitch'),
            title: const Text('Dark Mode Preference'),
            subtitle: const Text('Enable dark background theme'),
            value: darkThemeEnabled,
            onChanged: (val) {
              setState(() {
                darkThemeEnabled = val;
              });
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: const Text('Student Portal v1.0.0'),
          ),
        ],
      ),
    );
  }
}

