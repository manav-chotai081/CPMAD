import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multilingual_student_app/localization/app_translations.dart';

class StudentInfoScreen extends StatefulWidget {
  const StudentInfoScreen({super.key});

  @override
  State<StudentInfoScreen> createState() => _StudentInfoScreenState();
}

class _StudentInfoScreenState extends State<StudentInfoScreen> {
  // Current active language code ('en', 'gu', 'hi')
  String currentLang = 'en';

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  // Restore the selected language from local persistence (SharedPreferences)
  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedLang = prefs.getString('app_language');
    if (savedLang != null) {
      setState(() {
        currentLang = savedLang;
      });
    }
  }

  // Persist language code in SharedPreferences
  Future<void> _changeLanguage(String newLang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', newLang);

    setState(() {
      currentLang = newLang;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppTranslations.getText('msg_lang_changed', currentLang)),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime(2026, 11, 20);
    DateTime admissionDate = DateTime(2024, 8, 15);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.getText('app_title', currentLang)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Language-Selection Interface
            Card(
              elevation: 2,
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.language, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          AppTranslations.getText('language_select', currentLang),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ChoiceChip(
                          key: const Key('lang_en'),
                          label: const Text('English'),
                          selected: currentLang == 'en',
                          onSelected: (selected) {
                            if (selected) _changeLanguage('en');
                          },
                        ),
                        ChoiceChip(
                          key: const Key('lang_gu'),
                          label: const Text('ગુજરાતી'),
                          selected: currentLang == 'gu',
                          onSelected: (selected) {
                            if (selected) _changeLanguage('gu');
                          },
                        ),
                        ChoiceChip(
                          key: const Key('lang_hi'),
                          label: const Text('हिन्दी'),
                          selected: currentLang == 'hi',
                          onSelected: (selected) {
                            if (selected) _changeLanguage('hi');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Localized Student Details Card
            Card(
              key: const Key('studentInfoCard'),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppTranslations.getText('student_info', currentLang),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            AppTranslations.getText('status_active', currentLang),
                            style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(AppTranslations.getText('name_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppTranslations.getText('roll_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppTranslations.getText('branch_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppTranslations.getText('semester_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppTranslations.getText('cpi_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(AppTranslations.getText('fees_label', currentLang), style: const TextStyle(fontSize: 16)),
                    const Divider(height: 20),
                    // Localized Formatted Dates
                    Text(
                      '${currentLang == 'gu' ? 'પ્રવેશ તારીખ: ' : currentLang == 'hi' ? 'प्रवेश तिथि: ' : 'Admission Date: '}${AppTranslations.formatDate(admissionDate, currentLang)}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${currentLang == 'gu' ? 'આજની તારીખ: ' : currentLang == 'hi' ? 'आज की तिथि: ' : 'Today\'s Date: '}${AppTranslations.formatDate(now, currentLang)}',
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Campus Notice Card
            Card(
              elevation: 2,
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.notifications_active, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          AppTranslations.getText('notice_title', currentLang),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppTranslations.getText('notice_desc', currentLang),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 4. Localized Button
            ElevatedButton.icon(
              key: const Key('viewDetailsButton'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppTranslations.getText('student_info', currentLang)),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(Icons.badge),
              label: Text(
                AppTranslations.getText('btn_view_details', currentLang),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

