import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/auth_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('profile'))),
      body: ValueListenableBuilder<bool>(
        valueListenable: isLoggedIn,
        builder: (context, loggedIn, _) {
          return ValueListenableBuilder<UserAccount?>(
            valueListenable: currentUser,
            builder: (context, user, _) {
              final displayName = loggedIn && (user?.name.isNotEmpty ?? false)
                  ? user!.name
                  : 'Guest Customer';
              final displayEmail = loggedIn && (user?.email.isNotEmpty ?? false)
                  ? user!.email
                  : 'Sign in to sync orders, cart & addresses';
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: navyBlue,
                    child: Icon(Icons.person, size: 42, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayEmail,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 20),
                  _ProfileTile(
                    icon: Icons.local_offer_outlined,
                    title: tr('offers'),
                    subtitle: 'View active promo codes and deals',
                    onTap: () => Navigator.pushNamed(context, '/offers'),
                  ),
                  _ProfileTile(
                    icon: Icons.history,
                    title: tr('recently_viewed'),
                    subtitle: 'Browse items you checked recently',
                    onTap: () => Navigator.pushNamed(context, '/recently-viewed'),
                  ),
                  _ProfileTile(
                    icon: Icons.receipt_long_outlined,
                    title: tr('my_orders'),
                    subtitle: 'Track, cancel, or download GST invoices',
                    onTap: () => Navigator.pushNamed(context, '/orders'),
                  ),
                  _ProfileTile(
                    icon: Icons.assignment_return_outlined,
                    title: tr('refund_status'),
                    subtitle: 'Track refund requests and status',
                    onTap: () => Navigator.pushNamed(context, '/refund-status'),
                  ),
                  _ProfileTile(
                    icon: Icons.location_on_outlined,
                    title: tr('addresses'),
                    subtitle: 'Saved delivery addresses',
                    onTap: () => Navigator.pushNamed(context, '/addresses'),
                  ),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: appThemeMode,
                    builder: (context, mode, _) {
                      final isDark = mode == ThemeMode.dark;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: SwitchListTile(
                          secondary: Icon(
                            isDark
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            color: cs.onSurface,
                          ),
                          title: Text(
                            isDark ? tr('dark_mode') : tr('light_mode'),
                            style: TextStyle(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text('Toggle Dark / Light theme'),
                          value: isDark,
                          onChanged: (v) {
                            appThemeMode.value =
                                v ? ThemeMode.dark : ThemeMode.light;
                          },
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<String>(
                    valueListenable: appLanguage,
                    builder: (context, lang, _) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(Icons.language, color: cs.onSurface),
                          title: Text(
                            tr('language'),
                            style: TextStyle(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: DropdownButton<String>(
                            value: lang,
                            underline: const SizedBox.shrink(),
                            items: const [
                              DropdownMenuItem(
                                value: 'English',
                                child: Text('English'),
                              ),
                              DropdownMenuItem(
                                value: 'Gujarati',
                                child: Text('ગુજરાતી (Gujarati)'),
                              ),
                              DropdownMenuItem(
                                value: 'Hindi',
                                child: Text('हिन्दी (Hindi)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) appLanguage.value = val;
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  _ProfileTile(
                    icon: Icons.settings_outlined,
                    title: tr('settings'),
                    subtitle: 'Notifications, language & theme',
                    onTap: () => Navigator.pushNamed(context, '/settings'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (loggedIn) {
                        Navigator.pushNamed(context, '/account');
                      } else {
                        Navigator.pushNamed(context, '/signin');
                      }
                    },
                    child: Text(loggedIn ? tr('manage_account') : tr('sign_in_up')),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.onSurface.withValues(alpha: 0.16)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: cs.onSurface),
        title: Text(
          title,
          style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
        ),
        trailing: Icon(Icons.chevron_right, color: cs.onSurface),
      ),
    );
  }
}
