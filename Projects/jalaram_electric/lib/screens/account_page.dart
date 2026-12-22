import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/auth_state.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr('my_account'))),
      body: ValueListenableBuilder<UserAccount?>(
        valueListenable: currentUser,
        builder: (context, user, _) {
          if (user == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 72,
                      color: navyBlue.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No user signed in',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in or sign up to view your account details.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurface.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/signin'),
                      child: Text(tr('sign_in_up')),
                    ),
                  ],
                ),
              ),
            );
          }

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 460),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cs.onSurface.withValues(alpha: 0.14)),
                  boxShadow: [
                    BoxShadow(
                      color: navyBlue.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: navyBlue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              size: 36,
                              color: navyBlue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  user.email,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.person_outline,
                            label: 'First Name',
                            value: user.firstName,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.person_outline,
                            label: 'Last Name',
                            value: user.lastName,
                          ),
                        ),
                      ],
                    ),
                    _InfoTile(
                      icon: Icons.email_outlined,
                      label: 'Email ID',
                      value: user.email,
                    ),
                    _InfoTile(
                      icon: Icons.phone_outlined,
                      label: 'Mobile No',
                      value: user.mobile,
                    ),
                    _InfoTile(
                      icon: Icons.wc_outlined,
                      label: 'Gender',
                      value: user.gender,
                    ),
                    _InfoTile(
                      icon: Icons.cake_outlined,
                      label: 'Date of Birth',
                      value: user.dob,
                    ),
                    _InfoTile(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      value: user.address,
                    ),
                    _InfoTile(
                      icon: Icons.badge_outlined,
                      label: 'Customer Type',
                      value: user.customerType,
                    ),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: appThemeMode,
                      builder: (context, mode, _) {
                        final isDark = mode == ThemeMode.dark;
                        return Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: navyBlue.withValues(alpha: 0.2),
                            ),
                          ),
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
                            subtitle: Text(
                              isDark
                                  ? 'Switch to Light Mode'
                                  : 'Switch to Dark Mode',
                              style: TextStyle(
                                color: cs.onSurface.withValues(alpha: 0.65),
                                fontSize: 12,
                              ),
                            ),
                            value: isDark,
                            onChanged: (v) {
                              appThemeMode.value =
                                  v ? ThemeMode.dark : ThemeMode.light;
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<String>(
                      valueListenable: appLanguage,
                      builder: (context, lang, _) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: navyBlue.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.language, color: cs.onSurface),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  tr('language'),
                                  style: TextStyle(
                                    color: cs.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DropdownButton<String>(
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
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/edit-profile'),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(tr('edit_profile')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/refund-status'),
                        icon: const Icon(Icons.assignment_return_outlined),
                        label: Text(tr('refund_status')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await signOutUser();
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/',
                            (route) => false,
                          );
                        },
                        icon: const Icon(Icons.logout),
                        label: Text(tr('sign_out')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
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
        leading: Icon(icon, color: cs.onSurface),
        title: Text(
          label,
          style: TextStyle(
            color: cs.onSurface.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ),
        subtitle: Text(
          value,
          style: TextStyle(
            color: cs.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
