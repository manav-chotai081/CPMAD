import 'package:flutter/material.dart';
import '../state/campus_app_state.dart';
import '../utils/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  final CampusAppState state;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final Function(Locale)? onLocaleChange;
  final Locale? currentLocale;

  const SettingsScreen({
    super.key,
    required this.state,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.onLocaleChange,
    this.currentLocale,
  });

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Clear All Data?'),
          ],
        ),
        content: const Text(
          'This will delete all saved study notes and reset RSVP statuses from local storage and SharedPreferences. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await state.clearAllData();
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All local data and preferences cleared successfully.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Clear Everything', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          // Profile Header Card
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: theme.colorScheme.primary,
                  child: const CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person_rounded, size: 54, color: Colors.teal),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Manav Chotai',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enrollment: 92400133081',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'CampusConnect Student Hub',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),

          // Section 1: Appearance & Language
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'PREFERENCES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          SwitchListTile(
            secondary: Icon(isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
            title: const Text('Dark Mode'),
            subtitle: Text(isDarkMode ? 'Dark theme active' : 'Light theme active'),
            value: isDarkMode,
            onChanged: (_) => onToggleTheme(),
          ),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: const Text('Language'),
            subtitle: Text(currentLocale?.languageCode == 'hi'
                ? 'हिन्दी (Hindi)'
                : currentLocale?.languageCode == 'es'
                    ? 'Español (Spanish)'
                    : 'English (US)'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              showModalBottomSheet(
                context: context,
                builder: (ctx) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
                      title: const Text('English'),
                      onTap: () {
                        onLocaleChange?.call(const Locale('en'));
                        Navigator.pop(ctx);
                      },
                    ),
                    ListTile(
                      leading: const Text('🇪🇸', style: TextStyle(fontSize: 24)),
                      title: const Text('Español'),
                      onTap: () {
                        onLocaleChange?.call(const Locale('es'));
                        Navigator.pop(ctx);
                      },
                    ),
                    ListTile(
                      leading: const Text('🇮🇳', style: TextStyle(fontSize: 24)),
                      title: const Text('हिन्दी'),
                      onTap: () {
                        onLocaleChange?.call(const Locale('hi'));
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(),

          // Section 2: Storage & Sync Statistics
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'STORAGE & DATA MANAGEMENT',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          AnimatedBuilder(
            animation: state,
            builder: (context, _) => Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bookmark_added_rounded, color: Colors.green),
                  title: const Text('RSVP Statuses (SharedPreferences)'),
                  trailing: Text('${state.rsvpEvents.length} events', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                ListTile(
                  leading: const Icon(Icons.insert_drive_file_rounded, color: Colors.indigo),
                  title: const Text('Local Study Notes (JSON File)'),
                  trailing: Text('${state.notes.length} notes', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: OutlinedButton.icon(
              key: const Key('clear_data_btn'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _showClearDataDialog(context),
              icon: const Icon(Icons.delete_sweep_rounded),
              label: const Text('Clear All Local Data & Preferences'),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),

          // Section 3: App Information
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About CampusConnect'),
            subtitle: const Text('Version 1.0.0 (Build 1) • CPMAD IA Project'),
          ),
        ],
      ),
    );
  }
}

