import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguagePreferenceScreen extends StatefulWidget {
  const LanguagePreferenceScreen({super.key});

  @override
  State<LanguagePreferenceScreen> createState() => _LanguagePreferenceScreenState();
}

class _LanguagePreferenceScreenState extends State<LanguagePreferenceScreen> {
  String selectedLanguage = 'English';
  String savedStatus = 'Default';

  final List<Map<String, String>> languages = [
    {'name': 'English', 'native': 'English', 'code': 'en'},
    {'name': 'Gujarati', 'native': 'ગુજરાતી', 'code': 'gu'},
    {'name': 'Hindi', 'native': 'हिन्दी', 'code': 'hi'},
    {'name': 'Marathi', 'native': 'मराठी', 'code': 'mr'},
  ];

  @override
  void initState() {
    super.initState();
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    String? pref = prefs.getString('user_preferred_language');
    if (pref != null) {
      setState(() {
        selectedLanguage = pref;
        savedStatus = 'Loaded from storage';
      });
    }
  }

  Future<void> _savePreference(String langName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_preferred_language', langName);
    setState(() {
      selectedLanguage = langName;
      savedStatus = 'Saved in local storage!';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Language preference saved: $langName')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language Preference Manager'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Preference Card
            Card(
              key: const Key('activePrefCard'),
              color: Colors.indigo.shade50,
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.settings_suggest, size: 40, color: Colors.indigo),
                    const SizedBox(height: 8),
                    const Text('Current Preference', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      selectedLanguage,
                      key: const Key('currentLangText'),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                    const SizedBox(height: 4),
                    Text(savedStatus, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Select Your Preferred Language:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Radio options for each language
            for (var lang in languages) ...[
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4.0),
                child: RadioListTile<String>(
                  key: Key('radio_${lang['code']}'),
                  title: Text(lang['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(lang['native']!),
                  value: lang['name']!,
                  groupValue: selectedLanguage,
                  onChanged: (val) {
                    if (val != null) {
                      _savePreference(val);
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
